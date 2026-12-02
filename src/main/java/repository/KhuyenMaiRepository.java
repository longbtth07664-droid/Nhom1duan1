// Khai báo gói chứa phần xử lý voucher.
package repository;

import entity.KhachHang;
import entity.KhuyenMai;
import entity.SuatChieu;

import java.math.BigDecimal;
import java.sql.*;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.List;

public class KhuyenMaiRepository {

    private static final String DB_URL = "jdbc:sqlserver://localhost:1433;databaseName=QuanLyDatVeRapPhim;encrypt=true;trustServerCertificate=true;";
    private static final String DB_USER = "sa";
    private static final String DB_PASS = "123";

    // Chuẩn bị kết nối SQL trước khi kho dữ liệu được gọi.
    static {
        try {
            Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (ClassNotFoundException e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
        }
    }

    // Mở kết nối SQL Server cho thao tác voucher.
    private Connection getConnection() throws SQLException {
        return DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
    }

    // Lấy toàn bộ danh sách voucher từ cơ sở dữ liệu.
    public List<KhuyenMai> getAll() {
        // Khởi tạo danh sách kết quả để xử lý dữ liệu.
        List<KhuyenMai> list = new ArrayList<>();
        // Khai báo truy vấn lấy dữ liệu từ cơ sở dữ liệu.
        String sql = "SELECT * FROM KhuyenMai ORDER BY MaKM DESC";
        // Mở kết nối và câu lệnh SQL, tự đóng sau khi dùng.
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            // Đọc lần lượt từng dòng kết quả SQL.
            while (rs.next()) {
                // Bổ sung dữ liệu vào danh sách kết quả.
                list.add(mapResultSet(rs));
            }
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (SQLException e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
        }
        // Trả về danh sách kết quả đã xử lý.
        return list;
    }

    // Tra cứu voucher theo mã.
    public KhuyenMai getById(int id) {
        // Khai báo truy vấn lấy dữ liệu từ cơ sở dữ liệu.
        String sql = "SELECT * FROM KhuyenMai WHERE MaKM = ?";
        // Mở kết nối và câu lệnh SQL, tự đóng sau khi dùng.
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            // Gắn mã bản ghi vào tham số truy vấn.
            ps.setInt(1, id);
            // Thực thi truy vấn và đọc dữ liệu trả về.
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResultSet(rs);
                }
            }
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (SQLException e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
        }
        // Trả null để báo không có kết quả hợp lệ.
        return null;
    }

    // Tra voucher theo mã người dùng nhập.
    public KhuyenMai getByCode(String code) {
        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (code == null || code.trim().isEmpty()) return null;
        // Khai báo truy vấn lấy dữ liệu từ cơ sở dữ liệu.
        String sql = "SELECT * FROM KhuyenMai WHERE UPPER(LTRIM(RTRIM(MaCode))) = UPPER(LTRIM(RTRIM(?)))";
        // Mở kết nối và câu lệnh SQL, tự đóng sau khi dùng.
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            // Gắn giá trị vào tham số SQL tương ứng.
            ps.setString(1, code.trim());
            // Thực thi truy vấn và đọc dữ liệu trả về.
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResultSet(rs);
                }
            }
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (SQLException e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
        }
        // Trả null để báo không có kết quả hợp lệ.
        return null;
    }

    // Lấy các voucher đang áp dụng và còn hạn sử dụng.
    public List<KhuyenMai> getActiveVouchers() {
        // Khởi tạo danh sách kết quả để xử lý dữ liệu.
        List<KhuyenMai> list = new ArrayList<>();
        // Khai báo truy vấn lấy dữ liệu từ cơ sở dữ liệu.
        String sql = "SELECT * FROM KhuyenMai WHERE TrangThai = N'Đang áp dụng' AND NgayBatDau <= GETDATE() AND NgayKetThuc >= GETDATE() ORDER BY PhanTramGiam DESC";
        // Mở kết nối và câu lệnh SQL, tự đóng sau khi dùng.
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            // Đọc lần lượt từng dòng kết quả SQL.
            while (rs.next()) {
                // Bổ sung dữ liệu vào danh sách kết quả.
                list.add(mapResultSet(rs));
            }
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (SQLException e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
        }
        // Trả về danh sách kết quả đã xử lý.
        return list;
    }

    // Ghi voucher mới vào cơ sở dữ liệu.
    public boolean add(KhuyenMai km) {
        // Khai báo câu SQL thêm bản ghi mới.
        String sql = "INSERT INTO KhuyenMai (TenKM, MaCode, PhanTramGiam, SoTienGiamToiDa, DonToiThieu, " +
                     "GioChieuTu, GioChieuDen, ThuTrongTuan, TuoiToiThieu, TuoiToiDa, SoVeToiThieu, " +
                     "NgayBatDau, NgayKetThuc, TrangThai) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        // Mở kết nối và câu lệnh SQL, tự đóng sau khi dùng.
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            // Gắn tên chương trình vào tham số truy vấn.
            ps.setString(1, km.getTenKM());
            // Gắn mã voucher vào tham số truy vấn.
            ps.setString(2, km.getMaCode().toUpperCase().trim());
            // Gắn phần trăm giảm vào tham số truy vấn.
            ps.setBigDecimal(3, km.getPhanTramGiam() != null ? km.getPhanTramGiam() : BigDecimal.ZERO);
            // Gắn mức giảm tối đa vào tham số truy vấn.
            ps.setBigDecimal(4, km.getSoTienGiamToiDa() != null ? km.getSoTienGiamToiDa() : BigDecimal.ZERO);
            // Gắn giá trị đơn tối thiểu vào tham số truy vấn.
            ps.setBigDecimal(5, km.getDonToiThieu() != null ? km.getDonToiThieu() : BigDecimal.ZERO);

            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (km.getGioChieuTu() != null) ps.setTime(6, Time.valueOf(km.getGioChieuTu()));
            // Gắn giá trị vào tham số SQL tương ứng.
            else ps.setNull(6, Types.TIME);

            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (km.getGioChieuDen() != null) ps.setTime(7, Time.valueOf(km.getGioChieuDen()));
            // Gắn giá trị vào tham số SQL tương ứng.
            else ps.setNull(7, Types.TIME);

            // Gắn ngày trong tuần vào tham số truy vấn.
            ps.setString(8, km.getThuTrongTuan() != null ? km.getThuTrongTuan() : "ALL");

            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (km.getTuoiToiThieu() != null) ps.setInt(9, km.getTuoiToiThieu());
            // Gắn giá trị vào tham số SQL tương ứng.
            else ps.setNull(9, Types.INTEGER);

            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (km.getTuoiToiDa() != null) ps.setInt(10, km.getTuoiToiDa());
            // Gắn giá trị vào tham số SQL tương ứng.
            else ps.setNull(10, Types.INTEGER);

            // Gắn số vé tối thiểu vào tham số truy vấn.
            ps.setInt(11, km.getSoVeToiThieu() > 0 ? km.getSoVeToiThieu() : 1);
            // Gắn ngày bắt đầu vào tham số truy vấn.
            ps.setTimestamp(12, km.getNgayBatDau() != null ? Timestamp.valueOf(km.getNgayBatDau()) : new Timestamp(System.currentTimeMillis()));
            // Gắn ngày kết thúc vào tham số truy vấn.
            ps.setTimestamp(13, km.getNgayKetThuc() != null ? Timestamp.valueOf(km.getNgayKetThuc()) : Timestamp.valueOf(LocalDateTime.now().plusMonths(1)));
            // Gắn trạng thái vào tham số truy vấn.
            ps.setString(14, km.getTrangThai() != null ? km.getTrangThai() : "Đang áp dụng");

            // Thực thi lệnh ghi và lấy số dòng bị tác động.
            return ps.executeUpdate() > 0;
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (SQLException e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
            // Báo thao tác không thành công.
            return false;
        }
    }

    // Lưu các thay đổi của voucher vào cơ sở dữ liệu.
    public boolean update(KhuyenMai km) {
        // Khai báo câu SQL cập nhật dữ liệu theo mã.
        String sql = "UPDATE KhuyenMai SET TenKM = ?, MaCode = ?, PhanTramGiam = ?, SoTienGiamToiDa = ?, DonToiThieu = ?, " +
                     "GioChieuTu = ?, GioChieuDen = ?, ThuTrongTuan = ?, TuoiToiThieu = ?, TuoiToiDa = ?, SoVeToiThieu = ?, " +
                     "NgayBatDau = ?, NgayKetThuc = ?, TrangThai = ? WHERE MaKM = ?";
        // Mở kết nối và câu lệnh SQL, tự đóng sau khi dùng.
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            // Gắn tên chương trình vào tham số truy vấn.
            ps.setString(1, km.getTenKM());
            // Gắn mã voucher vào tham số truy vấn.
            ps.setString(2, km.getMaCode().toUpperCase().trim());
            // Gắn phần trăm giảm vào tham số truy vấn.
            ps.setBigDecimal(3, km.getPhanTramGiam());
            // Gắn mức giảm tối đa vào tham số truy vấn.
            ps.setBigDecimal(4, km.getSoTienGiamToiDa());
            // Gắn giá trị đơn tối thiểu vào tham số truy vấn.
            ps.setBigDecimal(5, km.getDonToiThieu());

            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (km.getGioChieuTu() != null) ps.setTime(6, Time.valueOf(km.getGioChieuTu()));
            // Gắn giá trị vào tham số SQL tương ứng.
            else ps.setNull(6, Types.TIME);

            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (km.getGioChieuDen() != null) ps.setTime(7, Time.valueOf(km.getGioChieuDen()));
            // Gắn giá trị vào tham số SQL tương ứng.
            else ps.setNull(7, Types.TIME);

            // Gắn ngày trong tuần vào tham số truy vấn.
            ps.setString(8, km.getThuTrongTuan());

            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (km.getTuoiToiThieu() != null) ps.setInt(9, km.getTuoiToiThieu());
            // Gắn giá trị vào tham số SQL tương ứng.
            else ps.setNull(9, Types.INTEGER);

            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (km.getTuoiToiDa() != null) ps.setInt(10, km.getTuoiToiDa());
            // Gắn giá trị vào tham số SQL tương ứng.
            else ps.setNull(10, Types.INTEGER);

            // Gắn số vé tối thiểu vào tham số truy vấn.
            ps.setInt(11, km.getSoVeToiThieu());
            // Gắn giá trị vào tham số SQL tương ứng.
            ps.setTimestamp(12, Timestamp.valueOf(km.getNgayBatDau()));
            ps.setTimestamp(13, Timestamp.valueOf(km.getNgayKetThuc()));
            // Gắn trạng thái vào tham số truy vấn.
            ps.setString(14, km.getTrangThai());
            // Gắn mã nội bộ của voucher vào tham số truy vấn.
            ps.setInt(15, km.getMaKM());

            // Thực thi lệnh ghi và lấy số dòng bị tác động.
            return ps.executeUpdate() > 0;
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (SQLException e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
            // Báo thao tác không thành công.
            return false;
        }
    }

    // Xóa voucher theo mã được chọn.
    public boolean delete(int id) {
        // Khai báo câu SQL xóa dữ liệu theo mã.
        String sql = "DELETE FROM KhuyenMai WHERE MaKM = ?";
        // Mở kết nối và câu lệnh SQL, tự đóng sau khi dùng.
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            // Gắn mã bản ghi vào tham số truy vấn.
            ps.setInt(1, id);
            // Thực thi lệnh ghi và lấy số dòng bị tác động.
            return ps.executeUpdate() > 0;
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (SQLException e) {
            // Nếu đã phát sinh hóa đơn liên kết, chuyển trạng thái thành Ngưng áp dụng
            String sqlUpdate = "UPDATE KhuyenMai SET TrangThai = N'Đã hủy' WHERE MaKM = ?";
            // Mở kết nối và câu lệnh SQL, tự đóng sau khi dùng.
            try (Connection conn2 = getConnection();
                 PreparedStatement ps2 = conn2.prepareStatement(sqlUpdate)) {
                // Gắn mã bản ghi vào tham số truy vấn.
                ps2.setInt(1, id);
                // Thực thi lệnh ghi và lấy số dòng bị tác động.
                return ps2.executeUpdate() > 0;
            // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
            } catch (SQLException ex) {
                // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
                ex.printStackTrace();
                // Báo thao tác không thành công.
                return false;
            }
        }
    }

    // Chuyển một dòng SQL thành đối tượng voucher.
    private KhuyenMai mapResultSet(ResultSet rs) throws SQLException {
        // Khởi tạo voucher để xử lý dữ liệu.
        KhuyenMai km = new KhuyenMai();
        // Gán mã nội bộ của voucher cho bản ghi đang xử lý.
        km.setMaKM(rs.getInt("MaKM"));
        // Gán tên chương trình cho bản ghi đang xử lý.
        km.setTenKM(rs.getString("TenKM"));
        // Gán mã voucher cho bản ghi đang xử lý.
        km.setMaCode(rs.getString("MaCode"));
        // Gán phần trăm giảm cho bản ghi đang xử lý.
        km.setPhanTramGiam(rs.getBigDecimal("PhanTramGiam"));
        // Gán mức giảm tối đa cho bản ghi đang xử lý.
        km.setSoTienGiamToiDa(rs.getBigDecimal("SoTienGiamToiDa"));
        // Gán giá trị đơn tối thiểu cho bản ghi đang xử lý.
        km.setDonToiThieu(rs.getBigDecimal("DonToiThieu"));

        try {
            Time tu = rs.getTime("GioChieuTu");
            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (tu != null) km.setGioChieuTu(tu.toLocalTime());
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception ignored) {}

        try {
            Time den = rs.getTime("GioChieuDen");
            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (den != null) km.setGioChieuDen(den.toLocalTime());
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception ignored) {}

        try {
            // Gán ngày trong tuần cho bản ghi đang xử lý.
            km.setThuTrongTuan(rs.getString("ThuTrongTuan"));
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception ignored) {}

        try {
            int tuTuoi = rs.getInt("TuoiToiThieu");
            // Kiểm tra giới hạn tuổi áp dụng voucher.
            if (!rs.wasNull()) km.setTuoiToiThieu(tuTuoi);
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception ignored) {}

        try {
            int denTuoi = rs.getInt("TuoiToiDa");
            // Kiểm tra giới hạn tuổi áp dụng voucher.
            if (!rs.wasNull()) km.setTuoiToiDa(denTuoi);
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception ignored) {}

        try {
            // Gán số vé tối thiểu cho bản ghi đang xử lý.
            km.setSoVeToiThieu(rs.getInt("SoVeToiThieu"));
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception ignored) {
            // Gán số vé tối thiểu cho bản ghi đang xử lý.
            km.setSoVeToiThieu(1);
        }

        Timestamp start = rs.getTimestamp("NgayBatDau");
        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (start != null) km.setNgayBatDau(start.toLocalDateTime());

        Timestamp end = rs.getTimestamp("NgayKetThuc");
        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (end != null) km.setNgayKetThuc(end.toLocalDateTime());

        // Gán trạng thái cho bản ghi đang xử lý.
        km.setTrangThai(rs.getString("TrangThai"));
        // Trả về voucher đã xử lý.
        return km;
    }
}
