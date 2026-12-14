package repository;

import entity.CaBanHang;
import entity.GiaoDichCa;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CaBanHangRepository {

    private static final String DB_URL = "jdbc:sqlserver://localhost:1433;databaseName=QuanLyDatVeRapPhim;encrypt=true;trustServerCertificate=true;";
    private static final String DB_USER = "sa";
    private static final String DB_PASS = "123";
    private static volatile boolean spSynced = false;

    static {
        try {
            Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
        } catch (ClassNotFoundException e) {
            e.printStackTrace();
        }
    }

    private Connection getConnection() throws SQLException {
        return DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
    }

    /**
     * Kiểm tra database đã chạy script migration CaBanHang hay chưa.
     * Tự đồng bộ lại KhungCaBanHang / USP_Ca_Mo / USP_Ca_Chot (với QUOTED_IDENTIFIER ON)
     * nếu máy teammate chưa chạy lại file SQL mới nhất.
     */
    public boolean isMigrationReady() {
        String sql = "SELECT CASE WHEN OBJECT_ID(N'dbo.CaBanHang', N'U') IS NOT NULL " +
                "AND OBJECT_ID(N'dbo.GiaoDichCa', N'U') IS NOT NULL " +
                "AND OBJECT_ID(N'dbo.USP_Ca_DuyetPhieu', N'P') IS NOT NULL AND OBJECT_ID(N'dbo.USP_Ca_BanGiao', N'P') IS NULL " +
                "AND OBJECT_ID(N'dbo.KhungCaBanHang', N'IF') IS NOT NULL AND COL_LENGTH('dbo.v_CaBanHang','TenNguoiMo') IS NOT NULL THEN 1 ELSE 0 END AS Ready";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next() && rs.getInt("Ready") == 1) {
                if (!spSynced) {
                    ensureLatestShiftProcedures(conn);
                }
                return true;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    private synchronized void ensureLatestShiftProcedures(Connection conn) {
        if (spSynced) return;
        String checkSql = "SELECT " +
                "OBJECT_DEFINITION(OBJECT_ID(N'dbo.KhungCaBanHang')) AS KhungDef, " +
                "OBJECT_DEFINITION(OBJECT_ID(N'dbo.USP_Ca_Mo')) AS MoDef, " +
                "OBJECTPROPERTY(OBJECT_ID(N'dbo.USP_Ca_Mo'), 'ExecIsQuotedIdentOn') AS MoQuoted, " +
                "OBJECT_DEFINITION(OBJECT_ID(N'dbo.USP_Ca_Chot')) AS ChotDef, " +
                "OBJECTPROPERTY(OBJECT_ID(N'dbo.USP_Ca_Chot'), 'ExecIsQuotedIdentOn') AS ChotQuoted";
        try (PreparedStatement ps = conn.prepareStatement(checkSql);
             ResultSet rs = ps.executeQuery()) {
            if (!rs.next()) return;
            String khungDef = rs.getString("KhungDef");
            String moDef = rs.getString("MoDef");
            int moQuoted = rs.getInt("MoQuoted");
            String chotDef = rs.getString("ChotDef");
            int chotQuoted = rs.getInt("ChotQuoted");

            boolean needKhung = khungDef == null || khungDef.contains("(N'Ca Tối', 17, 31)") || !khungDef.contains("PhutTrongNgay");
            boolean needMo = moDef == null || moQuoted != 1 || moDef.contains("@ChiQuanLy = 1") || moDef.contains("@ChiQuanLy=1");
            boolean needChot = chotDef == null || chotQuoted != 1 || chotDef.contains("@ChiQuanLy = 1") || chotDef.contains("@ChiQuanLy=1");

            if (needKhung || needMo || needChot) {
                try (Statement st = conn.createStatement()) {
                    st.execute("SET ANSI_NULLS ON; SET QUOTED_IDENTIFIER ON;");
                    if (needKhung) {
                        st.execute(
                            "CREATE OR ALTER FUNCTION dbo.KhungCaBanHang(@Utc DATETIME2(3)) RETURNS TABLE AS RETURN (" +
                            "SELECT d.NgayKD AS NgayKinhDoanh, k.TenCa, " +
                            "CASE WHEN DATEDIFF_BIG(MILLISECOND, v.GioVN, DATEADD(MINUTE, k.PhutKetThuc, CONVERT(DATETIME2, d.NgayKD))) > 0 " +
                            "THEN DATEDIFF_BIG(MILLISECOND, v.GioVN, DATEADD(MINUTE, k.PhutKetThuc, CONVERT(DATETIME2, d.NgayKD))) ELSE 0 END AS MiliGiayConLai, " +
                            "CONVERT(BIT, CASE WHEN EXISTS (SELECT 1 FROM dbo.CaBanHang c " +
                            "WHERE (c.NgayKinhDoanh = d.NgayKD AND c.TenCa = k.TenCa) " +
                            "OR (NULLIF(LTRIM(RTRIM(c.TenCa)), N'') IS NULL " +
                            "AND c.MoLucUtc >= DATEADD(MINUTE, k.PhutBatDau - 420, CONVERT(DATETIME2, d.NgayKD)) " +
                            "AND c.MoLucUtc < DATEADD(MINUTE, k.PhutKetThuc - 420, CONVERT(DATETIME2, d.NgayKD)))) THEN 1 ELSE 0 END) AS DaMo " +
                            "FROM (VALUES (DATEADD(HOUR, 7, @Utc))) v(GioVN) " +
                            "CROSS APPLY (VALUES (CONVERT(DATE, DATEADD(HOUR, -5, v.GioVN)), " +
                            "(DATEPART(HOUR, v.GioVN) + CASE WHEN DATEPART(HOUR, v.GioVN) < 5 THEN 24 ELSE 0 END) * 60 + DATEPART(MINUTE, v.GioVN))) d(NgayKD, PhutTrongNgay) " +
                            "CROSS APPLY (SELECT TenCa, PhutBatDau, PhutKetThuc FROM (VALUES (N'Ca Sáng', 300, 780), (N'Ca Chiều', 780, 1080), (N'Ca Tối', 1080, 1740)) a(TenCa, PhutBatDau, PhutKetThuc) " +
                            "WHERE d.PhutTrongNgay >= PhutBatDau AND d.PhutTrongNgay < PhutKetThuc) k)");
                    }
                    if (needMo) {
                        st.execute(
                            "CREATE OR ALTER PROCEDURE dbo.USP_Ca_Mo @MaTK INT, @TienDauCa DECIMAL(18,2), @MaNhanVien INT = NULL, @TenCa NVARCHAR(50) = NULL AS BEGIN " +
                            "SET NOCOUNT ON; SET XACT_ABORT ON; " +
                            "IF @TienDauCa IS NULL OR @TienDauCa < 0 THROW 51005, N'Tiền đầu ca phải từ 0 trở lên.', 1; " +
                            "BEGIN TRANSACTION; EXEC dbo.USP_Ca_Khoa @MaTK, NULL, @ChiQuanLy = 0; " +
                            "IF EXISTS (SELECT 1 FROM dbo.CaBanHang WHERE DangMo = 1) THROW 51006, N'Đã có một ca bán hàng đang mở.', 1; " +
                            "IF @MaNhanVien IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.TaiKhoan WHERE MaTK = @MaNhanVien AND TrangThai IN (N'Hoạt động', N'Đang làm việc')) " +
                            "THROW 51016, N'Nhân viên được phân công không tồn tại hoặc đã nghỉ việc.', 1; " +
                            "DECLARE @GioUtc DATETIME2(3) = SYSUTCDATETIME(), @MaCaMoi INT, @NgayKD DATE, @TenCaMacDinh NVARCHAR(50), @TenCaChot NVARCHAR(50); " +
                            "SELECT @NgayKD = NgayKinhDoanh, @TenCaMacDinh = TenCa FROM dbo.KhungCaBanHang(@GioUtc); " +
                            "SET @TenCaChot = COALESCE(NULLIF(LTRIM(RTRIM(@TenCa)), N''), @TenCaMacDinh); " +
                            "INSERT dbo.CaBanHang (NgayKinhDoanh, TenCa, MoLucUtc, MaTKMo, MaNhanVien, TienDauCa) VALUES (@NgayKD, @TenCaChot, @GioUtc, @MaTK, @MaNhanVien, @TienDauCa); " +
                            "SET @MaCaMoi = CONVERT(INT, SCOPE_IDENTITY()); COMMIT TRANSACTION; SELECT * FROM dbo.v_CaBanHang WHERE MaCa = @MaCaMoi; END");
                    }
                    if (needChot) {
                        st.execute(
                            "CREATE OR ALTER PROCEDURE dbo.USP_Ca_Chot @MaCa INT, @MaTK INT, @TienThucDem DECIMAL(18,2), @GhiChu NVARCHAR(500)=NULL, @TienNop DECIMAL(18,2)=NULL AS BEGIN " +
                            "SET NOCOUNT ON; SET XACT_ABORT ON; BEGIN TRANSACTION; " +
                            "IF @MaCa IS NULL THROW 51004, N'Cần chọn ca đang mở.', 1; " +
                            "EXEC dbo.USP_Ca_Khoa @MaTK, @MaCa, @ChiQuanLy = 0; " +
                            "IF @TienThucDem IS NULL OR @TienThucDem < 0 THROW 51013, N'Tiền thực đếm phải từ 0 đồng trở lên.', 1; " +
                            "IF @TienNop IS NOT NULL AND (@TienNop < 0 OR @TienNop > @TienThucDem) THROW 51018, N'Tiền nộp về két tổng phải từ 0 đến số tiền mặt thực đếm.', 1; " +
                            "IF EXISTS (SELECT 1 FROM dbo.DeNghiPhieuCa WHERE MaCa = @MaCa AND TrangThai = 'CHO') THROW 51023, N'Hãy xử lý các đề nghị thu/chi trước khi chốt ca.', 1; " +
                            "IF EXISTS (SELECT 1 FROM dbo.v_CaBanHang WHERE MaCa = @MaCa AND TienKetDuKien <> @TienThucDem) AND NULLIF(LTRIM(RTRIM(@GhiChu)), N'') IS NULL " +
                            "THROW 51017, N'Hãy ghi lý do chênh lệch giữa tiền thực đếm và tiền két dự kiến.', 1; " +
                            "UPDATE dbo.CaBanHang SET DangMo = 0, ChotLucUtc = SYSUTCDATETIME(), MaTKChot = @MaTK, " +
                            "TienThucDem = @TienThucDem, TienNop = @TienNop, GhiChuChot = NULLIF(LTRIM(RTRIM(@GhiChu)), N'') WHERE MaCa = @MaCa AND DangMo = 1; " +
                            "COMMIT; END");
                    }
                }
            }
            spSynced = true;
        } catch (Exception ex) {
            System.err.println("Auto-sync shift procedures warning: " + ex.getMessage());
        }
    }

    /**
     * Lấy ca bán hàng đang mở hiện tại (nếu có). Trả về null nếu chưa có ca nào mở.
     */
    public CaBanHang getCaDangMo() {
        if (!isMigrationReady()) return null;
        String sql = "SELECT v.* FROM dbo.v_CaBanHang v " +
                "WHERE v.DangMo = 1";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                CaBanHang ca = mapCa(rs);
                populateNhanVienChoCa(conn, java.util.Collections.singletonList(ca));
                return ca;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public CaBanHang getById(int maCa) {
        if (!isMigrationReady()) return null;
        String sql = "SELECT v.* FROM dbo.v_CaBanHang v " +
                "WHERE v.MaCa = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maCa);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    CaBanHang ca = mapCa(rs);
                    populateNhanVienChoCa(conn, java.util.Collections.singletonList(ca));
                    return ca;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<CaBanHang> getLichSuCa(int limit, Integer nguoiMo) {
        return getLichSuCaFiltered(limit, null, null, null, null, nguoiMo);
    }

    public List<CaBanHang> getLichSuCaFiltered(int limit, String ngay, Integer maNhanVien, String trangThai, Integer chiXemNv, Integer nguoiMo) {
        List<CaBanHang> list = new ArrayList<>();
        if (!isMigrationReady()) return list;
        int top = limit > 0 ? limit : 30;
        StringBuilder sql = new StringBuilder("SELECT TOP " + top + " v.* FROM dbo.v_CaBanHang v WHERE 1=1 ");
        List<Object> params = new ArrayList<>();
        if (nguoiMo != null) {
            sql.append("AND v.MaTKMo = ? ");
            params.add(nguoiMo);
        }
        if (ngay != null && ngay.matches("\\d{4}-\\d{2}-\\d{2}")) {
            sql.append("AND v.NgayKinhDoanh = ? ");
            params.add(Date.valueOf(ngay));
        }
        if (maNhanVien != null && maNhanVien > 0) {
            sql.append("AND (v.MaNhanVien = ? OR EXISTS (SELECT 1 FROM dbo.CaBanHang_NhanVien cn WHERE cn.MaCa = v.MaCa AND cn.MaTK = ?)) ");
            params.add(maNhanVien);
            params.add(maNhanVien);
        }
        if ("MO".equalsIgnoreCase(trangThai)) {
            sql.append("AND v.DangMo = 1 ");
        } else if ("CHOT".equalsIgnoreCase(trangThai)) {
            sql.append("AND v.DangMo = 0 ");
        }
        if (chiXemNv != null && chiXemNv > 0) {
            sql.append("AND (v.MaNhanVien = ? OR EXISTS (SELECT 1 FROM dbo.CaBanHang_NhanVien cn WHERE cn.MaCa = v.MaCa AND cn.MaTK = ?)) ");
            params.add(chiXemNv);
            params.add(chiXemNv);
        }
        sql.append("ORDER BY v.MaCa DESC");
        try (Connection conn = getConnection()) {
            ensureNhanVienCaTable(conn);
            try (PreparedStatement ps = conn.prepareStatement(sql.toString())) {
                for (int i = 0; i < params.size(); i++) {
                    ps.setObject(i + 1, params.get(i));
                }
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) list.add(mapCa(rs));
                }
            }
            populateNhanVienChoCa(conn, list);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<GiaoDichCa> getGiaoDichTheoCa(int maCa) {
        List<GiaoDichCa> list = new ArrayList<>();
        if (!isMigrationReady()) return list;
        String sql = "SELECT g.*, tk.HoTen AS TenNhanVien " +
                "FROM dbo.GiaoDichCa g " +
                "LEFT JOIN dbo.TaiKhoan tk ON g.MaTK = tk.MaTK " +
                "WHERE g.MaCa = ? ORDER BY g.MaGiaoDich DESC";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maCa);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapGiaoDich(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * Lấy danh sách phiếu thu tiền cọc chưa đối trừ hóa đơn và chưa hoàn cọc.
     */
    public List<GiaoDichCa> getPhieuCocKhaDung() {
        List<GiaoDichCa> list = new ArrayList<>();
        if (!isMigrationReady()) return list;
        String sql = "SELECT g.*, tk.HoTen AS TenNhanVien " +
                "FROM dbo.GiaoDichCa g " +
                "LEFT JOIN dbo.TaiKhoan tk ON g.MaTK = tk.MaTK " +
                "WHERE g.Loai = 'THU' AND g.LaTienCoc = 1 " +
                "AND NOT EXISTS (SELECT 1 FROM dbo.GiaoDichCa used WHERE used.MaPhieuCoc = g.MaGiaoDich) " +
                "ORDER BY g.MaGiaoDich DESC";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapGiaoDich(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public CaBanHang caDuocBan(entity.TaiKhoan user) {
        if (user == null || user.getMaTK() == null) return null;
        boolean validRole = user.isQuanLyCa() || entity.TaiKhoan.laVaiTroQuay(user.getVaiTro());
        if (!validRole) return null;
        CaBanHang ca = getCaDangMo();
        if (ca == null || !ca.isBanDuoc()) return null;
        return ca;
    }

    private void ensureNhanVienCaTable(Connection conn) {
        String ddl = "IF OBJECT_ID(N'dbo.CaBanHang_NhanVien', N'U') IS NULL " +
                "CREATE TABLE dbo.CaBanHang_NhanVien (" +
                "MaCa INT NOT NULL REFERENCES dbo.CaBanHang(MaCa), " +
                "MaTK INT NOT NULL REFERENCES dbo.TaiKhoan(MaTK), " +
                "PhanCongLucUtc DATETIME2(3) NOT NULL DEFAULT SYSUTCDATETIME(), " +
                "CONSTRAINT PK_CaBanHang_NhanVien PRIMARY KEY (MaCa, MaTK))";
        try (Statement st = conn.createStatement()) {
            st.execute(ddl);
        } catch (SQLException ignored) {}
    }

    private void populateNhanVienChoCa(Connection conn, List<CaBanHang> list) {
        if (list == null || list.isEmpty()) return;
        ensureNhanVienCaTable(conn);
        StringBuilder placeholders = new StringBuilder();
        java.util.Map<Integer, CaBanHang> byId = new java.util.HashMap<>();
        for (int i = 0; i < list.size(); i++) {
            CaBanHang c = list.get(i);
            if (c.getMaCa() == null) continue;
            if (placeholders.length() > 0) placeholders.append(",");
            placeholders.append("?");
            byId.put(c.getMaCa(), c);
        }
        if (byId.isEmpty()) return;
        String sql = "SELECT cn.MaCa, cn.MaTK, tk.HoTen FROM dbo.CaBanHang_NhanVien cn " +
                "JOIN dbo.TaiKhoan tk ON tk.MaTK = cn.MaTK " +
                "WHERE cn.MaCa IN (" + placeholders + ") ORDER BY cn.PhanCongLucUtc ASC, tk.HoTen ASC";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            int idx = 1;
            for (CaBanHang c : list) {
                if (c.getMaCa() != null) ps.setInt(idx++, c.getMaCa());
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    CaBanHang c = byId.get(rs.getInt("MaCa"));
                    if (c != null) {
                        int tkId = rs.getInt("MaTK");
                        String ten = rs.getString("HoTen");
                        if (!c.getDsMaNhanVien().contains(tkId)) {
                            c.getDsMaNhanVien().add(tkId);
                            c.getDsTenNhanVien().add(ten != null ? ten : ("NV#" + tkId));
                        }
                    }
                }
            }
        } catch (SQLException ignored) {}
        // Fallback cho ca cũ chỉ có MaNhanVien
        for (CaBanHang c : list) {
            if (c.getDsMaNhanVien().isEmpty() && c.getMaNhanVien() != null) {
                c.getDsMaNhanVien().add(c.getMaNhanVien());
                if (c.getTenNhanVien() != null && !c.getTenNhanVien().trim().isEmpty()) {
                    c.getDsTenNhanVien().add(c.getTenNhanVien());
                }
            }
        }
    }

    /**
     * Trả về map MaTK -> trạng thái làm việc trong ngày hôm nay (VD: "Đã làm Ca Sáng (#Ca1)").
     * Dùng để hiển thị trạng thái nhân viên ở màn Mở ca và validate không cho làm trùng ca trong ngày.
     */
    public java.util.Map<Integer, String> getTrangThaiNhanVienHomNay() {
        java.util.Map<Integer, String> map = new java.util.HashMap<>();
        if (!isMigrationReady()) return map;
        try (Connection conn = getConnection()) {
            ensureNhanVienCaTable(conn);
            String sql = "DECLARE @HomNay DATE = CONVERT(DATE, SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time'); " +
                    "SELECT c.MaCa, COALESCE(NULLIF(LTRIM(RTRIM(c.TenCa)), N''), N'Ca #' + CAST(c.MaCa AS NVARCHAR(10))) AS TenCa, " +
                    "c.DangMo, nv.MaTK " +
                    "FROM dbo.CaBanHang c " +
                    "CROSS APPLY ( " +
                    "   SELECT cn.MaTK FROM dbo.CaBanHang_NhanVien cn WHERE cn.MaCa = c.MaCa " +
                    "   UNION " +
                    "   SELECT c.MaNhanVien WHERE c.MaNhanVien IS NOT NULL " +
                    ") nv " +
                    "WHERE c.NgayKinhDoanh = @HomNay " +
                    "ORDER BY c.MaCa DESC";
            try (PreparedStatement ps = conn.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    int maTK = rs.getInt("MaTK");
                    int maCa = rs.getInt("MaCa");
                    String tenCa = rs.getString("TenCa");
                    boolean dangMo = rs.getBoolean("DangMo");
                    String label = (dangMo ? "Đang trực " : "Đã làm ") + tenCa + " (#Ca" + maCa + ")";
                    map.putIfAbsent(maTK, label);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return map;
    }

    public List<entity.TaiKhoan> getDanhSachNhanVienHoatDong() {
        List<entity.TaiKhoan> list = new ArrayList<>();
        String sql = "SELECT MaTK, HoTen, Email, SoDienThoai, Username, VaiTro, TrangThai FROM dbo.TaiKhoan " +
                "WHERE TrangThai IN (N'Hoạt động', N'Đang làm việc') " +
                "AND VaiTro IN (N'NhanVien', N'Nhân viên', N'ThuNgan', N'Thu ngân') " +
                "ORDER BY HoTen ASC";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                entity.TaiKhoan tk = new entity.TaiKhoan();
                tk.setMaTK(rs.getInt("MaTK"));
                tk.setHoTen(rs.getString("HoTen"));
                tk.setEmail(rs.getString("Email"));
                tk.setSoDienThoai(rs.getString("SoDienThoai"));
                tk.setUsername(rs.getString("Username"));
                tk.setVaiTro(rs.getString("VaiTro"));
                tk.setTrangThai(rs.getString("TrangThai"));
                list.add(tk);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Integer> getDonCho(int maCa) throws SQLException {
        List<Integer> ids = new ArrayList<>();
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT MaDatVe FROM dbo.HoaDon WHERE MaCaLap=? AND TrangThai=N'Chờ thanh toán' ORDER BY MaDatVe")) {
            ps.setInt(1, maCa);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) ids.add(rs.getInt(1));
            }
        }
        return ids;
    }

    /**
     * Lấy danh sách tất cả hóa đơn được lập trong ca hoặc thu tiền trong ca (cho Tab Danh sách đơn hàng).
     */
    public List<entity.HoaDon> getHoaDonTrongCa(int maCa) {
        List<entity.HoaDon> list = new ArrayList<>();
        if (!isMigrationReady()) return list;
        String sql = "SELECT h.MaDatVe, h.MaTK, h.NgayDat, h.TongTien, h.TienGiam, h.TrangThai, " +
                "tk.HoTen AS TenThuNgan, kh.HoTen AS TenKH, kh.SDT AS SdtKH, " +
                "COALESCE(gd.PhuongThuc, tt.PhuongThuc, N'Tiền mặt') AS PhuongThucTT, " +
                "(SELECT COUNT(*) FROM dbo.Ve v WHERE v.MaDatVe = h.MaDatVe AND (v.TrangThai IS NULL OR v.TrangThai <> N'Đã hủy')) AS SoVe, " +
                "(SELECT COALESCE(SUM(ct.SoLuong), 0) FROM dbo.ChiTietHoaDon ct WHERE ct.MaDatVe = h.MaDatVe) AS SoMonFnb " +
                "FROM dbo.HoaDon h " +
                "LEFT JOIN dbo.TaiKhoan tk ON h.MaTK = tk.MaTK " +
                "LEFT JOIN dbo.KhachHang kh ON h.MaKH = kh.MaKH " +
                "LEFT JOIN dbo.GiaoDichCa gd ON gd.MaDatVe = h.MaDatVe AND gd.Loai = 'BAN' " +
                "LEFT JOIN (SELECT MaDatVe, MAX(PhuongThuc) AS PhuongThuc FROM dbo.ThanhToan GROUP BY MaDatVe) tt ON tt.MaDatVe = h.MaDatVe " +
                "WHERE h.MaCaLap = ? OR gd.MaCa = ? " +
                "ORDER BY h.NgayDat DESC, h.MaDatVe DESC";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maCa);
            ps.setInt(2, maCa);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    entity.HoaDon hd = new entity.HoaDon();
                    hd.setMaDatVe(rs.getInt("MaDatVe"));
                    hd.setMaTK(rs.getInt("MaTK"));
                    Timestamp ts = rs.getTimestamp("NgayDat");
                    if (ts != null) hd.setNgayDat(ts.toLocalDateTime());
                    hd.setTongTien(rs.getBigDecimal("TongTien"));
                    hd.setTienGiam(rs.getBigDecimal("TienGiam"));
                    hd.setTrangThai(rs.getString("TrangThai"));
                    hd.setTenThuNgan(rs.getString("TenThuNgan"));
                    hd.setTenKhachHang(rs.getString("TenKH"));
                    hd.setSdtKhachHang(rs.getString("SdtKH"));
                    hd.setPhuongThuc(rs.getString("PhuongThucTT"));
                    hd.setSoVe(rs.getInt("SoVe"));
                    hd.setSoMonFnb(rs.getInt("SoMonFnb"));
                    list.add(hd);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<java.util.Map<String,Object>> deNghi(int ca) throws SQLException {
        List<java.util.Map<String,Object>> list=new ArrayList<>();
        String sql = "SELECT d.MaYeuCau, d.MaTK, d.Loai, d.SoTien, d.NoiDung, d.TrangThai, d.DuyetLucUtc, " +
                "tk.HoTen AS TenNhanVien, q.HoTen AS TenNguoiDuyet " +
                "FROM dbo.DeNghiPhieuCa d " +
                "LEFT JOIN dbo.TaiKhoan tk ON tk.MaTK = d.MaTK " +
                "LEFT JOIN dbo.TaiKhoan q ON q.MaTK = d.MaTKDuyet " +
                "WHERE d.MaCa=? ORDER BY CASE WHEN d.TrangThai='CHO' THEN 0 ELSE 1 END, d.DuyetLucUtc DESC";
        try (Connection c=getConnection(); PreparedStatement ps=c.prepareStatement(sql)) {
            ps.setInt(1,ca);
            try (ResultSet rs=ps.executeQuery()) {
                while(rs.next()) {
                    java.util.Map<String,Object> row=new java.util.HashMap<>();
                    for(String key : new String[]{"MaYeuCau","MaTK","Loai","SoTien","NoiDung","TrangThai","TenNhanVien","TenNguoiDuyet"}) {
                        row.put(key,rs.getObject(key));
                    }
                    BigDecimal st = rs.getBigDecimal("SoTien");
                    if (st != null) {
                        row.put("SoTienFormatted", new java.text.DecimalFormat("#,##0").format(st) + " đ");
                    }
                    list.add(row);
                }
            }
        }
        return list;
    }

    private void execute(String sql,Object... values) throws SQLException {
        try(Connection c=getConnection(); PreparedStatement ps=c.prepareStatement(sql)) {
            for(int i=0;i<values.length;i++) ps.setObject(i+1,values[i]);
            boolean result = ps.execute();
            while (result || ps.getUpdateCount() != -1) result = ps.getMoreResults();
        }
    }

    public java.util.Map<String,Object> khungCaHienTai() throws SQLException {
        try (Connection c = getConnection();
             PreparedStatement ps = c.prepareStatement("SELECT TenCa, DaMo, MiliGiayConLai FROM dbo.KhungCaBanHang(SYSUTCDATETIME())");
             ResultSet rs = ps.executeQuery()) {
            if (!rs.next()) throw new SQLException("Không xác định được khung ca hiện tại.");
            return java.util.Map.of("ten", rs.getString("TenCa"), "daMo", rs.getBoolean("DaMo"),
                    "miliGiayConLai", rs.getLong("MiliGiayConLai"));
        }
    }

    public void moCa(int maTK, BigDecimal tienDauCa, List<Integer> maNhanVienList) throws SQLException {
        moCa(maTK, null, tienDauCa, maNhanVienList, maNhanVienList == null || maNhanVienList.isEmpty());
    }

    public void moCa(int maTK, String tenCa, BigDecimal tienDauCa, List<Integer> maNhanVienList, boolean tuDungQuay) throws SQLException {
        String cleanTenCa = (tenCa != null && !tenCa.trim().isEmpty()) ? tenCa.trim() : null;
        try (Connection c = getConnection()) {
            ensureNhanVienCaTable(c);
            try (PreparedStatement ps = c.prepareStatement("EXEC dbo.USP_Ca_Mo ?, ?, ?, ?")) {
                ps.setInt(1, maTK);
                ps.setBigDecimal(2, tienDauCa);
                ps.setNull(3, Types.INTEGER);
                if (cleanTenCa != null) {
                    ps.setNString(4, cleanTenCa);
                } else {
                    ps.setNull(4, Types.NVARCHAR);
                }
                boolean result = ps.execute();
                while (result || ps.getUpdateCount() != -1) result = ps.getMoreResults();
            }
        }
    }

    /**
     * Đổi / cập nhật danh sách nhân viên đứng quầy cho ca đang mở mà không cần đóng ca.
     */
    public void capNhatNhanVienCa(int maCa, List<Integer> maNhanVienList, boolean tuDungQuay) throws SQLException {
        CaBanHang ca = getById(maCa);
        if (ca == null || !ca.isDangMo()) {
            throw new SQLException("Ca #" + maCa + " không còn mở, không thể đổi nhân viên.");
        }
        List<Integer> cleanIds = new ArrayList<>();
        if (!tuDungQuay && maNhanVienList != null) {
            for (Integer id : maNhanVienList) {
                if (id != null && id > 0 && !cleanIds.contains(id)) {
                    cleanIds.add(id);
                }
            }
        }
        List<entity.TaiKhoan> dsHoatDong = getDanhSachNhanVienHoatDong();
        java.util.Map<Integer, entity.TaiKhoan> nvMap = new java.util.HashMap<>();
        for (entity.TaiKhoan tk : dsHoatDong) nvMap.put(tk.getMaTK(), tk);

        if (!tuDungQuay && !dsHoatDong.isEmpty() && cleanIds.isEmpty()) {
            throw new SQLException("Vui lòng chọn ít nhất 1 nhân viên (hoặc chọn Quản lý tự đứng ca).");
        }
        if (cleanIds.size() > 5) {
            throw new SQLException("Mỗi ca chỉ phân công tối đa 5 nhân viên.");
        }
        for (Integer nvId : cleanIds) {
            if (!nvMap.containsKey(nvId)) {
                throw new SQLException("Nhân viên #" + nvId + " không hợp lệ hoặc đã ngừng hoạt động.");
            }
        }
        Integer primaryNv = cleanIds.isEmpty() ? null : cleanIds.get(0);
        try (Connection conn = getConnection()) {
            conn.setAutoCommit(false);
            try {
                ensureNhanVienCaTable(conn);
                try (PreparedStatement psUp = conn.prepareStatement("UPDATE dbo.CaBanHang SET MaNhanVien = ? WHERE MaCa = ? AND DangMo = 1")) {
                    if (primaryNv != null) psUp.setInt(1, primaryNv);
                    else psUp.setNull(1, Types.INTEGER);
                    psUp.setInt(2, maCa);
                    if (psUp.executeUpdate() == 0) {
                        throw new SQLException("Ca đã chốt, không thể cập nhật nhân viên.");
                    }
                }
                try (PreparedStatement psDel = conn.prepareStatement("DELETE FROM dbo.CaBanHang_NhanVien WHERE MaCa = ?")) {
                    psDel.setInt(1, maCa);
                    psDel.executeUpdate();
                }
                if (!cleanIds.isEmpty()) {
                    try (PreparedStatement psIns = conn.prepareStatement("INSERT INTO dbo.CaBanHang_NhanVien (MaCa, MaTK) VALUES (?, ?)")) {
                        for (Integer nvId : cleanIds) {
                            psIns.setInt(1, maCa);
                            psIns.setInt(2, nvId);
                            psIns.executeUpdate();
                        }
                    }
                }
                conn.commit();
            } catch (Exception ex) {
                conn.rollback();
                if (ex instanceof SQLException) throw (SQLException) ex;
                throw new SQLException(ex.getMessage(), ex);
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    public void chotCa(int maCa, int maTK, BigDecimal tienThucDem, String ghiChu) throws SQLException {
        chotCa(maCa, maTK, tienThucDem, null, ghiChu);
    }

    public void chotCa(int maCa, int maTK, BigDecimal tienThucDem, BigDecimal tienNop, String ghiChu) throws SQLException {
        execute("EXEC dbo.USP_Ca_Chot ?, ?, ?, ?, ?", maCa, maTK, tienThucDem, ghiChu, tienNop);
    }

    public void phieu(boolean quanLy,int ca,int tk,String loai,BigDecimal tien,String nd,String id,boolean coc) throws SQLException {
        String proc=quanLy ? "dbo.USP_Ca_LapPhieu" : "dbo.USP_Ca_DeNghiPhieu";
        execute("EXEC "+proc+" ?, ?, ?, ?, ?, ?, ?",ca,tk,loai,tien,nd,id,coc);
    }

    public void duyet(int ca,int tk,String id,boolean chapNhan) throws SQLException {
        execute("EXEC dbo.USP_Ca_DuyetPhieu ?,?,?,?",ca,tk,id,chapNhan);
    }

    private CaBanHang mapCa(ResultSet rs) throws SQLException {
        CaBanHang c = new CaBanHang();
        c.setKiemDem(rs.getTimestamp("KiemDemLucUtc") != null);
        c.setTienBaoCao(rs.getBigDecimal("TienBaoCao"));
        c.setTienNop(rs.getBigDecimal("TienNop"));
        c.setLyDoLech(rs.getString("LyDoLech"));
        c.setMaCa(rs.getInt("MaCa"));
        Date d = rs.getDate("NgayKinhDoanh");
        if (d != null) c.setNgayKinhDoanh(d.toLocalDate());
        try {
            c.setTenCa(rs.getString("TenCa"));
        } catch (SQLException ignored) {}
        c.setDangMo(rs.getBoolean("DangMo"));
        Timestamp mo = rs.getTimestamp("MoLucUtc");
        if (mo != null) c.setMoLucUtc(mo.toLocalDateTime());
        Timestamp chot = rs.getTimestamp("ChotLucUtc");
        if (chot != null) c.setChotLucUtc(chot.toLocalDateTime());
        c.setMaTKMo(rs.getInt("MaTKMo"));
        c.setTenNguoiMo(rs.getString("TenNguoiMo"));
        try {
            Object nvId = rs.getObject("MaNhanVien");
            if (nvId != null) c.setMaNhanVien(((Number) nvId).intValue());
            c.setTenNhanVien(rs.getString("TenNhanVien"));
        } catch (SQLException ignored) {}
        Object tkChot = rs.getObject("MaTKChot");
        if (tkChot != null) c.setMaTKChot(((Number) tkChot).intValue());
        c.setTenNguoiChot(rs.getString("TenNguoiChot"));
        c.setTienDauCa(rs.getBigDecimal("TienDauCa"));
        c.setSoHoaDonLap(rs.getLong("SoHoaDonLap"));
        c.setSoHoaDonDaThu(rs.getLong("SoHoaDonDaThu"));
        c.setTongHoaDonDaThu(rs.getBigDecimal("TongHoaDonDaThu"));
        try {
            c.setTongGiamGia(rs.getBigDecimal("TongGiamGia"));
            c.setDoanhThuGross(rs.getBigDecimal("DoanhThuGross"));
            c.setThuChuyenKhoan(rs.getBigDecimal("ThuChuyenKhoan"));
            c.setThuThePOS(rs.getBigDecimal("ThuThePOS"));
        } catch (SQLException ignored) {
            c.setTongGiamGia(BigDecimal.ZERO);
            c.setDoanhThuGross(c.getTongHoaDonDaThu());
            c.setThuChuyenKhoan(BigDecimal.ZERO);
            c.setThuThePOS(BigDecimal.ZERO);
        }
        c.setTienCocDaDoiTru(rs.getBigDecimal("TienCocDaDoiTru"));
        c.setTienMatHoaDon(rs.getBigDecimal("TienMatHoaDon"));
        c.setThuKhongTienMat(rs.getBigDecimal("ThuKhongTienMat"));
        c.setTongPhieuThu(rs.getBigDecimal("TongPhieuThu"));
        c.setTongPhieuChi(rs.getBigDecimal("TongPhieuChi"));
        c.setTienKetDuKien(rs.getBigDecimal("TienKetDuKien"));
        c.setTienThucDem(rs.getBigDecimal("TienThucDem"));
        c.setChenhLech(rs.getBigDecimal("ChenhLech"));
        c.setGhiChuChot(rs.getString("GhiChuChot"));
        return c;
    }

    private GiaoDichCa mapGiaoDich(ResultSet rs) throws SQLException {
        GiaoDichCa g = new GiaoDichCa();
        g.setMaGiaoDich(rs.getLong("MaGiaoDich"));
        g.setMaCa(rs.getInt("MaCa"));
        g.setMaTK(rs.getInt("MaTK"));
        g.setTenNhanVien(rs.getString("TenNhanVien"));
        Timestamp ts = rs.getTimestamp("GhiLucUtc");
        if (ts != null) g.setGhiLucUtc(ts.toLocalDateTime());
        g.setLoai(rs.getString("Loai"));
        g.setSoTien(rs.getBigDecimal("SoTien"));
        g.setTienMat(rs.getBoolean("TienMat"));
        g.setNoiDung(rs.getString("NoiDung"));
        g.setLaTienCoc(rs.getBoolean("LaTienCoc"));
        g.setMaYeuCau(rs.getString("MaYeuCau"));
        Object pc = rs.getObject("MaPhieuCoc");
        if (pc != null) g.setMaPhieuCoc(((Number) pc).longValue());
        Object dv = rs.getObject("MaDatVe");
        if (dv != null) g.setMaDatVe(((Number) dv).intValue());
        Object tt = rs.getObject("MaThanhToan");
        if (tt != null) g.setMaThanhToan(((Number) tt).intValue());
        g.setTongHoaDon(rs.getBigDecimal("TongHoaDon"));
        g.setPhuongThuc(rs.getString("PhuongThuc"));
        return g;
    }
}
