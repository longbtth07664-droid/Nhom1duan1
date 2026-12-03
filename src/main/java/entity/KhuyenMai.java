// Khai báo gói chứa phần xử lý voucher.
package entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.Period;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
// Khai báo lớp dữ liệu được Hibernate ánh xạ xuống SQL Server.
@Entity
@Table(name = "KhuyenMai")
public class KhuyenMai {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    // Ánh xạ mã nội bộ của voucher với cột MaKM.
    @Column(name = "MaKM", nullable = false)
    private Integer maKM;

    // Ánh xạ tên chương trình với cột TenKM.
    @Column(name = "TenKM", length = 100, nullable = false)
    private String tenKM;

    // Ánh xạ mã voucher với cột MaCode.
    @Column(name = "MaCode", length = 50, nullable = false, unique = true)
    private String maCode;

    // Ánh xạ phần trăm giảm với cột PhanTramGiam.
    @Column(name = "PhanTramGiam", precision = 5, scale = 2, nullable = false)
    private BigDecimal phanTramGiam = BigDecimal.ZERO;

    // Ánh xạ mức giảm tối đa với cột SoTienGiamToiDa.
    @Column(name = "SoTienGiamToiDa", precision = 18, scale = 2, nullable = false)
    private BigDecimal soTienGiamToiDa = BigDecimal.ZERO;

    // Ánh xạ giá trị đơn tối thiểu với cột DonToiThieu.
    @Column(name = "DonToiThieu", precision = 18, scale = 2, nullable = false)
    private BigDecimal donToiThieu = BigDecimal.ZERO;

    // --- Điều kiện Khung giờ chiếu (Theo giờ) ---
    @Column(name = "GioChieuTu")
    private LocalTime gioChieuTu; // VD: 08:00 (Early Bird)

    // Ánh xạ giờ chiếu kết thúc với cột GioChieuDen.
    @Column(name = "GioChieuDen")
    private LocalTime gioChieuDen; // VD: 12:00

    // --- Điều kiện Thứ trong tuần (Chuỗi VD: '2,3,4,5' hoặc 'ALL') ---
    @Column(name = "ThuTrongTuan", length = 50)
    private String thuTrongTuan = "ALL";

    // --- Điều kiện Độ tuổi (Theo tuổi khách hàng) ---
    @Column(name = "TuoiToiThieu")
    private Integer tuoiToiThieu; // VD: 12 (Từ 12 tuổi)

    // Ánh xạ tuổi tối đa với cột TuoiToiDa.
    @Column(name = "TuoiToiDa")
    private Integer tuoiToiDa; // VD: 22 (U22 Học sinh Sinh viên)

    // --- Điều kiện Số lượng vé tối thiểu & Định dạng ---
    @Column(name = "SoVeToiThieu", nullable = false)
    private int soVeToiThieu = 1;

    // Ánh xạ mã định dạng áp dụng với cột MaDinhDangApDung.
    @Column(name = "MaDinhDangApDung")
    private Integer maDinhDangApDung; // NULL = Mọi định dạng

    // --- Thời hạn chương trình ---
    @Column(name = "NgayBatDau", nullable = false)
    private LocalDateTime ngayBatDau;

    // Ánh xạ ngày kết thúc với cột NgayKetThuc.
    @Column(name = "NgayKetThuc", nullable = false)
    private LocalDateTime ngayKetThuc;

    // Ánh xạ trạng thái với cột TrangThai.
    @Column(name = "TrangThai", length = 30, nullable = false)
    private String trangThai = "Đang áp dụng";

    // Lớp kết quả kiểm tra tính hợp lệ của mã
    public static class ValidationResult {
        private final boolean valid;
        private final String message;
        private final BigDecimal tienGiam;

        // Tạo kết quả kiểm tra voucher gồm trạng thái, thông báo và số tiền.
        public ValidationResult(boolean valid, String message, BigDecimal tienGiam) {
            // Lưu kết quả kiểm tra vào đối tượng.
            this.valid = valid;
            // Lưu nội dung phản hồi vào đối tượng.
            this.message = message;
            // Lưu số tiền giảm vào đối tượng.
            this.tienGiam = tienGiam != null ? tienGiam : BigDecimal.ZERO;
        }

        // Trả về kết quả kiểm tra.
        public boolean isValid() { return valid; }
        // Trả về nội dung phản hồi.
        public String getMessage() { return message; }
        // Trả về số tiền giảm.
        public BigDecimal getTienGiam() { return tienGiam; }
    }

    /**
     * Kiểm tra toàn diện tất cả các tiêu chí điều kiện:
     * - Trạng thái & Hạn sử dụng
     * - Đơn tối thiểu & Số vé tối thiểu
     * - Khung giờ chiếu (Early Bird / Midnight / Happy Hour)
     * - Thứ trong tuần (Thứ 3 vui vẻ, ngày trong tuần vs cuối tuần)
     * - Độ tuổi khách hàng (HSSV / Trẻ em / Người cao tuổi)
     */
    public ValidationResult validate(SuatChieu sc, KhachHang kh, int soLuongVe, BigDecimal tongTien) {
        return validate(sc, kh, soLuongVe, tongTien, tongTien, soLuongVe);
    }

    public ValidationResult validate(SuatChieu sc, KhachHang kh, int soLuongVe, BigDecimal tongTien, BigDecimal tongTienVe, int eligibleTickets) {
        return validate(sc, kh, soLuongVe, tongTien, tongTienVe, eligibleTickets, false);
    }

    public ValidationResult validate(SuatChieu sc, KhachHang kh, int soLuongVe, BigDecimal tongTien, BigDecimal tongTienVe, int eligibleTickets, boolean skipAgeCheck) {
        return validate(sc, kh, soLuongVe, tongTien, tongTienVe, eligibleTickets, null, skipAgeCheck);
    }

    public ValidationResult validate(SuatChieu sc, KhachHang kh, int soLuongVe, BigDecimal tongTien, BigDecimal tongTienVe, int eligibleTickets, BigDecimal eligibleTicketAmount, boolean skipAgeCheck) {
        // Lưu thời điểm hiện tại để dùng ở các bước sau.
        LocalDateTime now = LocalDateTime.now();

        // 1. Kiểm tra trạng thái
        if (!"Đang áp dụng".equalsIgnoreCase(trangThai)) {
            // Tạo đối tượng kết quả để chuyển sang bước tiếp theo.
            return new ValidationResult(false, "Mã giảm giá này hiện đang tạm dừng hoặc không còn áp dụng!", BigDecimal.ZERO);
        }

        // 2. Kiểm tra thời hạn
        if (ngayBatDau != null && now.isBefore(ngayBatDau)) {
            // Tạo đối tượng kết quả để chuyển sang bước tiếp theo.
            return new ValidationResult(false, "Chương trình khuyến mãi này chưa bắt đầu!", BigDecimal.ZERO);
        }
        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (ngayKetThuc != null && now.isAfter(ngayKetThuc)) {
            // Tạo đối tượng kết quả để chuyển sang bước tiếp theo.
            return new ValidationResult(false, "Mã giảm giá này đã hết hạn sử dụng!", BigDecimal.ZERO);
        }

        // 3. Kiểm tra đơn hàng tối thiểu
        if (donToiThieu != null && donToiThieu.compareTo(BigDecimal.ZERO) > 0) {
            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (tongTien == null || tongTien.compareTo(donToiThieu) < 0) {
                // Tạo đối tượng kết quả để chuyển sang bước tiếp theo.
                return new ValidationResult(false, "Đơn hàng chưa đạt mức tối thiểu " + formatMoney(donToiThieu) + " để áp dụng mã!", BigDecimal.ZERO);
            }
        }

        // 4. Kiểm tra số lượng vé tối thiểu
        if (soLuongVe < soVeToiThieu) {
            // Tạo đối tượng kết quả để chuyển sang bước tiếp theo.
            return new ValidationResult(false, "Mã ưu đãi này yêu cầu mua tối thiểu từ " + soVeToiThieu + " vé xem phim trở lên!", BigDecimal.ZERO);
        }

        // 5. KIỂM TRA KHUNG GIỜ CHIẾU (Theo giờ bắt đầu suất chiếu)
        if (sc != null && sc.getGioBatDau() != null) {
            LocalTime gioChieu = sc.getGioBatDau();
            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (gioChieuTu != null && gioChieu.isBefore(gioChieuTu)) {
                // Tạo đối tượng kết quả để chuyển sang bước tiếp theo.
                return new ValidationResult(false, "Mã chỉ áp dụng cho suất chiếu từ " + gioChieuTu + " đến " + (gioChieuDen != null ? gioChieuDen : "23:59") + ". Suất chiếu này bắt đầu lúc " + gioChieu + "!", BigDecimal.ZERO);
            }
            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (gioChieuDen != null && gioChieu.isAfter(gioChieuDen)) {
                // Tạo đối tượng kết quả để chuyển sang bước tiếp theo.
                return new ValidationResult(false, "Mã chỉ áp dụng cho suất chiếu trước " + gioChieuDen + ". Suất chiếu này bắt đầu lúc " + gioChieu + "!", BigDecimal.ZERO);
            }
        }

        // 6. KIỂM TRA THỨ TRONG TUẦN
        if (sc != null && sc.getNgayChieu() != null) {
            LocalDate ngay = sc.getNgayChieu();
            int dayOfWeek = ngay.getDayOfWeek().getValue(); // 1 (Mon) - 7 (Sun)
            int thuVn = (dayOfWeek == 7) ? 8 : (dayOfWeek + 1); // 2..7, 8 (CN)
            String thuStr = (thuVn == 8) ? "CN" : String.valueOf(thuVn);

            // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
            if (thuTrongTuan != null && !thuTrongTuan.trim().isEmpty() && !"ALL".equalsIgnoreCase(thuTrongTuan.trim())) {
                boolean matched = false;
                // Duyệt ngày trong tuần để xử lý từng mục.
                for (String t : thuTrongTuan.split(",")) {
                    if (t.trim().equalsIgnoreCase(thuStr) || t.trim().equalsIgnoreCase(String.valueOf(thuVn))) {
                        matched = true;
                        break;
                    }
                }
                if (!matched) {
                    // Tạo đối tượng kết quả để chuyển sang bước tiếp theo.
                    return new ValidationResult(false, "Mã giảm giá chỉ áp dụng vào các ngày (" + formatThu(thuTrongTuan) + "). Suất chiếu vào " + (thuVn == 8 ? "Chủ Nhật" : "Thứ " + thuVn) + " không thỏa điều kiện!", BigDecimal.ZERO);
                }
            }
        }

        // 7. KIỂM TRA ĐỘ TUỔI KHÁCH HÀNG (Dựa trên ngày sinh hoặc giấy tờ - bỏ qua nếu nhân viên POS đã xác thực tại quầy)
        if (!skipAgeCheck && (tuoiToiThieu != null || tuoiToiDa != null)) {
            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (kh == null || kh.getNgaySinh() == null) {
                // Tạo đối tượng kết quả để chuyển sang bước tiếp theo.
                return new ValidationResult(false, "Mã giảm giá này yêu cầu thành viên có Ngày sinh hợp lệ (hoặc xuất trình Thẻ HSSV/CCCD tại quầy)!", BigDecimal.ZERO);
            }
            int tuoi = kh.getTuoi();
            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (tuoiToiThieu != null && tuoi < tuoiToiThieu) {
                // Tạo đối tượng kết quả để chuyển sang bước tiếp theo.
                return new ValidationResult(false, "Mã ưu đãi yêu cầu độ tuổi từ " + tuoiToiThieu + " tuổi trở lên (Tuổi hiện tại của khách: " + tuoi + ")!", BigDecimal.ZERO);
            }
            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (tuoiToiDa != null && tuoi > tuoiToiDa) {
                // Tạo đối tượng kết quả để chuyển sang bước tiếp theo.
                return new ValidationResult(false, "Mã ưu đãi chỉ dành cho độ tuổi tối đa " + tuoiToiDa + " tuổi (Tuổi hiện tại của khách: " + tuoi + ")!", BigDecimal.ZERO);
            }
        }

        // 8. TÍNH TOÁN SỐ TIỀN GIẢM HỢP LỆ
        boolean hasAgeLimit = (tuoiToiThieu != null || tuoiToiDa != null);
        int apDungVe = (hasAgeLimit && soLuongVe > 0 && eligibleTickets > 0 && eligibleTickets <= soLuongVe)
                ? eligibleTickets : soLuongVe;

        BigDecimal baseAmount = tongTien;
        if (hasAgeLimit) {
            if (eligibleTicketAmount != null && eligibleTicketAmount.compareTo(BigDecimal.ZERO) > 0) {
                baseAmount = eligibleTicketAmount;
            } else if (soLuongVe > 1 && apDungVe < soLuongVe) {
                BigDecimal ticketPool = (tongTienVe != null && tongTienVe.compareTo(BigDecimal.ZERO) > 0) ? tongTienVe : tongTien;
                if (ticketPool != null) {
                    baseAmount = ticketPool.multiply(BigDecimal.valueOf(apDungVe))
                            .divide(BigDecimal.valueOf(soLuongVe), 0, RoundingMode.HALF_UP);
                }
            }
        }

        BigDecimal tienGiam = BigDecimal.ZERO;
        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (phanTramGiam != null && phanTramGiam.compareTo(BigDecimal.ZERO) > 0 && baseAmount != null) {
            tienGiam = baseAmount.multiply(phanTramGiam).divide(BigDecimal.valueOf(100), 0, RoundingMode.HALF_UP);
        }
        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (soTienGiamToiDa != null && soTienGiamToiDa.compareTo(BigDecimal.ZERO) > 0) {
            // Kiểm tra điều kiện về số tiền giảm và mức giảm tối đa.
            if (tienGiam.compareTo(soTienGiamToiDa) > 0) {
                tienGiam = soTienGiamToiDa;
            }
        }

        String scopeNote = (hasAgeLimit && soLuongVe > 1 && apDungVe < soLuongVe)
                ? (" cho " + apDungVe + "/" + soLuongVe + " vé đủ điều kiện")
                : "";
        // Tạo đối tượng kết quả để chuyển sang bước tiếp theo.
        return new ValidationResult(true, "Áp dụng thành công mã [" + maCode + "]" + scopeNote + "! Đã giảm " + formatMoney(tienGiam), tienGiam);
    }

    // Định dạng số tiền để hiển thị trong thông báo.
    private String formatMoney(BigDecimal amount) {
        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (amount == null) return "0 đ";
        return String.format("%,d đ", amount.longValue());
    }

    // Đổi mã ngày trong tuần sang tên ngày dễ đọc.
    private String formatThu(String thuStr) {
        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (thuStr == null) return "";
        return thuStr.replace("8", "Chủ Nhật").replace("2", "Thứ 2").replace("3", "Thứ 3")
                .replace("4", "Thứ 4").replace("5", "Thứ 5").replace("6", "Thứ 6").replace("7", "Thứ 7");
    }
}
