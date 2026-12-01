// Khai báo gói chứa phần xử lý voucher.
package controller;

import entity.KhuyenMai;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import repository.KhuyenMaiRepository;

import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.Locale;
import java.util.List;
import java.util.stream.Collectors;

// Đăng ký các đường dẫn dẫn đến servlet voucher.
@WebServlet(name = "KhuyenMaiServlet", urlPatterns = {"/quan-ly-khuyen-mai"})
public class KhuyenMaiServlet extends HttpServlet {

    private static final String LIST_URL = "/quan-ly-khuyen-mai";
    // Lưu đường dẫn trang JSP dùng để trả kết quả.
    private static final String ADD_VIEW = "/WEB-INF/views/khuyen-mai/add.jsp";
    private static final String EDIT_VIEW = "/WEB-INF/views/khuyen-mai/edit.jsp";
    private static final DateTimeFormatter DISPLAY_DATE = DateTimeFormatter.ofPattern("dd/MM/yyyy");

    // Khởi tạo lớp truy cập dữ liệu mà phần xử lý này sử dụng.
    private final KhuyenMaiRepository khuyenMaiRepo = new KhuyenMaiRepository();

    @Override
    // Xử lý yêu cầu đọc và chuyển dữ liệu sang trang hiển thị.
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        // Đọc dữ liệu biểu mẫu theo UTF-8.
        req.setCharacterEncoding("UTF-8");
        // Đặt bảng mã UTF-8 cho dữ liệu trả về.
        resp.setCharacterEncoding("UTF-8");

        // Đọc thao tác từ yêu cầu.
        String action = req.getParameter("action");
        // Chọn nhánh xử lý theo thao tác yêu cầu.
        if ("add".equalsIgnoreCase(action)) {
            // Khởi tạo voucher để xử lý dữ liệu.
            KhuyenMai voucher = new KhuyenMai();
            // Đặt mức giảm mặc định là 15% khi mở trang thêm.
            voucher.setPhanTramGiam(BigDecimal.valueOf(15));
            // Đặt mức giảm tối đa mặc định là 50.000 đồng.
            voucher.setSoTienGiamToiDa(BigDecimal.valueOf(50_000));
            // Hiển thị biểu mẫu voucher tương ứng với kết quả xử lý.
            hienThiForm(req, resp, voucher, ADD_VIEW, null);
            return;
        }
        // Chọn nhánh xử lý theo thao tác yêu cầu.
        if ("edit".equalsIgnoreCase(action)) {
            // Tìm voucher theo mã nội bộ trong yêu cầu sửa.
            KhuyenMai voucher = timVoucher(req.getParameter("id"));
            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (voucher == null) {
                // Trả mã HTTP lỗi và dừng thao tác hiện tại.
                resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Không tìm thấy voucher.");
                return;
            }
            // Hiển thị biểu mẫu voucher tương ứng với kết quả xử lý.
            hienThiForm(req, resp, voucher, EDIT_VIEW, null);
            return;
        }

        // Đọc từ khóa tìm kiếm từ yêu cầu.
        String keyword = trimOrNull(req.getParameter("keyword"));
        // Tra cứu danh sách kết quả từ cơ sở dữ liệu.
        List<KhuyenMai> list = khuyenMaiRepo.getAll();
        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (keyword != null) {
            String search = keyword.toLowerCase(Locale.ROOT);
            list = list.stream()
                    .filter(km -> containsIgnoreCase(km.getTenKM(), search) || containsIgnoreCase(km.getMaCode(), search))
                    .collect(Collectors.toList());
        }

        // Đưa danh sách voucher vào dữ liệu hiển thị.
        req.setAttribute("listKhuyenMai", list);
        // Đưa từ khóa tìm kiếm vào dữ liệu hiển thị.
        req.setAttribute("keyword", keyword);
        // Truyền giá trị displayDate cho JSP.
        req.setAttribute("displayDate", DISPLAY_DATE);
        // Chuyển nội dung yêu cầu sang JSP để hiển thị.
        req.getRequestDispatcher("/khuyen-mai/view.jsp").forward(req, resp);
    }

    @Override
    // Phân phối yêu cầu ghi theo thao tác gửi từ biểu mẫu.
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        // Đọc dữ liệu biểu mẫu theo UTF-8.
        req.setCharacterEncoding("UTF-8");
        // Đặt bảng mã UTF-8 cho dữ liệu trả về.
        resp.setCharacterEncoding("UTF-8");

        // Đọc thao tác từ yêu cầu.
        String action = req.getParameter("action");
        // Chọn nhánh xử lý theo thao tác yêu cầu.
        if ("delete".equalsIgnoreCase(action)) {
            try {
                // Đọc mã bản ghi từ yêu cầu.
                int id = Integer.parseInt(req.getParameter("id"));
                // Tra cứu kết quả thao tác từ cơ sở dữ liệu.
                boolean ok = khuyenMaiRepo.delete(id);
                // Lưu thông báo trong phiên để hiển thị ở trang tiếp theo.
                req.getSession().setAttribute("kmFlashMsg", ok ? "Đã xóa / hủy mã khuyến mãi!" : "Không thể xóa mã khuyến mãi!");
                req.getSession().setAttribute("kmFlashType", ok ? "success" : "error");
            // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
            } catch (Exception e) {
                // Lưu thông báo trong phiên để hiển thị ở trang tiếp theo.
                req.getSession().setAttribute("kmFlashMsg", "ID không hợp lệ!");
                req.getSession().setAttribute("kmFlashType", "error");
            }
            // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
            resp.sendRedirect(req.getContextPath() + "/quan-ly-khuyen-mai");
            return;
        }

        // Chọn nhánh xử lý theo thao tác yêu cầu.
        if ("toggle".equalsIgnoreCase(action)) {
            try {
                // Đọc mã bản ghi từ yêu cầu.
                int id = Integer.parseInt(req.getParameter("id"));
                // Tra cứu voucher từ cơ sở dữ liệu.
                KhuyenMai km = khuyenMaiRepo.getById(id);
                // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
                if (km != null) {
                    String nextStatus = "Đang áp dụng".equalsIgnoreCase(km.getTrangThai()) ? "Tạm ngưng" : "Đang áp dụng";
                    // Gán trạng thái cho bản ghi đang xử lý.
                    km.setTrangThai(nextStatus);
                    khuyenMaiRepo.update(km);
                    // Lưu thông báo trong phiên để hiển thị ở trang tiếp theo.
                    req.getSession().setAttribute("kmFlashMsg", "Đã chuyển trạng thái mã [" + km.getMaCode() + "] sang: " + nextStatus);
                    req.getSession().setAttribute("kmFlashType", "success");
                }
            // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
            } catch (Exception e) {
                // Lưu thông báo trong phiên để hiển thị ở trang tiếp theo.
                req.getSession().setAttribute("kmFlashMsg", "Lỗi khi đổi trạng thái!");
                req.getSession().setAttribute("kmFlashType", "error");
            }
            // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
            resp.sendRedirect(req.getContextPath() + "/quan-ly-khuyen-mai");
            return;
        }

        // Đọc mã bản ghi từ yêu cầu.
        String id = trimOrNull(req.getParameter("maKM"));
        // Hỗ trợ biểu mẫu của phiên bản cũ còn đang mở trên trình duyệt.
        boolean legacySave = "save".equalsIgnoreCase(action);
        boolean isEdit = "update".equalsIgnoreCase(action) || (legacySave && id != null);
        // Chọn nhánh xử lý theo thao tác yêu cầu.
        if (!isEdit && !"add".equalsIgnoreCase(action) && !legacySave) {
            // Trả mã HTTP lỗi và dừng thao tác hiện tại.
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        // Khởi tạo voucher để xử lý dữ liệu.
        KhuyenMai km = isEdit ? timVoucher(id) : new KhuyenMai();
        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (km == null) {
            // Trả mã HTTP lỗi và dừng thao tác hiện tại.
            resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Không tìm thấy voucher.");
            return;
        }
        String view = isEdit ? EDIT_VIEW : ADD_VIEW;
        // Đọc tên chương trình từ yêu cầu.
        String tenKM = trimOrNull(req.getParameter("tenKM"));
        // Đọc mã voucher từ yêu cầu.
        String maCode = trimOrNull(req.getParameter("maCode"));

        // Gán tên chương trình cho bản ghi đang xử lý.
        km.setTenKM(tenKM);
        // Gán mã voucher cho bản ghi đang xử lý.
        km.setMaCode(maCode == null ? null : maCode.toUpperCase(Locale.ROOT));
        // Gán phần trăm giảm cho bản ghi đang xử lý.
        km.setPhanTramGiam(parseBigDecimal(req.getParameter("phanTramGiam"), BigDecimal.ZERO));
        // Gán mức giảm tối đa cho bản ghi đang xử lý.
        km.setSoTienGiamToiDa(parseBigDecimal(req.getParameter("soTienGiamToiDa"), BigDecimal.ZERO));
        // Gán giá trị đơn tối thiểu cho bản ghi đang xử lý.
        km.setDonToiThieu(parseBigDecimal(req.getParameter("donToiThieu"), BigDecimal.ZERO));

        // Gán giờ chiếu bắt đầu cho bản ghi đang xử lý.
        km.setGioChieuTu(parseTime(req.getParameter("gioChieuTu")));
        // Gán giờ chiếu kết thúc cho bản ghi đang xử lý.
        km.setGioChieuDen(parseTime(req.getParameter("gioChieuDen")));

        String[] thuArr = req.getParameterValues("thuTrongTuan");
        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (thuArr == null || thuArr.length == 0 || thuArr.length == 7) {
            // Gán ngày trong tuần cho bản ghi đang xử lý.
            km.setThuTrongTuan("ALL");
        } else {
            km.setThuTrongTuan(String.join(",", thuArr));
        }

        // Gán tuổi tối thiểu cho bản ghi đang xử lý.
        km.setTuoiToiThieu(parseIntOrNull(req.getParameter("tuoiToiThieu")));
        // Gán tuổi tối đa cho bản ghi đang xử lý.
        km.setTuoiToiDa(parseIntOrNull(req.getParameter("tuoiToiDa")));

        Integer soVe = parseIntOrNull(req.getParameter("soVeToiThieu"));
        // Gán số vé tối thiểu cho bản ghi đang xử lý.
        km.setSoVeToiThieu(soVe != null && soVe > 0 ? soVe : 1);

        LocalDate bd = parseDate(req.getParameter("ngayBatDau"));
        LocalDate kt = parseDate(req.getParameter("ngayKetThuc"));
        // Gán ngày bắt đầu cho bản ghi đang xử lý.
        km.setNgayBatDau(bd != null ? bd.atStartOfDay() : null);
        // Gán ngày kết thúc cho bản ghi đang xử lý.
        km.setNgayKetThuc(kt != null ? kt.atTime(23, 59, 59) : null);

        // Đọc trạng thái từ yêu cầu.
        String trangThai = trimOrNull(req.getParameter("trangThai"));
        // Gán trạng thái cho bản ghi đang xử lý.
        km.setTrangThai(trangThai != null ? trangThai : "Đang áp dụng");

        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (tenKM == null || maCode == null) {
            // Hiển thị biểu mẫu voucher tương ứng với kết quả xử lý.
            hienThiForm(req, resp, km, view, "Vui lòng nhập tên chương trình và mã voucher.");
            return;
        }

        KhuyenMai codeOwner = khuyenMaiRepo.getByCode(km.getMaCode());
        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (codeOwner != null && !codeOwner.getMaKM().equals(km.getMaKM())) {
            // Hiển thị biểu mẫu voucher tương ứng với kết quả xử lý.
            hienThiForm(req, resp, km, view, "Mã voucher " + km.getMaCode() + " đã tồn tại.");
            return;
        }

        // Lưu thời điểm hiện tại để dùng ở các bước sau.
        LocalDateTime now = LocalDateTime.now();
        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (km.getNgayBatDau() == null) km.setNgayBatDau(now);
        if (km.getNgayKetThuc() == null) km.setNgayKetThuc(now.plusMonths(1));

        // Bổ sung mục vào tập kết quả đang xây dựng.
        boolean ok = isEdit ? khuyenMaiRepo.update(km) : khuyenMaiRepo.add(km);
        // Kiểm tra điều kiện về kết quả thao tác.
        if (!ok) {
            // Hiển thị biểu mẫu voucher tương ứng với kết quả xử lý.
            hienThiForm(req, resp, km, view, "Không thể lưu voucher. Vui lòng thử lại.");
            return;
        }
        // Lưu thông báo trong phiên để hiển thị ở trang tiếp theo.
        req.getSession().setAttribute("kmFlashMsg", isEdit ? "Đã cập nhật voucher." : "Đã tạo voucher.");
        req.getSession().setAttribute("kmFlashType", "success");
        // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
        resp.sendRedirect(req.getContextPath() + LIST_URL);
    }

    // Đọc mã nội bộ và tìm voucher tương ứng.
    private KhuyenMai timVoucher(String id) {
        // Tính hoặc chuyển đổi mã từ dữ liệu đầu vào.
        Integer ma = parseIntOrNull(id);
        return ma == null ? null : khuyenMaiRepo.getById(ma);
    }

    // Chuyển dữ liệu voucher và lỗi sang đúng trang thêm hoặc sửa.
    private void hienThiForm(HttpServletRequest req, HttpServletResponse resp,
                             KhuyenMai voucher, String view, String error) throws ServletException, IOException {
        // Đưa voucher vào dữ liệu hiển thị.
        req.setAttribute("voucher", voucher);
        // Đưa lỗi của biểu mẫu vào dữ liệu hiển thị.
        req.setAttribute("formError", error);
        // Chuyển nội dung yêu cầu sang JSP để hiển thị.
        req.getRequestDispatcher(view).forward(req, resp);
    }

    // So khớp từ khóa mà không phân biệt hoa thường.
    private boolean containsIgnoreCase(String value, String search) {
        return value != null && value.toLowerCase(Locale.ROOT).contains(search);
    }

    // Cắt khoảng trắng và chuyển chuỗi rỗng thành null.
    private String trimOrNull(String s) {
        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (s == null || s.trim().isEmpty()) return null;
        return s.trim();
    }

    // Đọc số tiền hoặc phần trăm với giá trị mặc định khi thiếu.
    private BigDecimal parseBigDecimal(String s, BigDecimal def) {
        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (s == null || s.trim().isEmpty()) return def;
        try {
            // Tạo đối tượng kết quả để chuyển sang bước tiếp theo.
            return new BigDecimal(s.replaceAll("[^0-9.]", ""));
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            return def;
        }
    }

    // Chuyển chuỗi sang số nguyên nếu hợp lệ.
    private Integer parseIntOrNull(String s) {
        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (s == null || s.trim().isEmpty()) return null;
        try {
            return Integer.parseInt(s.trim());
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            // Trả null để báo không có kết quả hợp lệ.
            return null;
        }
    }

    // Đọc giờ từ biểu mẫu hoặc trả rỗng nếu sai định dạng.
    private LocalTime parseTime(String s) {
        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (s == null || s.trim().isEmpty()) return null;
        try {
            return LocalTime.parse(s.trim());
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            // Trả null để báo không có kết quả hợp lệ.
            return null;
        }
    }

    // Đọc ngày từ biểu mẫu hoặc trả rỗng nếu sai định dạng.
    private LocalDate parseDate(String s) {
        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (s == null || s.trim().isEmpty()) return null;
        try {
            return LocalDate.parse(s.trim());
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            // Trả null để báo không có kết quả hợp lệ.
            return null;
        }
    }
}
