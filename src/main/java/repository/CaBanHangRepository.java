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
     */
    public boolean isMigrationReady() {
        String sql = "SELECT CASE WHEN OBJECT_ID(N'dbo.CaBanHang', N'U') IS NOT NULL " +
                "AND OBJECT_ID(N'dbo.GiaoDichCa', N'U') IS NOT NULL " +
                "AND OBJECT_ID(N'dbo.USP_Ca_DuyetPhieu', N'P') IS NOT NULL AND OBJECT_ID(N'dbo.USP_Ca_BanGiao', N'P') IS NULL " +
                "AND OBJECT_ID(N'dbo.KhungCaBanHang', N'IF') IS NOT NULL AND COL_LENGTH('dbo.v_CaBanHang','TenNguoiMo') IS NOT NULL THEN 1 ELSE 0 END AS Ready";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt("Ready") == 1;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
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
                return mapCa(rs);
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
                if (rs.next()) return mapCa(rs);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<CaBanHang> getLichSuCa(int limit, Integer nguoiMo) {
        List<CaBanHang> list = new ArrayList<>();
        if (!isMigrationReady()) return list;
        int top = limit > 0 ? limit : 30;
        String sql = "SELECT TOP " + top + " v.* FROM dbo.v_CaBanHang v " +
                (nguoiMo == null ? "" : "WHERE v.MaTKMo=? ") + "ORDER BY v.MaCa DESC";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (nguoiMo != null) ps.setInt(1, nguoiMo);
            try (ResultSet rs = ps.executeQuery()) { while (rs.next()) list.add(mapCa(rs)); }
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
        if (user.isQuanLyCa()) return ca;
        // Nhân viên chỉ được bán nếu được phân công đứng ca này (hoặc ca mở chung không chỉ định riêng)
        if (ca.getMaNhanVien() == null || user.getMaTK().equals(ca.getMaNhanVien())) {
            return ca;
        }
        return null;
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
        try (Connection c=getConnection(); PreparedStatement ps=c.prepareStatement(
                "SELECT MaYeuCau,Loai,SoTien,NoiDung,TrangThai FROM dbo.DeNghiPhieuCa WHERE MaCa=? ORDER BY CASE WHEN TrangThai='CHO' THEN 0 ELSE 1 END, DuyetLucUtc DESC")) {
            ps.setInt(1,ca);
            try (ResultSet rs=ps.executeQuery()) {
                while(rs.next()) {
                    java.util.Map<String,Object> row=new java.util.HashMap<>();
                    for(String key : new String[]{"MaYeuCau","Loai","SoTien","NoiDung","TrangThai"}) row.put(key,rs.getObject(key));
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

    public void moCa(int maTK, BigDecimal tienDauCa, Integer maNhanVien) throws SQLException {
        try (Connection c = getConnection();
             PreparedStatement ps = c.prepareStatement("EXEC dbo.USP_Ca_Mo ?, ?, ?")) {
            ps.setInt(1, maTK);
            ps.setBigDecimal(2, tienDauCa);
            if (maNhanVien != null && maNhanVien > 0) {
                ps.setInt(3, maNhanVien);
            } else {
                ps.setNull(3, Types.INTEGER);
            }
            boolean result = ps.execute();
            while (result || ps.getUpdateCount() != -1) result = ps.getMoreResults();
        }
    }

    public void chotCa(int maCa, int maTK, BigDecimal tienThucDem, String ghiChu) throws SQLException {
        execute("EXEC dbo.USP_Ca_Chot ?, ?, ?, ?", maCa, maTK, tienThucDem, ghiChu);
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
