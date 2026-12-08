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
                "AND OBJECT_ID(N'dbo.v_CaBanHang', N'V') IS NOT NULL THEN 1 ELSE 0 END AS Ready";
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
        String sql = "SELECT v.*, tkMo.HoTen AS TenNguoiMo, tkChot.HoTen AS TenNguoiChot " +
                "FROM dbo.v_CaBanHang v " +
                "LEFT JOIN dbo.TaiKhoan tkMo ON v.MaTKMo = tkMo.MaTK " +
                "LEFT JOIN dbo.TaiKhoan tkChot ON v.MaTKChot = tkChot.MaTK " +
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
        String sql = "SELECT v.*, tkMo.HoTen AS TenNguoiMo, tkChot.HoTen AS TenNguoiChot " +
                "FROM dbo.v_CaBanHang v " +
                "LEFT JOIN dbo.TaiKhoan tkMo ON v.MaTKMo = tkMo.MaTK " +
                "LEFT JOIN dbo.TaiKhoan tkChot ON v.MaTKChot = tkChot.MaTK " +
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

    public List<CaBanHang> getLichSuCa(int limit) {
        List<CaBanHang> list = new ArrayList<>();
        if (!isMigrationReady()) return list;
        int top = limit > 0 ? limit : 30;
        String sql = "SELECT TOP " + top + " v.*, tkMo.HoTen AS TenNguoiMo, tkChot.HoTen AS TenNguoiChot " +
                "FROM dbo.v_CaBanHang v " +
                "LEFT JOIN dbo.TaiKhoan tkMo ON v.MaTKMo = tkMo.MaTK " +
                "LEFT JOIN dbo.TaiKhoan tkChot ON v.MaTKChot = tkChot.MaTK " +
                "ORDER BY v.MaCa DESC";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapCa(rs));
            }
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

    public CaBanHang moCa(int maTK, BigDecimal tienDauCa, String tenCa) throws SQLException {
        String sqlWithName = "EXEC dbo.USP_Ca_Mo @MaTK = ?, @TienDauCa = ?, @TenCa = ?";
        try (Connection conn = getConnection()) {
            boolean hasTenCa = false;
            try (ResultSet rsCol = conn.getMetaData().getColumns(null, null, "CaBanHang", "TenCa")) {
                hasTenCa = rsCol.next();
            }
            if (hasTenCa) {
                try (PreparedStatement ps = conn.prepareStatement(sqlWithName)) {
                    ps.setInt(1, maTK);
                    ps.setBigDecimal(2, tienDauCa);
                    if (tenCa != null && !tenCa.trim().isEmpty()) {
                        ps.setString(3, tenCa.trim());
                    } else {
                        ps.setNull(3, Types.NVARCHAR);
                    }
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) return mapCa(rs);
                    }
                }
            } else {
                try (PreparedStatement ps = conn.prepareStatement("EXEC dbo.USP_Ca_Mo @MaTK = ?, @TienDauCa = ?")) {
                    ps.setInt(1, maTK);
                    ps.setBigDecimal(2, tienDauCa);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) return mapCa(rs);
                    }
                }
            }
        }
        return getCaDangMo();
    }

    public long lapPhieu(int maCa, int maTK, String loai, BigDecimal soTien, String noiDung,
                         String maYeuCau, boolean laTienCoc, Long maPhieuCocHoan) throws SQLException {
        String sql = "EXEC dbo.USP_Ca_LapPhieu @MaCa = ?, @MaTK = ?, @Loai = ?, @SoTien = ?, " +
                "@NoiDung = ?, @MaYeuCau = ?, @LaTienCoc = ?, @MaPhieuCocHoan = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maCa);
            ps.setInt(2, maTK);
            ps.setString(3, loai);
            ps.setBigDecimal(4, soTien);
            ps.setString(5, noiDung);
            ps.setString(6, maYeuCau);
            ps.setBoolean(7, laTienCoc);
            if (maPhieuCocHoan != null && maPhieuCocHoan > 0) {
                ps.setLong(8, maPhieuCocHoan);
            } else {
                ps.setNull(8, Types.BIGINT);
            }
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getLong("MaPhieu");
            }
        }
        return -1;
    }

    public CaBanHang chotCa(int maCa, int maTK, BigDecimal tienThucDem, String ghiChu) throws SQLException {
        String sql = "EXEC dbo.USP_Ca_Chot @MaCa = ?, @MaTK = ?, @TienThucDem = ?, @GhiChu = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maCa);
            ps.setInt(2, maTK);
            ps.setBigDecimal(3, tienThucDem);
            if (ghiChu != null && !ghiChu.trim().isEmpty()) {
                ps.setString(4, ghiChu.trim());
            } else {
                ps.setNull(4, Types.NVARCHAR);
            }
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapCa(rs);
            }
        }
        return getById(maCa);
    }

    private CaBanHang mapCa(ResultSet rs) throws SQLException {
        CaBanHang c = new CaBanHang();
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
        Object tkChot = rs.getObject("MaTKChot");
        if (tkChot != null) c.setMaTKChot(((Number) tkChot).intValue());
        c.setTenNguoiChot(rs.getString("TenNguoiChot"));
        c.setTienDauCa(rs.getBigDecimal("TienDauCa"));
        c.setSoHoaDonLap(rs.getLong("SoHoaDonLap"));
        c.setSoHoaDonDaThu(rs.getLong("SoHoaDonDaThu"));
        c.setTongHoaDonDaThu(rs.getBigDecimal("TongHoaDonDaThu"));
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
