package repository;

import entity.ChiTietHoaDon;
import entity.HoaDon;
import entity.KhachHang;
import entity.Ve;

import java.math.BigDecimal;
import java.sql.*;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.*;

public class HoaDonRepository {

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

    private static final ThreadLocal<String> LAST_ERROR = new ThreadLocal<>();

    public String getLastError() {
        return LAST_ERROR.get();
    }

    private boolean hasCaBanHangTable(Connection conn) {
        try (PreparedStatement ps = conn.prepareStatement("SELECT CASE WHEN OBJECT_ID(N'dbo.CaBanHang', N'U') IS NOT NULL THEN 1 ELSE 0 END");
             ResultSet rs = ps.executeQuery()) {
            return rs.next() && rs.getInt(1) == 1;
        } catch (Exception e) {
            return false;
        }
    }

    private Integer getOpenCaId(Connection conn) throws SQLException {
        try (PreparedStatement ps = conn.prepareStatement("SELECT TOP 1 MaCa FROM dbo.CaBanHang WHERE DangMo = 1");
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : null;
        }
    }

    private boolean checkColumnExists(Connection conn, String tableName, String columnName) {
        try {
            DatabaseMetaData meta = conn.getMetaData();
            try (ResultSet rs = meta.getColumns(null, null, tableName, columnName)) {
                return rs.next();
            }
        } catch (Exception e) {
            return false;
        }
    }

    /**
     * Lấy danh sách hóa đơn kèm lọc từ khóa, khoảng ngày, phương thức thanh toán và trạng thái
     */
    public List<HoaDon> getAll(String keyword, String fromDate, String toDate, String phuongThuc) {
        return getAll(keyword, fromDate, toDate, phuongThuc, null);
    }

    public List<HoaDon> getAll(String keyword, String fromDate, String toDate, String phuongThuc, String trangThai) {
        List<HoaDon> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT h.MaDatVe, h.MaTK, h.NgayDat, h.TongTien, h.TienGiam, h.TrangThai, ");
        sql.append("tk.HoTen AS TenThuNgan, ");
        sql.append("kh.HoTen AS TenKH, kh.SDT AS SdtKH, ");
        sql.append("tt.PhuongThuc AS PhuongThucTT, ");
        sql.append("(SELECT COUNT(*) FROM Ve v WHERE v.MaDatVe = h.MaDatVe AND (v.TrangThai IS NULL OR v.TrangThai <> N'Đã hủy')) AS SoVe, ");
        sql.append("(SELECT COALESCE(SUM(ct.SoLuong), 0) FROM ChiTietHoaDon ct WHERE ct.MaDatVe = h.MaDatVe) AS SoMonFnb ");
        sql.append("FROM HoaDon h ");
        sql.append("LEFT JOIN TaiKhoan tk ON h.MaTK = tk.MaTK ");
        sql.append("LEFT JOIN KhachHang kh ON h.MaKH = kh.MaKH ");
        sql.append("LEFT JOIN ( ");
        sql.append("    SELECT MaDatVe, MAX(PhuongThuc) AS PhuongThuc ");
        sql.append("    FROM ThanhToan ");
        sql.append("    GROUP BY MaDatVe ");
        sql.append(") tt ON h.MaDatVe = tt.MaDatVe ");
        sql.append("WHERE 1=1 ");

        List<Object> params = new ArrayList<>();

        if (keyword != null && !keyword.trim().isEmpty()) {
            String kw = "%" + keyword.trim() + "%";
            sql.append("AND (CAST(h.MaDatVe AS VARCHAR) LIKE ? OR tk.HoTen LIKE ? OR kh.HoTen LIKE ? OR kh.SDT LIKE ?) ");
            params.add(kw);
            params.add(kw);
            params.add(kw);
            params.add(kw);
        }

        if (fromDate != null && !fromDate.trim().isEmpty()) {
            sql.append("AND h.NgayDat >= ? ");
            params.add(fromDate.trim() + " 00:00:00");
        }

        if (toDate != null && !toDate.trim().isEmpty()) {
            sql.append("AND h.NgayDat <= ? ");
            params.add(toDate.trim() + " 23:59:59");
        }

        if (phuongThuc != null && !phuongThuc.trim().isEmpty() && !"Tất cả".equalsIgnoreCase(phuongThuc.trim())) {
            sql.append("AND tt.PhuongThuc = ? ");
            params.add(phuongThuc.trim());
        }

        if (trangThai != null && !trangThai.trim().isEmpty() && !"Tất cả".equalsIgnoreCase(trangThai.trim())) {
            sql.append("AND h.TrangThai = ? ");
            params.add(trangThai.trim());
        }

        sql.append("ORDER BY h.NgayDat DESC, h.MaDatVe DESC");

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {

            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    HoaDon hd = new HoaDon();
                    hd.setMaDatVe(rs.getInt("MaDatVe"));
                    hd.setMaTK(rs.getInt("MaTK"));
                    Timestamp ts = rs.getTimestamp("NgayDat");
                    if (ts != null) {
                        hd.setNgayDat(ts.toLocalDateTime());
                    }
                    hd.setTongTien(rs.getBigDecimal("TongTien"));
                    hd.setTienGiam(rs.getBigDecimal("TienGiam"));
                    hd.setTrangThai(rs.getString("TrangThai"));
                    hd.setTenThuNgan(rs.getString("TenThuNgan"));
                    hd.setTenKhachHang(rs.getString("TenKH"));
                    hd.setSdtKhachHang(rs.getString("SdtKH"));
                    String pt = rs.getString("PhuongThucTT");
                    hd.setPhuongThuc(pt != null ? pt : "Tiền mặt");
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

    /**
     * Lấy thông tin chi tiết đầy đủ của 1 hóa đơn (bao gồm danh sách vé & combo)
     */
    public HoaDon getById(int maDatVe) {
        HoaDon hd = null;
        String sqlHd = "SELECT h.MaDatVe, h.MaTK, h.NgayDat, h.TongTien, h.TienGiam, h.TrangThai, " +
                "tk.HoTen AS TenThuNgan, " +
                "kh.HoTen AS TenKH, kh.SDT AS SdtKH, " +
                "tt.PhuongThuc AS PhuongThucTT " +
                "FROM HoaDon h " +
                "LEFT JOIN TaiKhoan tk ON h.MaTK = tk.MaTK " +
                "LEFT JOIN KhachHang kh ON h.MaKH = kh.MaKH " +
                "LEFT JOIN (SELECT MaDatVe, MAX(PhuongThuc) AS PhuongThuc FROM ThanhToan GROUP BY MaDatVe) tt ON h.MaDatVe = tt.MaDatVe " +
                "WHERE h.MaDatVe = ?";

        try (Connection conn = getConnection()) {
            try (PreparedStatement ps = conn.prepareStatement(sqlHd)) {
                ps.setInt(1, maDatVe);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        hd = new HoaDon();
                        hd.setMaDatVe(rs.getInt("MaDatVe"));
                        hd.setMaTK(rs.getInt("MaTK"));
                        Timestamp ts = rs.getTimestamp("NgayDat");
                        if (ts != null) {
                            hd.setNgayDat(ts.toLocalDateTime());
                        }
                        hd.setTongTien(rs.getBigDecimal("TongTien"));
                        hd.setTienGiam(rs.getBigDecimal("TienGiam"));
                        hd.setTrangThai(rs.getString("TrangThai"));
                        hd.setTenThuNgan(rs.getString("TenThuNgan"));
                        hd.setTenKhachHang(rs.getString("TenKH"));
                        hd.setSdtKhachHang(rs.getString("SdtKH"));
                        String pt = rs.getString("PhuongThucTT");
                        hd.setPhuongThuc(pt != null ? pt : "Tiền mặt");
                    }
                }
            }

            if (hd == null) return null;

            // Lấy danh sách Vé
            String sqlVe = "SELECT v.MaVe, v.MaDatVe, v.MaSuat, v.MaGhe, v.GiaVe, v.MaQR, v.TrangThai, " +
                    "g.HangGhe, g.SoGhe, " +
                    "p.TenPhim, pc.TenPhong, sc.NgayChieu, sc.GioBatDau " +
                    "FROM Ve v " +
                    "LEFT JOIN Ghe g ON v.MaGhe = g.MaGhe " +
                    "LEFT JOIN SuatChieu sc ON v.MaSuat = sc.MaSuat " +
                    "LEFT JOIN Phim p ON sc.MaPhim = p.MaPhim " +
                    "LEFT JOIN PhongChieu pc ON sc.MaPhong = pc.MaPhong " +
                    "WHERE v.MaDatVe = ? " +
                    "ORDER BY v.MaVe ASC";

            try (PreparedStatement ps = conn.prepareStatement(sqlVe)) {
                ps.setInt(1, maDatVe);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Ve ve = new Ve();
                        ve.setMaVe(rs.getInt("MaVe"));
                        ve.setMaDatVe(rs.getInt("MaDatVe"));
                        ve.setMaSuat(rs.getInt("MaSuat"));
                        ve.setMaGhe(rs.getInt("MaGhe"));
                        ve.setGiaVe(rs.getBigDecimal("GiaVe"));
                        ve.setMaQR(rs.getString("MaQR"));
                        ve.setTrangThai(rs.getString("TrangThai"));

                        String hang = rs.getString("HangGhe");
                        int so = rs.getInt("SoGhe");
                        ve.setTenGhe((hang != null ? hang : "") + (so > 0 ? so : ""));
                        ve.setTenPhim(rs.getString("TenPhim"));
                        ve.setTenPhong(rs.getString("TenPhong"));

                        java.sql.Date d = rs.getDate("NgayChieu");
                        if (d != null) ve.setNgayChieu(d.toString());

                        Time t = rs.getTime("GioBatDau");
                        if (t != null) ve.setGioChieu(t.toString().substring(0, 5));

                        hd.getDanhSachVe().add(ve);
                    }
                }
            }

            // Lấy danh sách Combo / Sản phẩm lẻ (ChiTietHoaDon)
            boolean hasMaSPCol = checkColumnExists(conn, "ChiTietHoaDon", "MaSP");
            String sqlCombo;
            if (hasMaSPCol) {
                sqlCombo = "SELECT ct.MaChiTiet, ct.MaDatVe, ct.MaCombo, ct.MaSP, ct.SoLuong, ct.DonGia, " +
                        "COALESCE(cb.TenCombo, sp.TenSP, N'Sản phẩm F&B') AS TenCombo " +
                        "FROM ChiTietHoaDon ct " +
                        "LEFT JOIN Combo cb ON ct.MaCombo = cb.MaCombo " +
                        "LEFT JOIN SanPham sp ON ct.MaSP = sp.MaSP " +
                        "WHERE ct.MaDatVe = ?";
            } else {
                sqlCombo = "SELECT ct.MaChiTiet, ct.MaDatVe, ct.MaCombo, ct.SoLuong, ct.DonGia, " +
                        "cb.TenCombo " +
                        "FROM ChiTietHoaDon ct " +
                        "LEFT JOIN Combo cb ON ct.MaCombo = cb.MaCombo " +
                        "WHERE ct.MaDatVe = ?";
            }

            try (PreparedStatement ps = conn.prepareStatement(sqlCombo)) {
                ps.setInt(1, maDatVe);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        ChiTietHoaDon ct = new ChiTietHoaDon();
                        ct.setMaChiTiet(rs.getInt("MaChiTiet"));
                        ct.setMaDatVe(rs.getInt("MaDatVe"));
                        ct.setMaCombo(rs.getInt("MaCombo"));
                        if (hasMaSPCol) {
                            Object spObj = rs.getObject("MaSP");
                            if (spObj != null) ct.setMaSP(((Number) spObj).intValue());
                        }
                        ct.setSoLuong(rs.getInt("SoLuong"));
                        ct.setDonGia(rs.getBigDecimal("DonGia"));
                        ct.setTenCombo(rs.getString("TenCombo"));
                        hd.getDanhSachChiTiet().add(ct);
                    }
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return hd;
    }

    /**
     * Tạo hóa đơn, vé, chi tiết combo và bản ghi thanh toán trong 1 transaction an toàn
     */
    public int taoHoaDonThanhToan(int maTK, String maKH, BigDecimal tongTien, BigDecimal tienGiam,
                                  String phuongThuc, List<Ve> listVe, List<ChiTietHoaDon> listCombo) {
        return taoHoaDonThanhToan(maTK, maKH, null, tongTien, tienGiam, phuongThuc, listVe, listCombo, false);
    }

    public int taoHoaDonThanhToan(int maTK, String maKH, BigDecimal tongTien, BigDecimal tienGiam,
                                  String phuongThuc, List<Ve> listVe, List<ChiTietHoaDon> listCombo, boolean isPending) {
        return taoHoaDonThanhToan(maTK, maKH, null, tongTien, tienGiam, phuongThuc, listVe, listCombo, isPending);
    }

    /**
     * Tạo hóa đơn với tùy chọn Lưu tạm (Chờ thanh toán) hoặc Hoàn tất ngay, hỗ trợ lưu Mã Khuyến Mãi (MaKM)
     */
    public int taoHoaDonThanhToan(int maTK, String maKH, Integer maKM, BigDecimal tongTien, BigDecimal tienGiam,
                                  String phuongThuc, List<Ve> listVe, List<ChiTietHoaDon> listCombo, boolean isPending) {
        BigDecimal tienGiamDiem = (maKM == null || maKM <= 0) ? tienGiam : BigDecimal.ZERO;
        return taoHoaDonThanhToan(maTK, maKH, maKM, tongTien, tienGiam, tienGiamDiem, phuongThuc, listVe, listCombo, isPending);
    }

    /**
     * Kiểm tra ngắn gọn xem suất chiếu còn mở không, ghế có hỏng/bảo trì hoặc đã bán chưa.
     * Trả về thông báo lỗi nếu có vấn đề, hoặc null nếu hợp lệ.
     */
    public String kiemTraGheHopLe(int maSuat, List<Integer> danhSachMaGhe) {
        if (danhSachMaGhe == null || danhSachMaGhe.isEmpty()) return null;

        String sqlSuat = "SELECT sc.TrangThai, sc.NgayChieu, sc.GioBatDau, p.TrangThai AS TTPhim, p.TenPhim " +
                         "FROM SuatChieu sc LEFT JOIN Phim p ON sc.MaPhim = p.MaPhim WHERE sc.MaSuat = ?";
        String sqlGhe = "SELECT g.HangGhe, g.SoGhe, g.TrangThai AS TTGhe, v.TrangThai AS TTVe " +
                        "FROM Ghe g LEFT JOIN Ve v ON g.MaGhe = v.MaGhe AND v.MaSuat = ? AND v.TrangThai <> N'Đã hủy' " +
                        "WHERE g.MaGhe = ?";

        try (Connection conn = getConnection();
             PreparedStatement psSuat = conn.prepareStatement(sqlSuat);
             PreparedStatement psGhe = conn.prepareStatement(sqlGhe)) {

            // 1. Kiểm tra suất chiếu & trạng thái phim
            psSuat.setInt(1, maSuat);
            try (ResultSet rs = psSuat.executeQuery()) {
                if (!rs.next()) return "Suất chiếu không tồn tại!";
                String tt = rs.getString("TrangThai");
                if ("Đã hủy".equalsIgnoreCase(tt) || "Đã đóng bán".equalsIgnoreCase(tt) || "Đã chiếu".equalsIgnoreCase(tt)) {
                    return "Suất chiếu đã " + tt.toLowerCase() + "!";
                }
                String ttPhim = rs.getString("TTPhim");
                String tenPhim = rs.getString("TenPhim");
                if (ttPhim == null || !"Đang chiếu".equalsIgnoreCase(ttPhim.trim())) {
                    return "Phim '" + (tenPhim != null ? tenPhim : "") + "' đã ngừng chiếu hoặc chưa mở chiếu, không thể bán vé!";
                }
                java.sql.Date ngay = rs.getDate("NgayChieu");
                Time gio = rs.getTime("GioBatDau");
                if (ngay != null && gio != null) {
                    LocalDate today = LocalDate.now();
                    LocalDate showDate = ngay.toLocalDate();
                    if (showDate.isBefore(today) || (showDate.isEqual(today) && !gio.toLocalTime().isAfter(java.time.LocalTime.now()))) {
                        return "Suất chiếu đã bắt đầu/qua giờ, hệ thống đã đóng bán vé!";
                    }
                }
            }

            // 2. Kiểm tra từng ghế (bảo trì / đã bán)
            for (Integer maGhe : danhSachMaGhe) {
                psGhe.setInt(1, maSuat);
                psGhe.setInt(2, maGhe);
                try (ResultSet rs = psGhe.executeQuery()) {
                    if (!rs.next()) return "Ghế #" + maGhe + " không còn tồn tại!";
                    String tenGhe = rs.getString("HangGhe") + rs.getInt("SoGhe");
                    String ttGhe = rs.getString("TTGhe");
                    if ("Bảo trì".equalsIgnoreCase(ttGhe) || "Hỏng".equalsIgnoreCase(ttGhe)) {
                        return "Ghế " + tenGhe + " đang bảo trì/hỏng! Vui lòng chọn ghế khác.";
                    }
                    if (rs.getString("TTVe") != null) {
                        return "Ghế " + tenGhe + " vừa có người mua ở tab/quầy khác!";
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Kiểm tra ngắn gọn Combo / Sản phẩm lẻ trước khi thanh toán (còn bán, đúng giá, đủ tồn kho).
     */
    public String kiemTraComboHopLe(List<ChiTietHoaDon> danhSachCombo) {
        if (danhSachCombo == null || danhSachCombo.isEmpty()) return null;

        String sqlCombo = "SELECT TenCombo, GiaCombo, TrangThai, SoLuongTon FROM Combo WHERE MaCombo = ?";
        String sqlSP = "SELECT TenSP, GiaBan, SoLuongTon, TrangThai FROM SanPham WHERE MaSP = ?";

        try (Connection conn = getConnection();
             PreparedStatement psCombo = conn.prepareStatement(sqlCombo);
             PreparedStatement psSP = conn.prepareStatement(sqlSP)) {

            for (ChiTietHoaDon ct : danhSachCombo) {
                if (ct.getSoLuong() == null || ct.getSoLuong() <= 0) continue;

                if (ct.getMaCombo() != null && ct.getMaCombo() > 0) {
                    psCombo.setInt(1, ct.getMaCombo());
                    try (ResultSet rs = psCombo.executeQuery()) {
                        if (!rs.next()) return "Một gói Combo đã bị xóa ở tab khác!";
                        String ten = rs.getString("TenCombo");
                        String tt = rs.getString("TrangThai");
                        BigDecimal giaDb = rs.getBigDecimal("GiaCombo");
                        int ton = rs.getInt("SoLuongTon");

                        if (tt != null && !"Đang bán".equalsIgnoreCase(tt.trim())) {
                            return "Combo '" + ten + "' đã ngừng bán ở tab khác!";
                        }
                        if (ct.getDonGia() != null && giaDb != null && giaDb.compareTo(ct.getDonGia()) != 0) {
                            return "Giá Combo '" + ten + "' vừa được cập nhật ở tab khác! Vui lòng tải lại đơn.";
                        }
                        if (ton < ct.getSoLuong()) {
                            return "Combo '" + ten + "' chỉ còn " + ton + " suất trong kho!";
                        }
                    }
                } else if (ct.getMaSP() != null && ct.getMaSP() > 0) {
                    psSP.setInt(1, ct.getMaSP());
                    try (ResultSet rs = psSP.executeQuery()) {
                        if (!rs.next()) return "Một sản phẩm lẻ đã bị xóa ở tab khác!";
                        String ten = rs.getString("TenSP");
                        String tt = rs.getString("TrangThai");
                        BigDecimal giaDb = rs.getBigDecimal("GiaBan");
                        int ton = rs.getInt("SoLuongTon");

                        if (tt != null && !("Đang kinh doanh".equalsIgnoreCase(tt.trim()) || "Đang bán".equalsIgnoreCase(tt.trim()))) {
                            return "Sản phẩm '" + ten + "' đã ngừng bán ở tab khác!";
                        }
                        if (ct.getDonGia() != null && giaDb != null && giaDb.compareTo(ct.getDonGia()) != 0) {
                            return "Giá sản phẩm '" + ten + "' vừa được cập nhật ở tab khác! Vui lòng tải lại đơn.";
                        }
                        if (ton < ct.getSoLuong()) {
                            return "Sản phẩm '" + ten + "' chỉ còn " + ton + " trong kho!";
                        }
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public int taoHoaDonThanhToan(int maTK, String maKH, Integer maKM, BigDecimal tongTien, BigDecimal tienGiam, BigDecimal tienGiamDiem,
                                  String phuongThuc, List<Ve> listVe, List<ChiTietHoaDon> listCombo, boolean isPending) {
        return taoHoaDonThanhToan(maTK, maKH, maKM, tongTien, tienGiam, tienGiamDiem, phuongThuc, listVe, listCombo, isPending, null);
    }

    public int taoHoaDonThanhToan(int maTK, String maKH, Integer maKM, BigDecimal tongTien, BigDecimal tienGiam, BigDecimal tienGiamDiem,
                                  String phuongThuc, List<Ve> listVe, List<ChiTietHoaDon> listCombo, boolean isPending, Long maPhieuCoc) {
        LAST_ERROR.remove();
        Connection conn = null;
        int generatedMaDatVe = -1;

        String trangThaiHD = isPending ? "Chờ thanh toán" : "Đã hoàn tất";
        String trangThaiVe = isPending ? "Chờ thanh toán" : "Đã bán";

        try {
            conn = getConnection();
            conn.setAutoCommit(false);

            boolean useShift = hasCaBanHangTable(conn);
            Integer maCaMo = null;
            int effectiveMaTK = maTK > 0 ? maTK : 1;
            if (useShift) {
                maCaMo = getOpenCaId(conn);
                if (maCaMo == null) {
                    LAST_ERROR.set("Chưa có ca bán hàng nào đang mở! Vui lòng mở ca trước khi lập hóa đơn.");
                    conn.rollback();
                    return -1;
                }
                // 1. Khóa ca và kiểm tra quyền ThuNgan / QuanLy trước khi ghi hóa đơn
                try (PreparedStatement psKhoa = conn.prepareStatement("EXEC dbo.USP_Ca_Khoa @MaTK = ?, @MaCa = ?")) {
                    psKhoa.setInt(1, effectiveMaTK);
                    psKhoa.setInt(2, maCaMo);
                    psKhoa.execute();
                }
            }

            boolean hasMaKH = checkColumnExists(conn, "HoaDon", "MaKH");
            boolean hasTienGiam = checkColumnExists(conn, "HoaDon", "TienGiam");
            boolean hasMaKM = checkColumnExists(conn, "HoaDon", "MaKM");

            // 1. Insert vào HoaDon
            StringBuilder insertHd = new StringBuilder("INSERT INTO HoaDon (MaTK, NgayDat, TongTien");
            if (hasTienGiam) insertHd.append(", TienGiam");
            if (hasMaKH && maKH != null && !maKH.trim().isEmpty()) insertHd.append(", MaKH");
            if (hasMaKM && maKM != null && maKM > 0) insertHd.append(", MaKM");
            insertHd.append(", TrangThai) VALUES (?, ?, ?");
            if (hasTienGiam) insertHd.append(", ?");
            if (hasMaKH && maKH != null && !maKH.trim().isEmpty()) insertHd.append(", ?");
            if (hasMaKM && maKM != null && maKM > 0) insertHd.append(", ?");
            insertHd.append(", ?)");

            try (PreparedStatement psHd = conn.prepareStatement(insertHd.toString(), Statement.RETURN_GENERATED_KEYS)) {
                int col = 1;
                psHd.setInt(col++, maTK > 0 ? maTK : 1);
                psHd.setTimestamp(col++, new Timestamp(System.currentTimeMillis()));
                psHd.setBigDecimal(col++, tongTien != null ? tongTien : BigDecimal.ZERO);
                if (hasTienGiam) {
                    psHd.setBigDecimal(col++, tienGiam != null ? tienGiam : BigDecimal.ZERO);
                }
                if (hasMaKH && maKH != null && !maKH.trim().isEmpty()) {
                    psHd.setString(col++, maKH.trim());
                }
                if (hasMaKM && maKM != null && maKM > 0) {
                    psHd.setInt(col++, maKM);
                }
                psHd.setString(col++, trangThaiHD);

                psHd.executeUpdate();
                try (ResultSet rsKeys = psHd.getGeneratedKeys()) {
                    if (rsKeys.next()) {
                        generatedMaDatVe = rsKeys.getInt(1);
                    }
                }
            }

            if (generatedMaDatVe <= 0) {
                conn.rollback();
                return -1;
            }

            // 2. Xóa vé cũ nếu trước đó đã bị hủy, rồi thêm mới vé (để DB tự chặn nếu trùng)
            if (listVe != null && !listVe.isEmpty()) {
                String sqlDeleteCancelled = "DELETE FROM Ve WHERE MaSuat = ? AND MaGhe = ? AND TrangThai = N'Đã hủy'";
                String sqlInsertVe = "INSERT INTO Ve (MaDatVe, MaSuat, MaGhe, GiaVe, MaQR, TrangThai) VALUES (?, ?, ?, ?, ?, ?)";
                try (PreparedStatement psDel = conn.prepareStatement(sqlDeleteCancelled);
                     PreparedStatement psVe = conn.prepareStatement(sqlInsertVe)) {
                    for (Ve v : listVe) {
                        int mSuat = v.getMaSuat() != null ? v.getMaSuat() : 1;
                        int mGhe = v.getMaGhe() != null ? v.getMaGhe() : 1;
                        BigDecimal gVe = v.getGiaVe() != null ? v.getGiaVe() : BigDecimal.ZERO;

                        String qrCode = v.getMaQR();
                        if (qrCode == null || qrCode.trim().isEmpty()) {
                            qrCode = "CINEMAX-HD" + generatedMaDatVe + "-S" + mSuat + "-G" + mGhe + "-" +
                                    UUID.randomUUID().toString().substring(0, 8).toUpperCase();
                        }

                        psDel.setInt(1, mSuat);
                        psDel.setInt(2, mGhe);
                        psDel.executeUpdate();

                        psVe.setInt(1, generatedMaDatVe);
                        psVe.setInt(2, mSuat);
                        psVe.setInt(3, mGhe);
                        psVe.setBigDecimal(4, gVe);
                        psVe.setString(5, qrCode);
                        psVe.setString(6, trangThaiVe);
                        psVe.executeUpdate();
                    }
                }
            }

            // 3. Insert danh sách ChiTietHoaDon (Gói Combo & Sản phẩm bán lẻ)
            if (listCombo != null && !listCombo.isEmpty()) {
                boolean hasMaSPCol = checkColumnExists(conn, "ChiTietHoaDon", "MaSP");
                String sqlCombo;
                if (hasMaSPCol) {
                    sqlCombo = "INSERT INTO ChiTietHoaDon (MaDatVe, MaSP, MaCombo, SoLuong, DonGia) VALUES (?, ?, ?, ?, ?)";
                } else {
                    sqlCombo = "INSERT INTO ChiTietHoaDon (MaDatVe, MaCombo, SoLuong, DonGia) VALUES (?, ?, ?, ?)";
                }

                try (PreparedStatement psCombo = conn.prepareStatement(sqlCombo)) {
                    for (ChiTietHoaDon ct : listCombo) {
                        if (ct.getSoLuong() == null || ct.getSoLuong() <= 0) continue;
                        if (ct.getMaCombo() == null && ct.getMaSP() == null) continue;

                        if (hasMaSPCol) {
                            psCombo.setInt(1, generatedMaDatVe);
                            if (ct.getMaSP() != null && ct.getMaSP() > 0) {
                                psCombo.setInt(2, ct.getMaSP());
                            } else {
                                psCombo.setNull(2, java.sql.Types.INTEGER);
                            }
                            if (ct.getMaCombo() != null && ct.getMaCombo() > 0) {
                                psCombo.setInt(3, ct.getMaCombo());
                            } else {
                                psCombo.setNull(3, java.sql.Types.INTEGER);
                            }
                            psCombo.setInt(4, ct.getSoLuong());
                            psCombo.setBigDecimal(5, ct.getDonGia() != null ? ct.getDonGia() : BigDecimal.ZERO);
                        } else {
                            psCombo.setInt(1, generatedMaDatVe);
                            psCombo.setInt(2, ct.getMaCombo() != null ? ct.getMaCombo() : 1);
                            psCombo.setInt(3, ct.getSoLuong());
                            psCombo.setBigDecimal(4, ct.getDonGia() != null ? ct.getDonGia() : BigDecimal.ZERO);
                        }
                        psCombo.addBatch();
                    }
                    psCombo.executeBatch();
                }

                // Trừ số lượng tồn kho của Combo và Sản phẩm bán lẻ ngay khi tạo hóa đơn
                String sqlDeductCombo = "UPDATE Combo SET SoLuongTon = SoLuongTon - ? WHERE MaCombo = ? AND SoLuongTon >= ?";
                String sqlDeductSP = "UPDATE SanPham SET SoLuongTon = SoLuongTon - ? WHERE MaSP = ? AND SoLuongTon >= ?";
                try (PreparedStatement psDedCombo = conn.prepareStatement(sqlDeductCombo);
                     PreparedStatement psDedSP = conn.prepareStatement(sqlDeductSP)) {
                    for (ChiTietHoaDon ct : listCombo) {
                        if (ct.getSoLuong() == null || ct.getSoLuong() <= 0) continue;
                        int qty = ct.getSoLuong();
                        if (ct.getMaSP() != null && ct.getMaSP() > 0) {
                            psDedSP.setInt(1, qty);
                            psDedSP.setInt(2, ct.getMaSP());
                            psDedSP.setInt(3, qty);
                            if (psDedSP.executeUpdate() == 0) {
                                conn.rollback();
                                return -1;
                            }
                        } else if (ct.getMaCombo() != null && ct.getMaCombo() > 0) {
                            psDedCombo.setInt(1, qty);
                            psDedCombo.setInt(2, ct.getMaCombo());
                            psDedCombo.setInt(3, qty);
                            if (psDedCombo.executeUpdate() == 0) {
                                conn.rollback();
                                return -1;
                            }
                        }
                    }
                }
            }

            // 4. Insert vào ThanhToan (nếu dùng CaBanHang: luôn tạo ở Chờ xử lý rồi gọi USP_Ca_ThuHoaDon để chốt Thành công + ghi GiaoDichCa)
            String initialTTStatus = useShift ? "Chờ xử lý" : (isPending ? "Chờ xử lý" : "Thành công");
            int generatedMaTT = -1;
            String sqlTT = "INSERT INTO ThanhToan (MaDatVe, PhuongThuc, NgayThanhToan, TrangThai) VALUES (?, ?, ?, ?)";
            try (PreparedStatement psTT = conn.prepareStatement(sqlTT, Statement.RETURN_GENERATED_KEYS)) {
                psTT.setInt(1, generatedMaDatVe);
                psTT.setString(2, (phuongThuc != null && !phuongThuc.trim().isEmpty()) ? phuongThuc.trim() : "Tiền mặt");
                psTT.setTimestamp(3, new Timestamp(System.currentTimeMillis()));
                psTT.setString(4, initialTTStatus);
                psTT.executeUpdate();
                try (ResultSet rsKeyTT = psTT.getGeneratedKeys()) {
                    if (rsKeyTT.next()) {
                        generatedMaTT = rsKeyTT.getInt(1);
                    }
                }
            }

            if (useShift && maCaMo != null) {
                try (PreparedStatement psGan = conn.prepareStatement("EXEC dbo.USP_Ca_GanHoaDon @MaCa = ?, @MaTK = ?, @MaDatVe = ?")) {
                    psGan.setInt(1, maCaMo);
                    psGan.setInt(2, effectiveMaTK);
                    psGan.setInt(3, generatedMaDatVe);
                    psGan.execute();
                }
                if (!isPending && generatedMaTT > 0) {
                    try (PreparedStatement psThu = conn.prepareStatement("EXEC dbo.USP_Ca_ThuHoaDon @MaCa = ?, @MaTK = ?, @MaThanhToan = ?, @MaPhieuCoc = ?")) {
                        psThu.setInt(1, maCaMo);
                        psThu.setInt(2, effectiveMaTK);
                        psThu.setInt(3, generatedMaTT);
                        if (maPhieuCoc != null && maPhieuCoc > 0) {
                            psThu.setLong(4, maPhieuCoc);
                        } else {
                            psThu.setNull(4, Types.BIGINT);
                        }
                        psThu.execute();
                    }
                }
            }

            // 5. Cập nhật điểm tích lũy Khách hàng (chỉ khi hoàn tất thanh toán, và chỉ trừ điểm theo tienGiamDiem - không trừ nhầm tiền giảm Voucher)
            if (!isPending && maKH != null && !maKH.trim().isEmpty()) {
                try {
                    int diemCong = (tongTien != null) ? tongTien.intValue() / 10000 : 0;
                    int diemTru = (tienGiamDiem != null) ? tienGiamDiem.intValue() / 1000 : 0;
                    int delta = diemCong - diemTru;

                    String sqlKh = "UPDATE KhachHang SET DiemTichLuy = CASE WHEN DiemTichLuy + ? < 0 THEN 0 ELSE DiemTichLuy + ? END WHERE MaKH = ?";
                    try (PreparedStatement psKh = conn.prepareStatement(sqlKh)) {
                        psKh.setInt(1, delta);
                        psKh.setInt(2, delta);
                        psKh.setString(3, maKH.trim());
                        psKh.executeUpdate();
                    }
                } catch (Exception ex) {
                    System.err.println("Bỏ qua lỗi cập nhật điểm KH: " + ex.getMessage());
                }
            }

            conn.commit();
            return generatedMaDatVe;

        } catch (Exception e) {
            e.printStackTrace();
            LAST_ERROR.set(e.getMessage());
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ignored) {}
            }
            return -1;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException ignored) {}
            }
        }
    }

    /**
     * Thống kê tổng hợp doanh thu và số lượng đơn hàng
     */
    public Map<String, Object> getThongKe() {
        Map<String, Object> map = new HashMap<>();
        BigDecimal tongDoanhThu = BigDecimal.ZERO;
        BigDecimal doanhThuHomNay = BigDecimal.ZERO;
        int tongHoaDon = 0;
        int hoaDonHomNay = 0;

        // Chỉ tính hóa đơn đã hoàn tất và có thanh toán thành công.
        // Hóa đơn "Chờ thanh toán" không được tính vào doanh thu dù chưa bị hủy.
        String paidInvoiceCondition = "TrangThai = N'Đã hoàn tất' " +
                "AND EXISTS (SELECT 1 FROM ThanhToan tt " +
                "WHERE tt.MaDatVe = HoaDon.MaDatVe AND tt.TrangThai = N'Thành công')";
        String sqlTong = "SELECT COUNT(*) AS TongHD, SUM(TongTien) AS TongTien FROM HoaDon WHERE " +
                paidInvoiceCondition;
        String sqlToday = "SELECT COUNT(*) AS HDToday, SUM(TongTien) AS TienToday FROM HoaDon " +
                "WHERE " + paidInvoiceCondition + " " +
                "AND CONVERT(date, NgayDat) = CONVERT(date, GETDATE())";

        try (Connection conn = getConnection()) {
            try (Statement st = conn.createStatement();
                 ResultSet rs = st.executeQuery(sqlTong)) {
                if (rs.next()) {
                    tongHoaDon = rs.getInt("TongHD");
                    BigDecimal bd = rs.getBigDecimal("TongTien");
                    if (bd != null) tongDoanhThu = bd;
                }
            }

            try (Statement st = conn.createStatement();
                 ResultSet rs = st.executeQuery(sqlToday)) {
                if (rs.next()) {
                    hoaDonHomNay = rs.getInt("HDToday");
                    BigDecimal bd = rs.getBigDecimal("TienToday");
                    if (bd != null) doanhThuHomNay = bd;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        map.put("tongDoanhThu", tongDoanhThu);
        map.put("doanhThuHomNay", doanhThuHomNay);
        map.put("tongHoaDon", tongHoaDon);
        map.put("hoaDonHomNay", hoaDonHomNay);
        return map;
    }

    /**
     * Tìm khách hàng theo Số điện thoại hoặc Mã KH
     */
    public KhachHang timKhachHangTheoSDT(String sdt) {
        if (sdt == null || sdt.trim().isEmpty()) return null;
        try (Connection conn = getConnection()) {
            boolean hasNgaySinh = checkColumnExists(conn, "KhachHang", "NgaySinh");
            String sql = hasNgaySinh
                    ? "SELECT MaKH, HoTen, SDT, DiemTichLuy, GioiTinh, NgaySinh FROM KhachHang WHERE SDT = ? OR MaKH = ?"
                    : "SELECT MaKH, HoTen, SDT, DiemTichLuy, GioiTinh FROM KhachHang WHERE SDT = ? OR MaKH = ?";
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, sdt.trim());
                ps.setString(2, sdt.trim());
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        KhachHang kh = new KhachHang();
                        kh.setMaKH(rs.getString("MaKH"));
                        kh.setHoTen(rs.getString("HoTen"));
                        kh.setSdt(rs.getString("SDT"));
                        kh.setDiemTichLuy(rs.getInt("DiemTichLuy"));
                        kh.setGioiTinh(rs.getString("GioiTinh"));
                        if (hasNgaySinh) {
                            java.sql.Date ns = rs.getDate("NgaySinh");
                            if (ns != null) kh.setNgaySinh(ns.toLocalDate());
                        }
                        return kh;
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Tạo nhanh khách hàng mới nếu chưa có trong hệ thống khi thanh toán
     */
    public KhachHang taoKhachHangNhanh(String hoTen, String sdt) {
        if (sdt == null || sdt.trim().isEmpty()) return null;
        KhachHang existing = timKhachHangTheoSDT(sdt);
        if (existing != null) return existing;

        String newMaKH = "KH" + System.currentTimeMillis() % 100000;
        String sql = "INSERT INTO KhachHang (MaKH, HoTen, SDT, DiemTichLuy, GioiTinh) VALUES (?, ?, ?, 0, N'Khác')";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, newMaKH);
            ps.setString(2, (hoTen != null && !hoTen.trim().isEmpty()) ? hoTen.trim() : "Khách hàng " + sdt);
            ps.setString(3, sdt.trim());
            ps.executeUpdate();

            KhachHang kh = new KhachHang();
            kh.setMaKH(newMaKH);
            kh.setHoTen(hoTen);
            kh.setSdt(sdt);
            kh.setDiemTichLuy(0);
            return kh;
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    /**
     * Hoàn tất thanh toán cho hóa đơn đang "Chờ thanh toán"
     */
    public boolean hoanTatThanhToan(int maDatVe, String phuongThuc) {
        return hoanTatThanhToan(maDatVe, 1, phuongThuc, null);
    }

    public boolean hoanTatThanhToan(int maDatVe, int maTK, String phuongThuc, Long maPhieuCoc) {
        LAST_ERROR.remove();
        Connection conn = null;
        try {
            conn = getConnection();
            conn.setAutoCommit(false);

            boolean useShift = hasCaBanHangTable(conn);
            Integer maCaMo = null;
            int effectiveMaTK = maTK > 0 ? maTK : 1;
            if (useShift) {
                maCaMo = getOpenCaId(conn);
                if (maCaMo == null) {
                    LAST_ERROR.set("Chưa có ca bán hàng nào đang mở! Vui lòng mở ca trước khi thu tiền hóa đơn.");
                    conn.rollback();
                    return false;
                }
                try (PreparedStatement psKhoa = conn.prepareStatement("EXEC dbo.USP_Ca_Khoa @MaTK = ?, @MaCa = ?")) {
                    psKhoa.setInt(1, effectiveMaTK);
                    psKhoa.setInt(2, maCaMo);
                    psKhoa.execute();
                }
            }

            // 1. Cập nhật trạng thái Hóa đơn -> "Đã hoàn tất"
            String sqlHd = "UPDATE HoaDon SET TrangThai = N'Đã hoàn tất' WHERE MaDatVe = ?";
            try (PreparedStatement ps = conn.prepareStatement(sqlHd)) {
                ps.setInt(1, maDatVe);
                ps.executeUpdate();
            }

            // 2. Cập nhật trạng thái Vé -> "Đã bán"
            String sqlVe = "UPDATE Ve SET TrangThai = N'Đã bán' WHERE MaDatVe = ? AND (TrangThai = N'Chờ thanh toán' OR TrangThai IS NULL)";
            try (PreparedStatement ps = conn.prepareStatement(sqlVe)) {
                ps.setInt(1, maDatVe);
                ps.executeUpdate();
            }

            // 3. Cập nhật / Tạo ThanhToan và gọi USP_Ca_ThuHoaDon nếu dùng ca bán hàng
            String finalMethod = (phuongThuc != null && !phuongThuc.trim().isEmpty()) ? phuongThuc.trim() : "Tiền mặt";
            if (useShift && maCaMo != null) {
                int maTT = -1;
                String sqlFindTT = "SELECT TOP 1 MaThanhToan FROM ThanhToan WHERE MaDatVe = ? AND TrangThai = N'Chờ xử lý' ORDER BY MaThanhToan DESC";
                try (PreparedStatement psF = conn.prepareStatement(sqlFindTT)) {
                    psF.setInt(1, maDatVe);
                    try (ResultSet rsF = psF.executeQuery()) {
                        if (rsF.next()) maTT = rsF.getInt(1);
                    }
                }
                if (maTT > 0) {
                    try (PreparedStatement psUp = conn.prepareStatement("UPDATE ThanhToan SET PhuongThuc = ? WHERE MaThanhToan = ?")) {
                        psUp.setString(1, finalMethod);
                        psUp.setInt(2, maTT);
                        psUp.executeUpdate();
                    }
                } else {
                    String sqlInsertTT = "INSERT INTO ThanhToan (MaDatVe, PhuongThuc, NgayThanhToan, TrangThai) VALUES (?, ?, GETDATE(), N'Chờ xử lý')";
                    try (PreparedStatement psIns = conn.prepareStatement(sqlInsertTT, Statement.RETURN_GENERATED_KEYS)) {
                        psIns.setInt(1, maDatVe);
                        psIns.setString(2, finalMethod);
                        psIns.executeUpdate();
                        try (ResultSet rsK = psIns.getGeneratedKeys()) {
                            if (rsK.next()) maTT = rsK.getInt(1);
                        }
                    }
                }
                if (maTT > 0) {
                    try (PreparedStatement psThu = conn.prepareStatement("EXEC dbo.USP_Ca_ThuHoaDon @MaCa = ?, @MaTK = ?, @MaThanhToan = ?, @MaPhieuCoc = ?")) {
                        psThu.setInt(1, maCaMo);
                        psThu.setInt(2, effectiveMaTK);
                        psThu.setInt(3, maTT);
                        if (maPhieuCoc != null && maPhieuCoc > 0) {
                            psThu.setLong(4, maPhieuCoc);
                        } else {
                            psThu.setNull(4, Types.BIGINT);
                        }
                        psThu.execute();
                    }
                }
            } else {
                String sqlTT = "UPDATE ThanhToan SET TrangThai = N'Thành công', PhuongThuc = ?, NgayThanhToan = GETDATE() WHERE MaDatVe = ?";
                try (PreparedStatement ps = conn.prepareStatement(sqlTT)) {
                    ps.setString(1, finalMethod);
                    ps.setInt(2, maDatVe);
                    int rows = ps.executeUpdate();
                    if (rows == 0) {
                        String sqlInsertTT = "INSERT INTO ThanhToan (MaDatVe, PhuongThuc, NgayThanhToan, TrangThai) VALUES (?, ?, GETDATE(), N'Thành công')";
                        try (PreparedStatement psIns = conn.prepareStatement(sqlInsertTT)) {
                            psIns.setInt(1, maDatVe);
                            psIns.setString(2, finalMethod);
                            psIns.executeUpdate();
                        }
                    }
                }
            }

            // 4. Cộng điểm tích lũy cho khách hàng (nếu có MaKH, chỉ trừ điểm nếu không dùng Voucher)
            try {
                boolean hasMaKM = checkColumnExists(conn, "HoaDon", "MaKM");
                String sqlGetKh = hasMaKM
                        ? "SELECT MaKH, TongTien, TienGiam, MaKM FROM HoaDon WHERE MaDatVe = ?"
                        : "SELECT MaKH, TongTien, TienGiam FROM HoaDon WHERE MaDatVe = ?";
                try (PreparedStatement psGet = conn.prepareStatement(sqlGetKh)) {
                    psGet.setInt(1, maDatVe);
                    try (ResultSet rs = psGet.executeQuery()) {
                        if (rs.next()) {
                            String maKh = rs.getString("MaKH");
                            BigDecimal tongTien = rs.getBigDecimal("TongTien");
                            BigDecimal tienGiam = rs.getBigDecimal("TienGiam");
                            Integer maKm = hasMaKM ? (Integer) rs.getObject("MaKM") : null;
                            if (maKh != null && !maKh.trim().isEmpty()) {
                                int diemCong = (tongTien != null) ? tongTien.intValue() / 10000 : 0;
                                int diemTru = (maKm == null && tienGiam != null) ? tienGiam.intValue() / 1000 : 0;
                                int delta = diemCong - diemTru;
                                String sqlKh = "UPDATE KhachHang SET DiemTichLuy = CASE WHEN DiemTichLuy + ? < 0 THEN 0 ELSE DiemTichLuy + ? END WHERE MaKH = ?";
                                try (PreparedStatement psKh = conn.prepareStatement(sqlKh)) {
                                    psKh.setInt(1, delta);
                                    psKh.setInt(2, delta);
                                    psKh.setString(3, maKh.trim());
                                    psKh.executeUpdate();
                                }
                            }
                        }
                    }
                }
            } catch (Exception ex) {
                System.err.println("Bỏ qua lỗi cộng điểm KH khi thu tiền: " + ex.getMessage());
            }

            conn.commit();
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            LAST_ERROR.set(e.getMessage());
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ignored) {}
            }
            return false;
        } finally {
            if (conn != null) {
                try { conn.setAutoCommit(true); conn.close(); } catch (SQLException ignored) {}
            }
        }
    }

    /**
     * Hủy hóa đơn và nhả ghế lại cho phòng chiếu
     */
    public boolean huyHoaDon(int maDatVe) {
        Connection conn = null;
        try {
            conn = getConnection();
            conn.setAutoCommit(false);

            // Kiểm tra hóa đơn trước khi hủy để hoàn/thu hồi điểm tích lũy nếu đơn đã hoàn tất
            try {
                boolean hasMaKM = checkColumnExists(conn, "HoaDon", "MaKM");
                String sqlCheck = hasMaKM
                        ? "SELECT MaKH, TongTien, TienGiam, TrangThai, MaKM FROM HoaDon WHERE MaDatVe = ?"
                        : "SELECT MaKH, TongTien, TienGiam, TrangThai FROM HoaDon WHERE MaDatVe = ?";
                try (PreparedStatement psCheck = conn.prepareStatement(sqlCheck)) {
                    psCheck.setInt(1, maDatVe);
                    try (ResultSet rs = psCheck.executeQuery()) {
                        if (rs.next()) {
                            String maKh = rs.getString("MaKH");
                            String tt = rs.getString("TrangThai");
                            BigDecimal tongTien = rs.getBigDecimal("TongTien");
                            BigDecimal tienGiam = rs.getBigDecimal("TienGiam");
                            Integer maKm = hasMaKM ? (Integer) rs.getObject("MaKM") : null;
                            if (maKh != null && !maKh.trim().isEmpty() && "Đã hoàn tất".equalsIgnoreCase(tt)) {
                                int diemDaCong = (tongTien != null) ? tongTien.intValue() / 10000 : 0;
                                int diemDaTru = (maKm == null && tienGiam != null) ? tienGiam.intValue() / 1000 : 0;
                                // Hoàn lại điểm đã tiêu và thu hồi điểm đã cộng
                                int deltaHoan = diemDaTru - diemDaCong;
                                if (deltaHoan != 0) {
                                    String sqlKh = "UPDATE KhachHang SET DiemTichLuy = CASE WHEN DiemTichLuy + ? < 0 THEN 0 ELSE DiemTichLuy + ? END WHERE MaKH = ?";
                                    try (PreparedStatement psKh = conn.prepareStatement(sqlKh)) {
                                        psKh.setInt(1, deltaHoan);
                                        psKh.setInt(2, deltaHoan);
                                        psKh.setString(3, maKh.trim());
                                        psKh.executeUpdate();
                                    }
                                }
                            }
                        }
                    }
                }
            } catch (Exception ex) {
                System.err.println("Bỏ qua lỗi hoàn điểm khi hủy hóa đơn: " + ex.getMessage());
            }

            // Hoàn trả số lượng tồn kho Combo / Sản phẩm nếu hóa đơn chưa bị hủy trước đó
            try {
                String sqlStatus = "SELECT TrangThai FROM HoaDon WHERE MaDatVe = ?";
                String curStatus = null;
                try (PreparedStatement psSt = conn.prepareStatement(sqlStatus)) {
                    psSt.setInt(1, maDatVe);
                    try (ResultSet rsSt = psSt.executeQuery()) {
                        if (rsSt.next()) curStatus = rsSt.getString("TrangThai");
                    }
                }
                if (curStatus != null && !"Đã hủy".equalsIgnoreCase(curStatus.trim())) {
                    boolean hasMaSPCol = checkColumnExists(conn, "ChiTietHoaDon", "MaSP");
                    String sqlCt = hasMaSPCol
                            ? "SELECT MaSP, MaCombo, SoLuong FROM ChiTietHoaDon WHERE MaDatVe = ?"
                            : "SELECT NULL AS MaSP, MaCombo, SoLuong FROM ChiTietHoaDon WHERE MaDatVe = ?";
                    String sqlRestoreCombo = "UPDATE Combo SET SoLuongTon = SoLuongTon + ? WHERE MaCombo = ?";
                    String sqlRestoreSP = "UPDATE SanPham SET SoLuongTon = SoLuongTon + ? WHERE MaSP = ?";
                    try (PreparedStatement psCt = conn.prepareStatement(sqlCt);
                         PreparedStatement psResCombo = conn.prepareStatement(sqlRestoreCombo);
                         PreparedStatement psResSP = conn.prepareStatement(sqlRestoreSP)) {
                        psCt.setInt(1, maDatVe);
                        try (ResultSet rsCt = psCt.executeQuery()) {
                            while (rsCt.next()) {
                                Integer mSp = (Integer) rsCt.getObject("MaSP");
                                Integer mCb = (Integer) rsCt.getObject("MaCombo");
                                int sl = rsCt.getInt("SoLuong");
                                if (sl <= 0) continue;
                                if (mSp != null && mSp > 0) {
                                    psResSP.setInt(1, sl);
                                    psResSP.setInt(2, mSp);
                                    psResSP.executeUpdate();
                                } else if (mCb != null && mCb > 0) {
                                    psResCombo.setInt(1, sl);
                                    psResCombo.setInt(2, mCb);
                                    psResCombo.executeUpdate();
                                }
                            }
                        }
                    }
                }
            } catch (Exception ex) {
                System.err.println("Bỏ qua lỗi hoàn tồn kho khi hủy hóa đơn: " + ex.getMessage());
            }

            String sqlHd = "UPDATE HoaDon SET TrangThai = N'Đã hủy' WHERE MaDatVe = ?";
            try (PreparedStatement ps = conn.prepareStatement(sqlHd)) {
                ps.setInt(1, maDatVe);
                ps.executeUpdate();
            }

            String sqlVe = "UPDATE Ve SET TrangThai = N'Đã hủy' WHERE MaDatVe = ?";
            try (PreparedStatement ps = conn.prepareStatement(sqlVe)) {
                ps.setInt(1, maDatVe);
                ps.executeUpdate();
            }

            String sqlTT = "UPDATE ThanhToan SET TrangThai = N'Đã hủy' WHERE MaDatVe = ?";
            try (PreparedStatement ps = conn.prepareStatement(sqlTT)) {
                ps.setInt(1, maDatVe);
                ps.executeUpdate();
            }

            conn.commit();
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            LAST_ERROR.set(e.getMessage());
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ignored) {}
            }
            return false;
        } finally {
            if (conn != null) {
                try { conn.setAutoCommit(true); conn.close(); } catch (SQLException ignored) {}
            }
        }
    }

    /**
     * Lấy thông tin hóa đơn và danh sách suất chiếu thay thế cùng phim (Phương án B: Đổi suất / Bảo lưu vé)
     */
    public Map<String, Object> getExchangeInfo(int maDatVe) {
        Map<String, Object> res = new HashMap<>();
        List<Map<String, Object>> showtimes = new ArrayList<>();
        int ticketCount = 0;
        int checkedInCount = 0;
        int currentMaSuat = 0;
        int maPhim = 0;
        String tenPhim = "";
        String currentDinhDang = "";
        String trangThaiSuat = "";
        LocalDate oldNgayChieu = null;
        java.time.LocalTime oldGioBatDau = null;
        String blockedReason = null;
        List<Map<String, Object>> oldSeats = new ArrayList<>();

        try (Connection conn = getConnection()) {
            String sqlInfo = "SELECT v.MaVe, v.MaSuat, v.TrangThai AS TTVe, g.HangGhe, g.SoGhe, g.MaLoaiGhe, lg.TenLoaiGhe, " +
                    "sc.MaPhim, sc.DinhDang, sc.NgayChieu, sc.GioBatDau, sc.TrangThai AS TTSuat, p.TenPhim " +
                    "FROM Ve v " +
                    "JOIN Ghe g ON v.MaGhe = g.MaGhe " +
                    "LEFT JOIN LoaiGhe lg ON g.MaLoaiGhe = lg.MaLoaiGhe " +
                    "JOIN SuatChieu sc ON v.MaSuat = sc.MaSuat " +
                    "JOIN Phim p ON sc.MaPhim = p.MaPhim " +
                    "WHERE v.MaDatVe = ? AND (v.TrangThai IS NULL OR v.TrangThai <> N'Đã hủy') " +
                    "ORDER BY v.MaVe ASC";
            try (PreparedStatement ps = conn.prepareStatement(sqlInfo)) {
                ps.setInt(1, maDatVe);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        ticketCount++;
                        if (currentMaSuat == 0) {
                            currentMaSuat = rs.getInt("MaSuat");
                            maPhim = rs.getInt("MaPhim");
                            tenPhim = rs.getString("TenPhim");
                            currentDinhDang = rs.getString("DinhDang");
                            trangThaiSuat = rs.getString("TTSuat");
                            java.sql.Date d = rs.getDate("NgayChieu");
                            if (d != null) oldNgayChieu = d.toLocalDate();
                            Time t = rs.getTime("GioBatDau");
                            if (t != null) oldGioBatDau = t.toLocalTime();
                        }
                        if ("Đã check-in".equalsIgnoreCase(rs.getString("TTVe"))) {
                            checkedInCount++;
                        }
                        Map<String, Object> os = new HashMap<>();
                        os.put("tenGhe", rs.getString("HangGhe") + rs.getInt("SoGhe"));
                        os.put("maLoaiGhe", rs.getInt("MaLoaiGhe"));
                        os.put("tenLoaiGhe", rs.getString("TenLoaiGhe") != null ? rs.getString("TenLoaiGhe") : "Ghế thường");
                        oldSeats.add(os);
                    }
                }
            }

            if (ticketCount <= 0) {
                blockedReason = "Hóa đơn này không có vé hợp lệ để đổi suất!";
            } else if (checkedInCount > 0) {
                blockedReason = "Hóa đơn đã có vé Check-in vào rạp, không thể đổi suất chiếu!";
            } else if (!"Đã hủy".equalsIgnoreCase(trangThaiSuat) && oldNgayChieu != null && oldGioBatDau != null) {
                LocalDate today = LocalDate.now();
                java.time.LocalTime now = java.time.LocalTime.now();
                if (oldNgayChieu.isBefore(today) || (oldNgayChieu.isEqual(today) && !oldGioBatDau.isAfter(now))) {
                    blockedReason = "Suất chiếu cũ đã bắt đầu hoặc đã chiếu xong, không thể đổi suất!";
                }
            }

            if (blockedReason == null && maPhim > 0 && ticketCount > 0) {
                String sqlSuat = "SELECT sc.MaSuat, sc.NgayChieu, sc.GioBatDau, pc.TenPhong, sc.DinhDang " +
                        "FROM SuatChieu sc JOIN PhongChieu pc ON sc.MaPhong = pc.MaPhong " +
                        "WHERE sc.MaPhim = ? AND sc.MaSuat <> ? AND sc.DinhDang = ? " +
                        "AND (sc.TrangThai IS NULL OR sc.TrangThai NOT IN (N'Đã hủy', N'Đã đóng bán', N'Đã chiếu')) " +
                        "AND (sc.NgayChieu > CAST(GETDATE() AS DATE) OR (sc.NgayChieu = CAST(GETDATE() AS DATE) AND sc.GioBatDau > CAST(GETDATE() AS TIME))) " +
                        "ORDER BY sc.NgayChieu ASC, sc.GioBatDau ASC";
                try (PreparedStatement ps = conn.prepareStatement(sqlSuat)) {
                    ps.setInt(1, maPhim);
                    ps.setInt(2, currentMaSuat);
                    ps.setString(3, currentDinhDang != null ? currentDinhDang : "2D");
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            Map<String, Object> item = new HashMap<>();
                            item.put("maSuat", rs.getInt("MaSuat"));
                            item.put("ngayChieu", rs.getDate("NgayChieu").toString());
                            Time t = rs.getTime("GioBatDau");
                            item.put("gioBatDau", t != null ? t.toString().substring(0, 5) : "");
                            item.put("tenPhong", rs.getString("TenPhong"));
                            item.put("dinhDang", rs.getString("DinhDang"));
                            showtimes.add(item);
                        }
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        res.put("ticketCount", ticketCount);
        res.put("currentMaSuat", currentMaSuat);
        res.put("tenPhim", tenPhim);
        res.put("dinhDang", currentDinhDang);
        res.put("blockedReason", blockedReason);
        res.put("oldSeats", oldSeats);
        res.put("showtimes", showtimes);
        return res;
    }

    /**
     * Lấy danh sách ghế còn trống của một suất chiếu để đổi vé
     */
    public List<Map<String, Object>> getFreeSeatsForShowtime(int maSuat) {
        List<Map<String, Object>> seats = new ArrayList<>();
        String sql = "SELECT g.MaGhe, g.HangGhe, g.SoGhe, g.MaLoaiGhe, lg.TenLoaiGhe " +
                "FROM Ghe g " +
                "JOIN SuatChieu sc ON g.MaPhong = sc.MaPhong " +
                "LEFT JOIN LoaiGhe lg ON g.MaLoaiGhe = lg.MaLoaiGhe " +
                "WHERE sc.MaSuat = ? AND (g.TrangThai IS NULL OR g.TrangThai = N'Hoạt động') " +
                "AND g.MaGhe NOT IN (SELECT v.MaGhe FROM Ve v WHERE v.MaSuat = ? AND (v.TrangThai IS NULL OR v.TrangThai <> N'Đã hủy')) " +
                "ORDER BY g.HangGhe ASC, g.SoGhe ASC";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maSuat);
            ps.setInt(2, maSuat);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> s = new HashMap<>();
                    s.put("maGhe", rs.getInt("MaGhe"));
                    s.put("tenGhe", rs.getString("HangGhe") + rs.getInt("SoGhe"));
                    s.put("maLoaiGhe", rs.getInt("MaLoaiGhe"));
                    s.put("loaiGhe", rs.getString("TenLoaiGhe") != null ? rs.getString("TenLoaiGhe") : "Ghế thường");
                    seats.add(s);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return seats;
    }

    /**
     * Thực hiện đổi suất chiếu & ghế mới cho toàn bộ vé của hóa đơn (giữ nguyên tiền & điểm tích lũy, bắt buộc ngang hạng ghế & định dạng)
     */
    public boolean doiSuatChieu(int maDatVe, int newMaSuat, List<Integer> newSeatIds) {
        if (newSeatIds == null || newSeatIds.isEmpty()) return false;
        Connection conn = null;
        try {
            conn = getConnection();
            conn.setAutoCommit(false);

            List<Integer> veIds = new ArrayList<>();
            List<Integer> oldSeatTypes = new ArrayList<>();
            int oldMaPhim = 0;
            String oldDinhDang = "";
            String oldTrangThaiSuat = "";
            LocalDate oldNgay = null;
            java.time.LocalTime oldGio = null;

            String sqlVe = "SELECT v.MaVe, v.TrangThai AS TTVe, g.MaLoaiGhe, sc.MaPhim, sc.DinhDang, sc.TrangThai AS TTSuat, sc.NgayChieu, sc.GioBatDau " +
                    "FROM Ve v " +
                    "JOIN Ghe g ON v.MaGhe = g.MaGhe " +
                    "JOIN SuatChieu sc ON v.MaSuat = sc.MaSuat " +
                    "WHERE v.MaDatVe = ? AND (v.TrangThai IS NULL OR v.TrangThai <> N'Đã hủy') ORDER BY v.MaVe ASC";
            try (PreparedStatement ps = conn.prepareStatement(sqlVe)) {
                ps.setInt(1, maDatVe);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        if ("Đã check-in".equalsIgnoreCase(rs.getString("TTVe"))) {
                            conn.rollback();
                            return false;
                        }
                        if (oldMaPhim == 0) {
                            oldMaPhim = rs.getInt("MaPhim");
                            oldDinhDang = rs.getString("DinhDang");
                            oldTrangThaiSuat = rs.getString("TTSuat");
                            java.sql.Date d = rs.getDate("NgayChieu");
                            if (d != null) oldNgay = d.toLocalDate();
                            Time t = rs.getTime("GioBatDau");
                            if (t != null) oldGio = t.toLocalTime();
                        }
                        veIds.add(rs.getInt("MaVe"));
                        oldSeatTypes.add(rs.getInt("MaLoaiGhe"));
                    }
                }
            }

            if (veIds.isEmpty() || veIds.size() != newSeatIds.size()) {
                conn.rollback();
                return false;
            }

            // Chặn đổi nếu suất cũ đã quá giờ (trừ khi suất cũ bị rạp hủy)
            if (!"Đã hủy".equalsIgnoreCase(oldTrangThaiSuat) && oldNgay != null && oldGio != null) {
                LocalDate today = LocalDate.now();
                java.time.LocalTime now = java.time.LocalTime.now();
                if (oldNgay.isBefore(today) || (oldNgay.isEqual(today) && !oldGio.isAfter(now))) {
                    conn.rollback();
                    return false;
                }
            }

            // Kiểm tra suất chiếu mới: cùng phim, cùng định dạng, còn mở bán & chưa tới giờ chiếu
            String sqlNewSuat = "SELECT MaPhim, DinhDang, TrangThai, NgayChieu, GioBatDau FROM SuatChieu WHERE MaSuat = ?";
            try (PreparedStatement psNs = conn.prepareStatement(sqlNewSuat)) {
                psNs.setInt(1, newMaSuat);
                try (ResultSet rs = psNs.executeQuery()) {
                    if (!rs.next()) {
                        conn.rollback();
                        return false;
                    }
                    int newMaPhim = rs.getInt("MaPhim");
                    String newDinhDang = rs.getString("DinhDang");
                    String newTT = rs.getString("TrangThai");
                    java.sql.Date nd = rs.getDate("NgayChieu");
                    Time nt = rs.getTime("GioBatDau");
                    if (newMaPhim != oldMaPhim
                            || (oldDinhDang != null && !oldDinhDang.equalsIgnoreCase(newDinhDang))
                            || "Đã hủy".equalsIgnoreCase(newTT) || "Đã đóng bán".equalsIgnoreCase(newTT) || "Đã chiếu".equalsIgnoreCase(newTT)) {
                        conn.rollback();
                        return false;
                    }
                    if (nd != null && nt != null) {
                        LocalDate today = LocalDate.now();
                        java.time.LocalTime now = java.time.LocalTime.now();
                        if (nd.toLocalDate().isBefore(today) || (nd.toLocalDate().isEqual(today) && !nt.toLocalTime().isAfter(now))) {
                            conn.rollback();
                            return false;
                        }
                    }
                }
            }

            // Lấy loại ghế của từng ghế mới và ghép đúng 1-1 theo MaLoaiGhe (ngang hạng ghế)
            List<Integer> newSeatTypes = new ArrayList<>();
            String sqlSeatType = "SELECT g.MaLoaiGhe FROM Ghe g JOIN SuatChieu sc ON g.MaPhong = sc.MaPhong WHERE g.MaGhe = ? AND sc.MaSuat = ? AND (g.TrangThai IS NULL OR g.TrangThai = N'Hoạt động')";
            for (Integer seatId : newSeatIds) {
                try (PreparedStatement psSt = conn.prepareStatement(sqlSeatType)) {
                    psSt.setInt(1, seatId);
                    psSt.setInt(2, newMaSuat);
                    try (ResultSet rs = psSt.executeQuery()) {
                        if (!rs.next()) {
                            conn.rollback();
                            return false;
                        }
                        newSeatTypes.add(rs.getInt("MaLoaiGhe"));
                    }
                }
            }

            List<Integer> matchedSeatIds = new ArrayList<>();
            List<Integer> remainingSeatIds = new ArrayList<>(newSeatIds);
            List<Integer> remainingSeatTypes = new ArrayList<>(newSeatTypes);
            for (Integer reqType : oldSeatTypes) {
                int matchIdx = remainingSeatTypes.indexOf(reqType);
                if (matchIdx < 0) {
                    conn.rollback();
                    return false;
                }
                matchedSeatIds.add(remainingSeatIds.remove(matchIdx));
                remainingSeatTypes.remove(matchIdx);
            }

            String sqlCheckSeat = "SELECT COUNT(*) FROM Ve WHERE MaSuat = ? AND MaGhe = ? AND (TrangThai IS NULL OR TrangThai <> N'Đã hủy')";
            String sqlUpdateVe = "UPDATE Ve SET MaSuat = ?, MaGhe = ?, MaQR = ?, TrangThai = N'Đã bán' WHERE MaVe = ?";
            for (int i = 0; i < veIds.size(); i++) {
                int seatId = matchedSeatIds.get(i);
                int veId = veIds.get(i);

                try (PreparedStatement psChk = conn.prepareStatement(sqlCheckSeat)) {
                    psChk.setInt(1, newMaSuat);
                    psChk.setInt(2, seatId);
                    try (ResultSet rs = psChk.executeQuery()) {
                        if (rs.next() && rs.getInt(1) > 0) {
                            conn.rollback();
                            return false;
                        }
                    }
                }

                String newQr = "CINEMAX-HD" + maDatVe + "-S" + newMaSuat + "-G" + seatId + "-" +
                        UUID.randomUUID().toString().substring(0, 6).toUpperCase();
                try (PreparedStatement psUp = conn.prepareStatement(sqlUpdateVe)) {
                    psUp.setInt(1, newMaSuat);
                    psUp.setInt(2, seatId);
                    psUp.setString(3, newQr);
                    psUp.setInt(4, veId);
                    psUp.executeUpdate();
                }
            }

            conn.commit();
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            LAST_ERROR.set(e.getMessage());
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ignored) {}
            }
            return false;
        } finally {
            if (conn != null) {
                try { conn.setAutoCommit(true); conn.close(); } catch (SQLException ignored) {}
            }
        }
    }

    /**
     * Soát vé (Check-in) theo mã QR hoặc mã vé (mặc định không cưỡng chế)
     */
    public Map<String, Object> kiemTraVaCheckInVe(String code) {
        return kiemTraVaCheckInVe(code, false);
    }

    /**
     * Soát vé (Check-in) thông minh:
     * - Kiểm tra mã QR / Barcode / Mã Vé / Mã Hóa Đơn
     * - Kiểm tra trạng thái thanh toán và hủy vé
     * - Kiểm tra chống gian lận (vé đã check-in trước đó)
     * - Kiểm tra thời gian suất chiếu (ngày chiếu, khung giờ mở cửa trước 45 phút)
     * - Hỗ trợ đặc cách cho vào (forceCheckIn = true)
     */
    public Map<String, Object> kiemTraVaCheckInVe(String code, boolean forceCheckIn) {
        Map<String, Object> result = new HashMap<>();
        if (code == null || code.trim().isEmpty()) {
            result.put("success", false);
            result.put("statusCode", "INVALID_INPUT");
            result.put("message", "Vui lòng nhập hoặc quét mã vé / mã hóa đơn / SĐT khách hàng!");
            return result;
        }

        String cleanCode = code.trim();
        String codeWithoutHash = cleanCode.startsWith("#") ? cleanCode.substring(1).trim() : cleanCode;
        String upperNoHash = codeWithoutHash.toUpperCase();
        boolean isPhone = cleanCode.matches("^0[0-9]{8,10}$");
        boolean isTicketIdCode = upperNoHash.matches("^(VE)?[0-9]+$");
        boolean isPureOrderCode = upperNoHash.matches("^(CINEMAX-)?HD[0-9]+$");
        boolean isOrderCode = isPureOrderCode || isPhone;
        String numberOnly = codeWithoutHash.replaceAll("[^0-9]", "");

        String whereClause;
        if (isPhone) {
            whereClause = "(kh.SDT = ? AND v.TrangThai <> N'Đã hủy' AND hd.TrangThai <> N'Đã hủy') ";
        } else if (isPureOrderCode && !numberOnly.isEmpty()) {
            whereClause = "(v.MaDatVe = ? AND (v.TrangThai IS NULL OR v.TrangThai <> N'Đã hủy')) ";
        } else if (isTicketIdCode && !numberOnly.isEmpty()) {
            whereClause = "(v.MaVe = ?) ";
        } else {
            whereClause = "(v.MaQR = ? OR CAST(v.MaVe AS VARCHAR) = ?) ";
        }

        String sql = "SELECT v.MaVe, v.MaDatVe, v.MaSuat, v.MaGhe, v.GiaVe, v.MaQR, v.TrangThai AS TrangThaiVe, " +
                "g.HangGhe, g.SoGhe, " +
                "p.TenPhim, pc.TenPhong, sc.NgayChieu, sc.GioBatDau, sc.GioKetThuc, sc.TrangThai AS TrangThaiSuat, sc.LyDoHuy, " +
                "hd.TrangThai AS TrangThaiHD, hd.TongTien, kh.HoTen AS TenKH, kh.SDT AS SdtKH " +
                "FROM Ve v " +
                "LEFT JOIN Ghe g ON v.MaGhe = g.MaGhe " +
                "LEFT JOIN SuatChieu sc ON v.MaSuat = sc.MaSuat " +
                "LEFT JOIN Phim p ON sc.MaPhim = p.MaPhim " +
                "LEFT JOIN PhongChieu pc ON sc.MaPhong = pc.MaPhong " +
                "LEFT JOIN HoaDon hd ON v.MaDatVe = hd.MaDatVe " +
                "LEFT JOIN KhachHang kh ON hd.MaKH = kh.MaKH " +
                "WHERE " + whereClause +
                "ORDER BY CASE WHEN sc.NgayChieu = CAST(GETDATE() AS DATE) THEN 0 ELSE 1 END, " +
                "CASE WHEN v.TrangThai = N'Đã bán' THEN 0 WHEN v.TrangThai = N'Chờ thanh toán' THEN 1 WHEN v.TrangThai = N'Đã check-in' THEN 2 ELSE 3 END, " +
                "v.MaDatVe DESC, v.MaVe ASC";

        try (Connection conn = getConnection()) {
            Ve ve = null;
            String trangThaiVe = "";
            String trangThaiHD = "";
            String trangThaiSuat = "";
            String lyDoHuySuat = "";
            String tenKhach = "";
            String sdtKhach = "";
            java.sql.Date sqlNgayChieu = null;
            Time sqlGioBatDau = null;
            Time sqlGioKetThuc = null;

            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                int col = 1;
                if (isPhone) {
                    ps.setString(col++, cleanCode);
                } else if ((isPureOrderCode || isTicketIdCode) && !numberOnly.isEmpty()) {
                    long numLong = Long.parseLong(numberOnly);
                    int numVal = numLong > Integer.MAX_VALUE ? -1 : (int) numLong;
                    ps.setInt(col++, numVal);
                } else {
                    ps.setString(col++, cleanCode);
                    ps.setString(col++, codeWithoutHash);
                }

                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        ve = new Ve();
                        ve.setMaVe(rs.getInt("MaVe"));
                        ve.setMaDatVe(rs.getInt("MaDatVe"));
                        ve.setMaSuat(rs.getInt("MaSuat"));
                        ve.setMaGhe(rs.getInt("MaGhe"));
                        ve.setGiaVe(rs.getBigDecimal("GiaVe"));
                        ve.setMaQR(rs.getString("MaQR"));

                        trangThaiVe = rs.getString("TrangThaiVe");
                        ve.setTrangThai(trangThaiVe);

                        trangThaiHD = rs.getString("TrangThaiHD");
                        trangThaiSuat = rs.getString("TrangThaiSuat");
                        lyDoHuySuat = rs.getString("LyDoHuy");
                        tenKhach = rs.getString("TenKH");
                        sdtKhach = rs.getString("SdtKH");

                        String hang = rs.getString("HangGhe");
                        int so = rs.getInt("SoGhe");
                        ve.setTenGhe((hang != null ? hang : "") + (so > 0 ? so : ""));
                        ve.setTenPhim(rs.getString("TenPhim"));
                        ve.setTenPhong(rs.getString("TenPhong"));

                        sqlNgayChieu = rs.getDate("NgayChieu");
                        if (sqlNgayChieu != null) ve.setNgayChieu(sqlNgayChieu.toString());

                        sqlGioBatDau = rs.getTime("GioBatDau");
                        if (sqlGioBatDau != null) ve.setGioChieu(sqlGioBatDau.toString().substring(0, 5));

                        sqlGioKetThuc = rs.getTime("GioKetThuc");
                    }
                }
            }

            if (ve == null) {
                result.put("success", false);
                result.put("statusCode", "NOT_FOUND");
                result.put("message", "Không tìm thấy thông tin vé phù hợp với [" + cleanCode + "]!");
                return result;
            }

            result.put("ve", ve);
            result.put("tenKhachHang", tenKhach != null ? tenKhach : "Khách vãng lai");
            result.put("sdtKhachHang", sdtKhach != null ? sdtKhach : "");

            // Lấy toàn bộ danh sách vé thuộc hóa đơn này (nếu có nhiều vé)
            List<Ve> orderTickets = new ArrayList<>();
            String sqlOrder = "SELECT v.MaVe, v.MaDatVe, v.MaSuat, v.MaGhe, v.GiaVe, v.MaQR, v.TrangThai, " +
                    "g.HangGhe, g.SoGhe, p.TenPhim, pc.TenPhong, sc.NgayChieu, sc.GioBatDau " +
                    "FROM Ve v LEFT JOIN Ghe g ON v.MaGhe = g.MaGhe " +
                    "LEFT JOIN SuatChieu sc ON v.MaSuat = sc.MaSuat " +
                    "LEFT JOIN Phim p ON sc.MaPhim = p.MaPhim " +
                    "LEFT JOIN PhongChieu pc ON sc.MaPhong = pc.MaPhong " +
                    "WHERE v.MaDatVe = ? AND (v.TrangThai IS NULL OR v.TrangThai <> N'Đã hủy') ORDER BY v.MaVe ASC";
            try (PreparedStatement psOrd = conn.prepareStatement(sqlOrder)) {
                psOrd.setInt(1, ve.getMaDatVe());
                try (ResultSet rs = psOrd.executeQuery()) {
                    while (rs.next()) {
                        Ve ov = new Ve();
                        ov.setMaVe(rs.getInt("MaVe"));
                        ov.setMaDatVe(rs.getInt("MaDatVe"));
                        ov.setMaSuat(rs.getInt("MaSuat"));
                        ov.setMaGhe(rs.getInt("MaGhe"));
                        ov.setGiaVe(rs.getBigDecimal("GiaVe"));
                        ov.setMaQR(rs.getString("MaQR"));
                        ov.setTrangThai(rs.getString("TrangThai"));
                        String hang = rs.getString("HangGhe");
                        int so = rs.getInt("SoGhe");
                        ov.setTenGhe((hang != null ? hang : "") + (so > 0 ? so : ""));
                        ov.setTenPhim(rs.getString("TenPhim"));
                        ov.setTenPhong(rs.getString("TenPhong"));
                        java.sql.Date d = rs.getDate("NgayChieu");
                        if (d != null) ov.setNgayChieu(d.toString());
                        Time t = rs.getTime("GioBatDau");
                        if (t != null) ov.setGioChieu(t.toString().substring(0, 5));
                        orderTickets.add(ov);
                    }
                }
            }
            result.put("orderTickets", orderTickets);

            int tongVeDon = orderTickets.size();
            int daCheckInDon = 0;
            for (Ve ov : orderTickets) {
                if ("Đã check-in".equalsIgnoreCase(ov.getTrangThai())) {
                    daCheckInDon++;
                }
            }
            result.put("tongVeDon", tongVeDon);
            result.put("daCheckInDon", daCheckInDon);

            // Lấy tóm tắt Combo / Bắp nước đi kèm hóa đơn (nếu có)
            StringBuilder comboSb = new StringBuilder();
            try {
                boolean hasMaSPCol = checkColumnExists(conn, "ChiTietHoaDon", "MaSP");
                String sqlCb = hasMaSPCol
                        ? "SELECT ct.SoLuong, COALESCE(cb.TenCombo, sp.TenSP, N'F&B') AS TenMon " +
                          "FROM ChiTietHoaDon ct LEFT JOIN Combo cb ON ct.MaCombo = cb.MaCombo " +
                          "LEFT JOIN SanPham sp ON ct.MaSP = sp.MaSP WHERE ct.MaDatVe = ?"
                        : "SELECT ct.SoLuong, cb.TenCombo AS TenMon " +
                          "FROM ChiTietHoaDon ct LEFT JOIN Combo cb ON ct.MaCombo = cb.MaCombo WHERE ct.MaDatVe = ?";
                try (PreparedStatement psCb = conn.prepareStatement(sqlCb)) {
                    psCb.setInt(1, ve.getMaDatVe());
                    try (ResultSet rsCb = psCb.executeQuery()) {
                        while (rsCb.next()) {
                            int sl = rsCb.getInt("SoLuong");
                            String tenMon = rsCb.getString("TenMon");
                            if (sl > 0 && tenMon != null) {
                                if (comboSb.length() > 0) comboSb.append(", ");
                                comboSb.append(sl).append("x ").append(tenMon);
                            }
                        }
                    }
                }
            } catch (Exception ignored) {}
            result.put("comboSummary", comboSb.toString());

            // 0. Kiểm tra nếu Suất chiếu đã bị HỦY / Tạm ngừng đột xuất
            if ("Đã hủy".equalsIgnoreCase(trangThaiSuat)) {
                result.put("success", false);
                result.put("statusCode", "SHOWTIME_CANCELLED");
                String lyDo = (lyDoHuySuat != null && !lyDoHuySuat.trim().isEmpty()) ? " (Lý do: " + lyDoHuySuat + ")" : "";
                result.put("message", "Suất chiếu của vé này đã bị HỦY" + lyDo + "! Vui lòng hướng dẫn khách ra quầy để hoàn tiền hoặc đổi suất.");
                return result;
            }

            // 1. Kiểm tra nếu vé hoặc đơn đặt vé đã bị hủy
            if ("Đã hủy".equalsIgnoreCase(trangThaiVe) || "Đã hủy".equalsIgnoreCase(trangThaiHD)) {
                result.put("success", false);
                result.put("statusCode", "CANCELLED");
                result.put("message", "Vé này hoặc đơn đặt vé đã bị HỦY! Không được phép vào phòng chiếu.");
                return result;
            }

            // 2. Kiểm tra nếu đơn chưa thanh toán
            if ("Chờ thanh toán".equalsIgnoreCase(trangThaiHD) || "Chờ thanh toán".equalsIgnoreCase(trangThaiVe)) {
                result.put("success", false);
                result.put("statusCode", "NOT_PAID");
                result.put("message", "Đơn vé đang ở trạng thái 'Chờ thanh toán'! Khách cần thanh toán trước khi vào rạp.");
                return result;
            }

            // 2.5 Mã Hóa Đơn (#HD...) hoặc SĐT chỉ dùng để tra cứu danh sách vé, KHÔNG dùng để check-in hàng loạt bằng checkbox
            if (isOrderCode) {
                result.put("success", false);
                result.put("statusCode", "INVOICE_ONLY");
                result.put("message", "Mã #HD" + ve.getMaDatVe() + " là Mã Hóa Đơn gồm " + orderTickets.size()
                        + " vé (chỉ dùng để tra cứu). Vui lòng quét mã vạch riêng trên từng vé (#VE...) để check-in từng khách!");
                return result;
            }

            // 3. Kiểm tra chống gian lận: Vé đã CHECK-IN trước đó
            if ("Đã check-in".equalsIgnoreCase(trangThaiVe)) {
                result.put("success", false);
                result.put("statusCode", "ALREADY_CHECKED_IN");
                result.put("message", "CẢNH BÁO: Vé #VE" + ve.getMaVe() + " (Ghế " + ve.getTenGhe() + ") ĐÃ ĐƯỢC CHECK-IN trước đó rồi!");
                return result;
            }

            // 4. Kiểm tra Thời gian Suất chiếu thông minh (CẤM đặc cách khi sai ngày, quá sớm hoặc phim đã kết thúc!)
            if (!forceCheckIn && sqlNgayChieu != null) {
                LocalDate today = LocalDate.now();
                LocalDate showDate = sqlNgayChieu.toLocalDate();

                if (!today.equals(showDate)) {
                    result.put("success", false);
                    result.put("statusCode", "WRONG_DATE");
                    result.put("canForce", false);
                    result.put("message", "Vé này chiếu ngày " + showDate + " (Hôm nay là " + today + "). Sai ngày chiếu, không thể vào phòng!");
                    return result;
                }

                if (sqlGioBatDau != null) {
                    java.time.LocalTime nowTime = java.time.LocalTime.now();
                    java.time.LocalTime showTime = sqlGioBatDau.toLocalTime();

                    long minutesDiff = java.time.Duration.between(nowTime, showTime).toMinutes();

                    // Nếu đến quá sớm (trước giờ chiếu trên 30 phút) -> CẤM ĐẶC CÁCH (tránh vào nhầm phòng đang chiếu phim khác!)
                    if (minutesDiff > 30) {
                        result.put("success", false);
                        result.put("statusCode", "TOO_EARLY");
                        result.put("canForce", false);
                        result.put("message", "Chưa đến giờ mở cửa! Suất chiếu lúc " + ve.getGioChieu() + " (còn " + minutesDiff + " phút nữa). Phòng hiện có thể đang chiếu suất khác — chỉ mở cửa soát vé trước 30 phút.");
                        return result;
                    }

                    // Kiểm tra phim đã kết thúc chưa (nếu có GioKetThuc)
                    if (sqlGioKetThuc != null) {
                        java.time.LocalTime endTime = sqlGioKetThuc.toLocalTime();
                        boolean quaGioKetThuc = !endTime.isBefore(showTime)
                                ? !nowTime.isBefore(endTime)
                                : (nowTime.isBefore(showTime) && !nowTime.isBefore(endTime));
                        if (quaGioKetThuc) {
                            result.put("success", false);
                            result.put("statusCode", "ENDED");
                            result.put("canForce", false);
                            result.put("message", "Suất chiếu lúc " + ve.getGioChieu() + " đã chiếu kết thúc! Vé đã hết hiệu lực, không thể duyệt đặc cách.");
                            return result;
                        }
                    }

                    // Nếu đến muộn > 15 phút (hết phần trailer đầu giờ) nhưng phim VẪN ĐANG CHIẾU -> cần Quản lý duyệt đặc cách
                    if (minutesDiff < -15) {
                        result.put("success", false);
                        result.put("statusCode", "EXPIRED");
                        result.put("canForce", true);
                        result.put("message", "Suất chiếu đã bắt đầu được " + Math.abs(minutesDiff) + " phút (quá giới hạn vào trễ 15 phút đầu giờ, phim vẫn đang chiếu). Cần Quản lý xác nhận duyệt đặc cách để khách vào phòng.");
                        return result;
                    }
                }
            }

            // 5. Hợp lệ (1 vé) -> Cập nhật trạng thái vé thành "Đã check-in"
            String sqlUpdate = "UPDATE Ve SET TrangThai = N'Đã check-in' WHERE MaVe = ?";
            try (PreparedStatement psUp = conn.prepareStatement(sqlUpdate)) {
                psUp.setInt(1, ve.getMaVe());
                psUp.executeUpdate();
            }

            ve.setTrangThai("Đã check-in");
            for (Ve ov : orderTickets) {
                if (ov.getMaVe() != null && ov.getMaVe().equals(ve.getMaVe())) {
                    ov.setTrangThai("Đã check-in");
                    break;
                }
            }
            int updatedCheckedIn = 0;
            for (Ve ov : orderTickets) {
                if ("Đã check-in".equalsIgnoreCase(ov.getTrangThai())) {
                    updatedCheckedIn++;
                }
            }
            result.put("daCheckInDon", updatedCheckedIn);
            result.put("success", true);
            result.put("statusCode", "SUCCESS");
            result.put("message", "Check-in vé #VE" + ve.getMaVe() + " (Ghế " + ve.getTenGhe() + ") thành công! Mời quý khách vào phòng chiếu " + (ve.getTenPhong() != null ? ve.getTenPhong() : "") + ".");
            return result;

        } catch (Exception e) {
            e.printStackTrace();
            result.put("success", false);
            result.put("statusCode", "ERROR");
            result.put("message", "Lỗi hệ thống khi soát vé: " + e.getMessage());
            return result;
        }
    }

    /**
     * Check-in hàng loạt các vé đã tích chọn trong 1 hóa đơn
     */
    public Map<String, Object> xacNhanCheckInDanhSachVe(List<Integer> maVeIds, boolean forceCheckIn) {
        Map<String, Object> result = new HashMap<>();
        if (maVeIds == null || maVeIds.isEmpty()) {
            result.put("success", false);
            result.put("statusCode", "INVALID_INPUT");
            result.put("message", "Vui lòng tích chọn ít nhất 1 ghế để check-in!");
            return result;
        }
        List<Ve> checkedTickets = new ArrayList<>();
        try (Connection conn = getConnection()) {
            conn.setAutoCommit(false);
            String sqlSel = "SELECT v.MaVe, v.MaDatVe, v.MaSuat, v.MaGhe, v.GiaVe, v.MaQR, v.TrangThai, " +
                    "g.HangGhe, g.SoGhe, p.TenPhim, pc.TenPhong, sc.NgayChieu, sc.GioBatDau " +
                    "FROM Ve v LEFT JOIN Ghe g ON v.MaGhe = g.MaGhe " +
                    "LEFT JOIN SuatChieu sc ON v.MaSuat = sc.MaSuat " +
                    "LEFT JOIN Phim p ON sc.MaPhim = p.MaPhim " +
                    "LEFT JOIN PhongChieu pc ON sc.MaPhong = pc.MaPhong " +
                    "WHERE v.MaVe = ? AND v.TrangThai = N'Đã bán'";
            String sqlUp = "UPDATE Ve SET TrangThai = N'Đã check-in' WHERE MaVe = ? AND TrangThai = N'Đã bán'";

            for (Integer maVe : maVeIds) {
                Ve v = null;
                try (PreparedStatement ps = conn.prepareStatement(sqlSel)) {
                    ps.setInt(1, maVe);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            v = new Ve();
                            v.setMaVe(rs.getInt("MaVe"));
                            v.setMaDatVe(rs.getInt("MaDatVe"));
                            v.setMaSuat(rs.getInt("MaSuat"));
                            v.setMaGhe(rs.getInt("MaGhe"));
                            v.setGiaVe(rs.getBigDecimal("GiaVe"));
                            v.setMaQR(rs.getString("MaQR"));
                            v.setTrangThai("Đã check-in");
                            String hang = rs.getString("HangGhe");
                            int so = rs.getInt("SoGhe");
                            v.setTenGhe((hang != null ? hang : "") + (so > 0 ? so : ""));
                            v.setTenPhim(rs.getString("TenPhim"));
                            v.setTenPhong(rs.getString("TenPhong"));
                            java.sql.Date d = rs.getDate("NgayChieu");
                            if (d != null) v.setNgayChieu(d.toString());
                            Time t = rs.getTime("GioBatDau");
                            if (t != null) v.setGioChieu(t.toString().substring(0, 5));
                        }
                    }
                }
                if (v != null) {
                    try (PreparedStatement psUp = conn.prepareStatement(sqlUp)) {
                        psUp.setInt(1, maVe);
                        if (psUp.executeUpdate() > 0) {
                            checkedTickets.add(v);
                        }
                    }
                }
            }
            conn.commit();

            if (checkedTickets.isEmpty()) {
                result.put("success", false);
                result.put("statusCode", "ALREADY_CHECKED_IN");
                result.put("message", "Các vé đã chọn đều đã được check-in trước đó hoặc không hợp lệ!");
                return result;
            }
            result.put("success", true);
            result.put("statusCode", "SUCCESS");
            result.put("checkedTickets", checkedTickets);
            result.put("ve", checkedTickets.get(0));
            result.put("message", "Check-in thành công " + checkedTickets.size() + " vé! Mời quý khách vào phòng chiếu.");
            return result;
        } catch (Exception e) {
            e.printStackTrace();
            result.put("success", false);
            result.put("statusCode", "ERROR");
            result.put("message", "Lỗi khi check-in danh sách vé: " + e.getMessage());
            return result;
        }
    }

    /**
     * Thống kê tiến độ soát vé trong ngày hôm nay
     */
    public Map<String, Object> getThongKeCheckInHomNay() {
        Map<String, Object> map = new HashMap<>();
        int tongVeHomNay = 0;
        int veDaCheckIn = 0;

        String sql = "SELECT " +
                "COUNT(CASE WHEN v.TrangThai IN (N'Đã bán', N'Đã check-in') THEN 1 END) AS TongVe, " +
                "COUNT(CASE WHEN v.TrangThai = N'Đã check-in' THEN 1 END) AS DaCheckIn " +
                "FROM Ve v " +
                "JOIN SuatChieu sc ON v.MaSuat = sc.MaSuat " +
                "WHERE CONVERT(date, sc.NgayChieu) = CONVERT(date, GETDATE())";

        try (Connection conn = getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            if (rs.next()) {
                tongVeHomNay = rs.getInt("TongVe");
                veDaCheckIn = rs.getInt("DaCheckIn");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        int veChuaCheckIn = Math.max(0, tongVeHomNay - veDaCheckIn);
        int tyLe = tongVeHomNay > 0 ? (veDaCheckIn * 100 / tongVeHomNay) : 0;

        map.put("tongVeHomNay", tongVeHomNay);
        map.put("veDaCheckIn", veDaCheckIn);
        map.put("veChuaCheckIn", veChuaCheckIn);
        map.put("tyLe", tyLe);
        map.put("tyLeCheckIn", tyLe);
        return map;
    }

    /**
     * Lấy danh sách vé gần nhất để làm nhật ký / bảng kiểm soát soát vé
     */
    public List<Ve> getLichSuCheckIn() {
        return getLichSuCheckIn(null, "Đã check-in", null);
    }

    public List<Ve> getLichSuCheckIn(Integer maSuatFilter, String trangThaiFilter, String keywordFilter) {
        List<Ve> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT TOP 60 v.MaVe, v.MaDatVe, v.MaSuat, v.MaGhe, v.GiaVe, v.MaQR, v.TrangThai, ");
        sql.append("g.HangGhe, g.SoGhe, ");
        sql.append("p.TenPhim, pc.TenPhong, sc.NgayChieu, sc.GioBatDau, ");
        sql.append("kh.HoTen AS TenKH, kh.SDT AS SdtKH ");
        sql.append("FROM Ve v ");
        sql.append("LEFT JOIN Ghe g ON v.MaGhe = g.MaGhe ");
        sql.append("LEFT JOIN SuatChieu sc ON v.MaSuat = sc.MaSuat ");
        sql.append("LEFT JOIN Phim p ON sc.MaPhim = p.MaPhim ");
        sql.append("LEFT JOIN PhongChieu pc ON sc.MaPhong = pc.MaPhong ");
        sql.append("LEFT JOIN HoaDon hd ON v.MaDatVe = hd.MaDatVe ");
        sql.append("LEFT JOIN KhachHang kh ON hd.MaKH = kh.MaKH ");
        sql.append("WHERE (v.TrangThai IS NULL OR v.TrangThai <> N'Đã hủy') ");
        sql.append("AND (hd.TrangThai IS NULL OR hd.TrangThai <> N'Chờ thanh toán') ");

        List<Object> params = new ArrayList<>();
        if (maSuatFilter != null && maSuatFilter > 0) {
            sql.append("AND v.MaSuat = ? ");
            params.add(maSuatFilter);
        } else if (trangThaiFilter != null && !"Đã check-in".equalsIgnoreCase(trangThaiFilter.trim())) {
            // Khi lọc Chờ vào rạp hoặc Tất cả hôm nay -> giới hạn theo ngày hôm nay cho gọn ca trực
            sql.append("AND CONVERT(date, sc.NgayChieu) = CONVERT(date, GETDATE()) ");
        }

        if (trangThaiFilter != null && !trangThaiFilter.trim().isEmpty() && !"Tất cả".equalsIgnoreCase(trangThaiFilter.trim())) {
            sql.append("AND v.TrangThai = ? ");
            params.add(trangThaiFilter.trim());
        } else {
            sql.append("AND v.TrangThai IN (N'Đã bán', N'Đã check-in') ");
        }

        if (keywordFilter != null && !keywordFilter.trim().isEmpty()) {
            String kw = keywordFilter.trim();
            String kwNoHash = kw.startsWith("#") ? kw.substring(1).trim() : kw;
            String likeKw = "%" + kwNoHash + "%";
            sql.append("AND (CAST(v.MaVe AS VARCHAR) LIKE ? OR CAST(v.MaDatVe AS VARCHAR) LIKE ? ");
            sql.append("OR ('VE' + CAST(v.MaVe AS VARCHAR)) LIKE ? OR ('HD' + CAST(v.MaDatVe AS VARCHAR)) LIKE ? ");
            sql.append("OR (g.HangGhe + CAST(g.SoGhe AS VARCHAR)) LIKE ? OR kh.HoTen LIKE ? OR kh.SDT LIKE ?) ");
            for (int i = 0; i < 7; i++) params.add(likeKw);
        }

        sql.append("ORDER BY CASE WHEN v.TrangThai = N'Đã bán' THEN 0 ELSE 1 END, v.MaVe DESC");

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Ve ve = new Ve();
                    ve.setMaVe(rs.getInt("MaVe"));
                    ve.setMaDatVe(rs.getInt("MaDatVe"));
                    ve.setMaSuat(rs.getInt("MaSuat"));
                    ve.setMaGhe(rs.getInt("MaGhe"));
                    ve.setGiaVe(rs.getBigDecimal("GiaVe"));
                    ve.setMaQR(rs.getString("MaQR"));
                    ve.setTrangThai(rs.getString("TrangThai"));
                    ve.setTenKhachHang(rs.getString("TenKH"));
                    ve.setSdtKhachHang(rs.getString("SdtKH"));

                    String hang = rs.getString("HangGhe");
                    int so = rs.getInt("SoGhe");
                    ve.setTenGhe((hang != null ? hang : "") + (so > 0 ? so : ""));
                    ve.setTenPhim(rs.getString("TenPhim"));
                    ve.setTenPhong(rs.getString("TenPhong"));

                    java.sql.Date d = rs.getDate("NgayChieu");
                    if (d != null) ve.setNgayChieu(d.toString());

                    Time t = rs.getTime("GioBatDau");
                    if (t != null) ve.setGioChieu(t.toString().substring(0, 5));

                    list.add(ve);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * Lấy danh sách các suất chiếu hôm nay kèm số vé đã check-in / tổng vé đã bán
     */
    public List<Map<String, Object>> getSuatChieuCheckInHomNay() {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "SELECT sc.MaSuat, sc.GioBatDau, p.TenPhim, pc.TenPhong, " +
                "COUNT(CASE WHEN v.TrangThai IN (N'Đã bán', N'Đã check-in') THEN 1 END) AS TongVe, " +
                "COUNT(CASE WHEN v.TrangThai = N'Đã check-in' THEN 1 END) AS DaCheckIn " +
                "FROM SuatChieu sc " +
                "JOIN Phim p ON sc.MaPhim = p.MaPhim " +
                "JOIN PhongChieu pc ON sc.MaPhong = pc.MaPhong " +
                "LEFT JOIN Ve v ON sc.MaSuat = v.MaSuat " +
                "WHERE CONVERT(date, sc.NgayChieu) = CONVERT(date, GETDATE()) " +
                "AND (sc.TrangThai IS NULL OR sc.TrangThai <> N'Đã hủy') " +
                "GROUP BY sc.MaSuat, sc.GioBatDau, p.TenPhim, pc.TenPhong " +
                "ORDER BY sc.GioBatDau ASC";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                row.put("maSuat", rs.getInt("MaSuat"));
                Time t = rs.getTime("GioBatDau");
                row.put("gioBatDau", t != null ? t.toString().substring(0, 5) : "");
                row.put("tenPhim", rs.getString("TenPhim"));
                row.put("tenPhong", rs.getString("TenPhong"));
                row.put("tongVe", rs.getInt("TongVe"));
                row.put("daCheckIn", rs.getInt("DaCheckIn"));
                list.add(row);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
}
