// Khai báo gói chứa phần xử lý khách hàng.
package controller;

import entity.KhachHang;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import repository.KhachHangRepository;

import java.io.IOException;
import java.util.List;

// Đăng ký các đường dẫn dẫn đến servlet khách hàng.
@WebServlet(name = "KhachHangServlet", urlPatterns = {
        "/khach-hang",
        "/khach-hang/",
        "/khach-hang/view",
        "/khach-hang/detail",
        "/khach-hang/add",
        "/khach-hang/update"
})
public class KhachHangServlet extends HttpServlet {

    // Khởi tạo lớp truy cập dữ liệu mà phần xử lý này sử dụng.
    private final KhachHangRepository repo = new KhachHangRepository();
    // Lưu đường dẫn trang JSP dùng để trả kết quả.
    private static final String VIEW = "/khach-hang/view.jsp";
    private static final int PAGE_SIZE = 5;

    // Tải danh sách khách hàng (có tìm kiếm + phân trang) và hiển thị thông báo kết quả.
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        // Đọc dữ liệu biểu mẫu theo UTF-8.
        req.setCharacterEncoding("UTF-8");
        // Đặt bảng mã UTF-8 cho dữ liệu trả về.
        resp.setCharacterEncoding("UTF-8");

        loadData(req);

        // Dịch mã msg từ URL sang thông báo người dùng thân thiện.
        String msg = req.getParameter("msg");
        // Kiểm tra điều kiện về mã thông báo.
        if ("add_ok".equals(msg)) {
            // Đưa thông báo thành công vào dữ liệu hiển thị.
            req.setAttribute("successMsg", "Thêm mới khách hàng thành công!");
        // Kiểm tra điều kiện về mã thông báo.
        } else if ("update_ok".equals(msg)) {
            // Đưa thông báo thành công vào dữ liệu hiển thị.
            req.setAttribute("successMsg", "Cập nhật thông tin khách hàng thành công!");
        // Kiểm tra điều kiện về thông báo lỗi và mã thông báo.
        } else if ("error".equals(msg)) {
            // Đưa thông báo lỗi vào dữ liệu hiển thị.
            req.setAttribute("errorMsg", "Có lỗi xảy ra trong quá trình xử lý!");
        }

        // Chuyển nội dung yêu cầu sang JSP để hiển thị.
        req.getRequestDispatcher(VIEW).forward(req, resp);
    }

    // Phân phối POST tới hàm xử lý tương ứng (thêm mới hoặc cập nhật khách hàng).
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        // Đọc dữ liệu biểu mẫu theo UTF-8.
        req.setCharacterEncoding("UTF-8");
        // Đặt bảng mã UTF-8 cho dữ liệu trả về.
        resp.setCharacterEncoding("UTF-8");

        // Lưu đường dẫn yêu cầu để dùng ở các bước sau.
        String path = req.getServletPath();
        // Điều hướng theo đường dẫn yêu cầu.
        if (path.equals("/khach-hang/add")) {
            handleAdd(req, resp);
        } else if (path.equals("/khach-hang/update")) {
            handleUpdate(req, resp);
        } else {
            // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
            resp.sendRedirect(req.getContextPath() + "/khach-hang/view");
        }
    }

    // ==================== XỬ LÝ THÊM MỚI KHÁCH HÀNG ====================

    // Validate thông tin và kiểm tra trùng trước khi thêm khách hàng mới.
    private void handleAdd(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        // Đọc mã khách hàng từ yêu cầu.
        String maKH = getParam(req, "maKH").toUpperCase();
        // Đọc họ tên từ yêu cầu.
        String hoTen = getParam(req, "hoTen");
        // Đọc số điện thoại từ yêu cầu.
        String sdt = getParam(req, "sdt");
        // Đọc giới tính từ yêu cầu.
        String gioiTinh = getParam(req, "gioiTinh");
        // Lưu thông báo lỗi để dùng ở các bước sau.
        String error = null;

        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (maKH.isEmpty() || hoTen.isEmpty() || sdt.isEmpty() || gioiTinh.isEmpty()) {
            error = "Vui lòng nhập đầy đủ Mã KH, Họ tên, Số điện thoại và Giới tính!";
        // Kiểm tra số điện thoại đúng định dạng.
        } else if (!sdt.matches("^0[0-9]{9,10}$")) {
            error = "Số điện thoại không hợp lệ! Vui lòng nhập từ 10-11 chữ số bắt đầu bằng số 0.";
        }

        // Chặn trùng mã khách hàng.
        if (error == null && repo.getById(maKH) != null) {
            error = "Mã khách hàng [" + maKH + "] đã tồn tại trên hệ thống!";
        }

        // Chặn trùng số điện thoại.
        if (error == null && repo.existsBySdt(sdt, null)) {
            error = "Số điện thoại [" + sdt + "] đã được đăng ký bởi khách hàng khác!";
        }

        // Khởi tạo khách hàng mới với 0 điểm tích lũy.
        KhachHang kh = new KhachHang(maKH, hoTen, sdt, 0, gioiTinh);

        // Xử lý dữ liệu không hợp lệ và trả lại biểu mẫu.
        if (error != null) {
            forwardWithError(req, resp, kh, "add", error);
            return;
        }

        // Lưu bản ghi mới và nhận kết quả.
        boolean ok = repo.add(kh);
        // Kiểm tra điều kiện về kết quả thao tác.
        if (!ok) {
            forwardWithError(req, resp, kh, "add", "Thêm khách hàng thất bại! Vui lòng kiểm tra lại kết nối CSDL.");
            return;
        }

        // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
        resp.sendRedirect(req.getContextPath() + "/khach-hang/view?msg=add_ok");
    }

    // ==================== XỬ LÝ CẬP NHẬT KHÁCH HÀNG ====================

    // Validate thông tin liên hệ trước khi cập nhật khách hàng.
    private void handleUpdate(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        // Đọc mã khách hàng từ yêu cầu.
        String maKH = getParam(req, "maKH").toUpperCase();
        // Đọc họ tên từ yêu cầu.
        String hoTen = getParam(req, "hoTen");
        // Đọc số điện thoại từ yêu cầu.
        String sdt = getParam(req, "sdt");
        // Đọc giới tính từ yêu cầu.
        String gioiTinh = getParam(req, "gioiTinh");
        // Lưu thông báo lỗi để dùng ở các bước sau.
        String error = null;

        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (maKH.isEmpty() || hoTen.isEmpty() || sdt.isEmpty() || gioiTinh.isEmpty()) {
            error = "Vui lòng nhập đầy đủ Họ tên, Số điện thoại và Giới tính!";
        // Kiểm tra số điện thoại đúng định dạng.
        } else if (!sdt.matches("^0[0-9]{9,10}$")) {
            error = "Số điện thoại không hợp lệ! Vui lòng nhập từ 10-11 chữ số bắt đầu bằng số 0.";
        }

        // Tra cứu bản ghi hiện tại từ cơ sở dữ liệu.
        KhachHang hienTai = maKH.isEmpty() ? null : repo.getById(maKH);
        // Chỉ kiểm tra tiếp nếu chưa có lỗi trước đó.
        if (error == null && hienTai == null) {
            error = "Khách hàng không tồn tại!";
        }

        // Chặn trùng số điện thoại với khách hàng khác (loại trừ chính khách hàng đang sửa).
        if (error == null && repo.existsBySdt(sdt, maKH)) {
            error = "Số điện thoại [" + sdt + "] đã thuộc về một khách hàng khác!";
        }

        // Giữ số điểm hiện có để hiển thị nếu biểu mẫu sửa bị lỗi.
        KhachHang kh = new KhachHang(maKH, hoTen, sdt, hienTai == null ? 0 : hienTai.getDiemTichLuy(), gioiTinh);

        // Xử lý dữ liệu không hợp lệ và trả lại biểu mẫu.
        if (error != null) {
            forwardWithError(req, resp, kh, "update", error);
            return;
        }

        // Tra cứu kết quả thao tác từ cơ sở dữ liệu.
        boolean ok = repo.update(kh);
        // Kiểm tra điều kiện về kết quả thao tác.
        if (!ok) {
            forwardWithError(req, resp, kh, "update", "Cập nhật thất bại! Vui lòng thử lại.");
            return;
        }

        // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
        resp.sendRedirect(req.getContextPath() + "/khach-hang/view?msg=update_ok");
    }

    // ==================== HÀM HỖ TRỢ ====================

    // Tính phân trang, tìm kiếm theo keyword và nạp dữ liệu danh sách vào request.
    private void loadData(HttpServletRequest req) {
        // Đọc từ khóa tìm kiếm từ yêu cầu.
        String keyword = getParam(req, "keyword");

        // Lưu số trang để dùng ở các bước sau.
        int page = 1;
        // Đọc số trang từ yêu cầu từ yêu cầu.
        String pageParam = req.getParameter("page");
        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (pageParam != null && !pageParam.trim().isEmpty()) {
            try {
                page = Integer.parseInt(pageParam.trim());
            // Xử lý giá trị nhập không thể chuyển sang số.
            } catch (NumberFormatException e) {
                page = 1;
            }
        }

        // Tra cứu tổng số bản ghi từ cơ sở dữ liệu.
        int totalItems = repo.countSearch(keyword);
        // Tính hoặc chuyển đổi tổng số trang từ dữ liệu đầu vào.
        int totalPages = (int) Math.ceil((double) totalItems / PAGE_SIZE);
        // Kiểm tra điều kiện về tổng số trang.
        if (totalPages <= 0) totalPages = 1;
        // Kiểm tra điều kiện về số trang.
        if (page < 1) page = 1;
        // Kiểm tra điều kiện về số trang và tổng số trang.
        if (page > totalPages) page = totalPages;

        // Tra cứu danh sách kết quả từ cơ sở dữ liệu.
        List<KhachHang> list = repo.search(keyword, page, PAGE_SIZE);

        // Đưa danh sách khách hàng vào dữ liệu hiển thị.
        req.setAttribute("listKhachHang", list);
        // Đưa trang hiện tại vào dữ liệu hiển thị.
        req.setAttribute("currentPage", page);
        // Đưa tổng số trang vào dữ liệu hiển thị.
        req.setAttribute("totalPages", totalPages);
        // Đưa tổng số bản ghi vào dữ liệu hiển thị.
        req.setAttribute("totalItems", totalItems);
        // Truyền giá trị totalAll cho JSP.
        req.setAttribute("totalAll", repo.count());
        // Đưa từ khóa tìm kiếm vào dữ liệu hiển thị.
        req.setAttribute("keyword", keyword);
    }

    // Đọc tham số request, trả về chuỗi rỗng nếu null, cắt khoảng trắng hai đầu.
    private String getParam(HttpServletRequest req, String name) {
        String v = req.getParameter(name);
        return v != null ? v.trim() : "";
    }

    // Forward về JSP kèm thông báo lỗi và mở lại modal tương ứng.
    private void forwardWithError(HttpServletRequest req, HttpServletResponse resp,
                                  KhachHang kh, String openModal, String error)
            throws ServletException, IOException {
        // Đưa khách hàng vào dữ liệu hiển thị.
        req.setAttribute("kh", kh);
        // Đưa hộp thoại cần mở vào dữ liệu hiển thị.
        req.setAttribute("openModal", openModal);
        // Đưa thông báo lỗi vào dữ liệu hiển thị.
        req.setAttribute("error", error);
        loadData(req);
        // Chuyển nội dung yêu cầu sang JSP để hiển thị.
        req.getRequestDispatcher(VIEW).forward(req, resp);
    }
}
