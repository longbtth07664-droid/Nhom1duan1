// Khai báo gói chứa phần xử lý phòng chiếu.
package controller;

import entity.DinhDang;
import entity.LoaiPhong;
import entity.PhongChieu;
import util.DinhDangPhongChieu;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import repository.DinhDangRepository;
import repository.GheRepository;
import repository.LoaiPhongRepository;
import repository.PhongChieuRepository;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.LinkedHashSet;
import java.util.Set;
import java.util.Map;
import java.util.stream.Collectors;

// Đăng ký các đường dẫn dẫn đến servlet phòng chiếu.
@WebServlet(name = "PhongChieuServlet", urlPatterns = {
        "/phong-chieu/view",
        "/phong-chieu/detail",
        "/phong-chieu/view-update",
        "/phong-chieu/add",
        "/phong-chieu/update",
        "/phong-chieu/loai-phong-add",
        "/phong-chieu/loai-phong-update",
        "/phong-chieu/loai-phong-delete"
})
public class PhongChieuServlet extends HttpServlet {

    // Khởi tạo lớp truy cập dữ liệu mà phần xử lý này sử dụng.
    private final PhongChieuRepository repo = new PhongChieuRepository();
    private final LoaiPhongRepository loaiPhongRepo = new LoaiPhongRepository();
    private final DinhDangRepository dinhDangRepo = new DinhDangRepository();
    // Khởi tạo lớp truy cập dữ liệu mà phần xử lý này sử dụng.
    private final GheRepository gheRepo = new GheRepository();

    // Lưu đường dẫn trang JSP dùng để trả kết quả.
    private static final String VIEW = "/Phong-Chieu/view.jsp";
    private static final String VIEW_UPDATE = "/Phong-Chieu/view-update.jsp";

    // Điều hướng GET: xem danh sách, xem chi tiết, mở form sửa, hoặc xóa loại phòng.
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Lưu đường dẫn yêu cầu để dùng ở các bước sau.
        String path = request.getServletPath();

        // Điều hướng theo đường dẫn yêu cầu.
        if (path.equals("/phong-chieu/loai-phong-delete")) {
            handleDeleteLoaiPhong(request, response);
            return;
        }

        // Điều hướng theo đường dẫn yêu cầu.
        if (path.equals("/phong-chieu/view")) {
            // Hiển thị danh sách phòng chiếu có phân trang (5 phòng / trang).
            loadDataPaging(request);
            // Chuyển nội dung yêu cầu sang JSP để hiển thị.
            request.getRequestDispatcher(VIEW).forward(request, response);

        // Điều hướng theo đường dẫn yêu cầu.
        } else if (path.equals("/phong-chieu/detail")) {
            // Tải chi tiết một phòng và mở modal xem chi tiết.
            String maPhong = getParameter(request, "id");
            // Tra cứu phòng chiếu từ cơ sở dữ liệu.
            PhongChieu pc = repo.getById(maPhong);

            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (pc == null) {
                // Trả mã HTTP lỗi và dừng thao tác hiện tại.
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Không tìm thấy phòng chiếu!");
                return;
            }

            // Đưa phòng chiếu vào dữ liệu hiển thị.
            request.setAttribute("pc", pc);
            // Đưa hộp thoại cần mở vào dữ liệu hiển thị.
            request.setAttribute("openModal", "detail");
            loadDataPaging(request);
            // Chuyển nội dung yêu cầu sang JSP để hiển thị.
            request.getRequestDispatcher(VIEW).forward(request, response);

        // Điều hướng theo đường dẫn yêu cầu.
        } else if (path.equals("/phong-chieu/view-update")) {
            // Tải dữ liệu phòng và chuyển sang form sửa.
            String maPhong = getParameter(request, "id");
            // Tra cứu phòng chiếu từ cơ sở dữ liệu.
            PhongChieu pc = repo.getById(maPhong);

            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (pc == null) {
                // Trả mã HTTP lỗi và dừng thao tác hiện tại.
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Không tìm thấy phòng chiếu cần cập nhật!");
                return;
            }

            // Đưa phòng chiếu vào dữ liệu hiển thị.
            request.setAttribute("pc", pc);
            // Đưa số chỗ tối thiểu vào dữ liệu hiển thị.
            request.setAttribute("minSeats", gheRepo.countTotalChoNgoiByPhong(pc.getMaPhong()));
            loadDataPaging(request);
            // Chuyển nội dung yêu cầu sang JSP để hiển thị.
            request.getRequestDispatcher(VIEW_UPDATE).forward(request, response);

        } else {
            // Trả mã HTTP lỗi và dừng thao tác hiện tại.
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    // Phân phối POST tới hàm xử lý tương ứng (thêm/sửa phòng, thêm/sửa loại phòng).
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Đọc dữ liệu biểu mẫu theo UTF-8.
        request.setCharacterEncoding("UTF-8");
        // Lưu đường dẫn yêu cầu để dùng ở các bước sau.
        String path = request.getServletPath();

        // Điều hướng theo đường dẫn yêu cầu.
        if (path.equals("/phong-chieu/add")) {
            handleAdd(request, response);
        } else if (path.equals("/phong-chieu/update")) {
            handleUpdate(request, response);
        // Điều hướng theo đường dẫn yêu cầu.
        } else if (path.equals("/phong-chieu/loai-phong-add")) {
            handleAddLoaiPhong(request, response);
        } else if (path.equals("/phong-chieu/loai-phong-update")) {
            handleUpdateLoaiPhong(request, response);
        } else {
            // Trả mã HTTP lỗi và dừng thao tác hiện tại.
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    // ==================== QUẢN LÝ LOẠI PHÒNG ====================

    // Kiểm tra loại phòng không còn được dùng bởi phòng nào, rồi xóa.
    private void handleDeleteLoaiPhong(HttpServletRequest request, HttpServletResponse response) throws IOException {
        // Đọc mã bản ghi từ yêu cầu.
        String id = getParameter(request, "id");
        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (id.isEmpty()) {
            // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
            response.sendRedirect(request.getContextPath() + "/phong-chieu/view?openModal=loaiPhong&lpMsg=error");
            return;
        }

        // Kiểm tra điều kiện về mã bản ghi.
        if (loaiPhongRepo.isLoaiPhongUsed(id)) {
            // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
            response.sendRedirect(request.getContextPath() + "/phong-chieu/view?openModal=loaiPhong&lpMsg=in_use");
            return;
        }

        // Tra cứu kết quả thao tác từ cơ sở dữ liệu.
        boolean ok = loaiPhongRepo.delete(id);
        // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
        response.sendRedirect(request.getContextPath() + "/phong-chieu/view?openModal=loaiPhong&lpMsg=" + (ok ? "delete_ok" : "error"));
    }

    // Validate mã và tên, kiểm tra trùng mã, rồi thêm mới loại phòng chiếu.
    private void handleAddLoaiPhong(HttpServletRequest request, HttpServletResponse response) throws IOException {
        // Đọc mã từ yêu cầu.
        String ma = getParameter(request, "maLoaiPhong");
        // Đọc tên từ yêu cầu.
        String ten = getParameter(request, "tenLoaiPhong");

        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (ma.isEmpty() || ten.isEmpty()) {
            // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
            response.sendRedirect(request.getContextPath() + "/phong-chieu/view?openModal=loaiPhong&lpMsg=empty");
            return;
        }

        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (loaiPhongRepo.getOne(ma) != null) {
            // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
            response.sendRedirect(request.getContextPath() + "/phong-chieu/view?openModal=loaiPhong&lpMsg=duplicate");
            return;
        }

        // Kiểm tra các định dạng gửi từ form loại phòng.
        List<Integer> dinhDangIds = docDinhDangLoaiPhong(request, ma);
        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (dinhDangIds.isEmpty()) {
            // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
            response.sendRedirect(request.getContextPath() + "/phong-chieu/view?openModal=loaiPhong&lpMsg=invalid_format");
            return;
        }

        // Bổ sung mục vào tập kết quả đang xây dựng.
        boolean ok = loaiPhongRepo.add(new LoaiPhong(ma, ten), dinhDangIds);
        // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
        response.sendRedirect(request.getContextPath() + "/phong-chieu/view?openModal=loaiPhong&lpMsg=" + (ok ? "add_ok" : "error"));
    }

    // Validate mã và tên, rồi lưu thay đổi tên loại phòng chiếu.
    private void handleUpdateLoaiPhong(HttpServletRequest request, HttpServletResponse response) throws IOException {
        // Đọc mã từ yêu cầu.
        String ma = getParameter(request, "maLoaiPhong");
        // Đọc tên từ yêu cầu.
        String ten = getParameter(request, "tenLoaiPhong");

        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (ma.isEmpty() || ten.isEmpty()) {
            // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
            response.sendRedirect(request.getContextPath() + "/phong-chieu/view?openModal=loaiPhong&lpMsg=empty");
            return;
        }

        // Kiểm tra các định dạng gửi từ form loại phòng.
        List<Integer> dinhDangIds = docDinhDangLoaiPhong(request, ma);
        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (dinhDangIds.isEmpty()) {
            // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
            response.sendRedirect(request.getContextPath() + "/phong-chieu/view?openModal=loaiPhong&lpMsg=invalid_format");
            return;
        }

        // Khởi tạo kết quả thao tác để xử lý dữ liệu.
        boolean ok = loaiPhongRepo.update(new LoaiPhong(ma, ten), dinhDangIds);
        // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
        response.sendRedirect(request.getContextPath() + "/phong-chieu/view?openModal=loaiPhong&lpMsg=" + (ok ? "update_ok" : "error"));
    }

    // ==================== QUẢN LÝ PHÒNG CHIẾU ====================

    // Validate đầu vào, kiểm tra trùng tên phòng, rồi thêm mới phòng chiếu.
    private void handleAdd(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Đọc tên phòng từ yêu cầu.
        String tenPhong = getParameter(request, "tenPhong");
        // Đọc loại phòng từ yêu cầu.
        String loaiPhong = getParameter(request, "loaiPhong");
        String sucChuaStr = getParameter(request, "sucChua");

        // Lưu sức chứa để dùng ở các bước sau.
        Integer sucChua = null;
        // Lưu thông báo lỗi để dùng ở các bước sau.
        String error = null;

        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (tenPhong.isEmpty() || loaiPhong.isEmpty() || sucChuaStr.isEmpty()) {
            error = "Vui lòng nhập đầy đủ tất cả các trường bắt buộc!";
        }

        // Parse và kiểm tra sức chứa phải là số nguyên dương.
        if (error == null) {
            try {
                sucChua = Integer.parseInt(sucChuaStr);
                // Đối chiếu sức chứa với số chỗ hiện có.
                if (sucChua <= 0) error = "Sức chứa phải là số nguyên lớn hơn 0!";
            // Xử lý giá trị nhập không thể chuyển sang số.
            } catch (NumberFormatException e) {
                error = "Sức chứa phải là một số nguyên hợp lệ!";
            }
        }

        // Chặn trùng tên phòng trong toàn hệ thống.
        if (error == null && repo.existsByTenPhong(tenPhong, null)) {
            error = "Tên phòng chiếu [" + tenPhong + "] đã tồn tại!";
        }

        // Khởi tạo phòng chiếu để xử lý dữ liệu.
        PhongChieu pc = new PhongChieu(tenPhong, loaiPhong, sucChua);
        // Kiểm tra loại phòng có trong danh mục trước khi lưu.
        if (error == null && !ganLoaiPhong(pc, loaiPhong)) {
            error = "Loại phòng chiếu không tồn tại. Vui lòng chọn trong danh mục.";
        }

        // Lưu danh sách mã định dạng để dùng ở các bước sau.
        List<Integer> dinhDangIds = Collections.emptyList();
        // Chỉ kiểm tra tiếp nếu chưa có lỗi trước đó.
        if (error == null) {
            // Lấy danh sách định dạng do loại phòng quy định.
            dinhDangIds = dinhDangCuaLoaiPhong(pc.getMaLoaiPhong());
            // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
            if (dinhDangIds.isEmpty()) {
                error = "Danh mục chưa có định dạng trình chiếu phù hợp với loại phòng đã chọn.";
            }
        }

        // Xử lý dữ liệu không hợp lệ và trả lại biểu mẫu.
        if (error != null) {
            forwardToView(request, response, pc, "add", error);
            return;
        }

        // Lưu bản ghi mới và nhận kết quả.
        boolean result = repo.add(pc, dinhDangIds);
        // Kiểm tra kết quả trước khi sang bước tiếp theo.
        if (!result) {
            forwardToView(request, response, pc, "add", "Thêm phòng chiếu thất bại! Vui lòng kiểm tra kết nối cơ sở dữ liệu.");
            return;
        }

        // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
        response.sendRedirect(request.getContextPath() + "/phong-chieu/view");
    }

    // Validate đầu vào, kiểm tra tồn tại và trùng tên, rồi lưu thay đổi phòng chiếu.
    private void handleUpdate(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String maPhongStr = getParameter(request, "maPhong");
        // Đọc tên phòng từ yêu cầu.
        String tenPhong = getParameter(request, "tenPhong");
        // Đọc loại phòng từ yêu cầu.
        String loaiPhong = getParameter(request, "loaiPhong");
        String sucChuaStr = getParameter(request, "sucChua");

        // Lưu mã phòng để dùng ở các bước sau.
        Integer maPhong = null;
        // Lưu sức chứa để dùng ở các bước sau.
        Integer sucChua = null;
        // Lưu thông báo lỗi để dùng ở các bước sau.
        String error = null;

        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (maPhongStr.isEmpty() || tenPhong.isEmpty() || loaiPhong.isEmpty() || sucChuaStr.isEmpty()) {
            error = "Vui lòng nhập đầy đủ tất cả các trường bắt buộc!";
        }

        // Parse mã phòng.
        if (error == null) {
            try {
                maPhong = Integer.parseInt(maPhongStr);
            // Xử lý giá trị nhập không thể chuyển sang số.
            } catch (NumberFormatException e) {
                error = "Mã phòng không hợp lệ!";
            }
        }

        // Parse và kiểm tra sức chứa phải là số nguyên dương.
        if (error == null) {
            try {
                sucChua = Integer.parseInt(sucChuaStr);
                // Đối chiếu sức chứa với số chỗ hiện có.
                if (sucChua <= 0) error = "Sức chứa phải là số nguyên lớn hơn 0!";
            // Xử lý giá trị nhập không thể chuyển sang số.
            } catch (NumberFormatException e) {
                error = "Sức chứa phải là một số nguyên hợp lệ!";
            }
        }

        // Kiểm tra phòng chiếu còn tồn tại trong CSDL.
        if (error == null && repo.getById(maPhong) == null) {
            error = "Phòng chiếu không tồn tại hoặc đã bị xóa!";
        }

        // Chặn trùng tên phòng (loại trừ chính phòng đang sửa).
        if (error == null && repo.existsByTenPhong(tenPhong, maPhong)) {
            error = "Tên phòng chiếu [" + tenPhong + "] đã tồn tại!";
        }

        // Kiểm tra không cho phép giảm sức chứa nhỏ hơn tổng số chỗ ngồi hiện có của phòng
        if (error == null) {
            int currentSeatsCount = gheRepo.countTotalChoNgoiByPhong(maPhong);
            // Đối chiếu sức chứa với số chỗ hiện có.
            if (sucChua < currentSeatsCount) {
                error = "Không thể giảm sức chứa xuống " + sucChua + " chỗ vì phòng hiện đang có " 
                        + currentSeatsCount + " chỗ ngồi (ghế)! Vui lòng xóa bớt ghế trước khi giảm sức chứa.";
            }
        }

        // Khởi tạo phòng chiếu để xử lý dữ liệu.
        PhongChieu pc = new PhongChieu(maPhong, tenPhong, loaiPhong, sucChua);
        // Kiểm tra loại phòng có trong danh mục trước khi lưu.
        if (error == null && !ganLoaiPhong(pc, loaiPhong)) {
            error = "Loại phòng chiếu không tồn tại. Vui lòng chọn trong danh mục.";
        }

        // Lưu danh sách mã định dạng để dùng ở các bước sau.
        List<Integer> dinhDangIds = Collections.emptyList();
        // Chỉ kiểm tra tiếp nếu chưa có lỗi trước đó.
        if (error == null) {
            // Lấy danh sách định dạng do loại phòng quy định.
            dinhDangIds = dinhDangCuaLoaiPhong(pc.getMaLoaiPhong());
            // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
            if (dinhDangIds.isEmpty()) {
                error = "Danh mục chưa có định dạng trình chiếu phù hợp với loại phòng đã chọn.";
            }
        }

        // Xử lý dữ liệu không hợp lệ và trả lại biểu mẫu.
        if (error != null) {
            forwardToView(request, response, pc, "update", error);
            return;
        }

        // Tra cứu kết quả xử lý từ cơ sở dữ liệu.
        boolean result = repo.update(pc, dinhDangIds);
        // Kiểm tra kết quả trước khi sang bước tiếp theo.
        if (!result) {
            forwardToView(request, response, pc, "update", "Cập nhật phòng chiếu thất bại! Vui lòng kiểm tra cơ sở dữ liệu.");
            return;
        }

        // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
        response.sendRedirect(request.getContextPath() + "/phong-chieu/view");
    }

    // ==================== HÀM HỖ TRỢ ====================

    private boolean ganLoaiPhong(PhongChieu phong, String maLoaiPhong) {
        // Tra cứu loại đang xét từ cơ sở dữ liệu.
        LoaiPhong loai = loaiPhongRepo.getOne(maLoaiPhong);
        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (loai == null) return false;

        // Lưu mã để dùng ở các bước sau.
        String ma = loai.getMaLoaiPhong();
        // Gán mã loại phòng cho bản ghi đang xử lý.
        phong.setMaLoaiPhong(ma);
        // Giữ quy ước cũ cho các màn hình ghế và suất chiếu.
        switch (ma) {
            // Áp dụng quy tắc cho mã đang xét.
            case "STANDARD": phong.setLoaiPhong("2D"); break;
            case "3D_ROOM": phong.setLoaiPhong("3D"); break;
            default: phong.setLoaiPhong(ma);
        }
        // Báo xử lý thành công.
        return true;
    }

    // Tính phân trang (5 phòng/trang) và nạp dữ liệu danh sách, loại phòng vào request.
    private void loadDataPaging(HttpServletRequest request) {
        // Lưu số trang để dùng ở các bước sau.
        int page = 1;
        // Lưu số bản ghi mỗi trang để dùng ở các bước sau.
        int pageSize = 5;

        // Đọc số trang từ yêu cầu từ yêu cầu.
        String pageParam = request.getParameter("page");
        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (pageParam != null && !pageParam.trim().isEmpty()) {
            try {
                page = Integer.parseInt(pageParam.trim());
            // Xử lý giá trị nhập không thể chuyển sang số.
            } catch (NumberFormatException e) {
                page = 1;
            }
        }

        List<PhongChieu> allList = repo.getAll();
        // Lưu tổng số bản ghi để dùng ở các bước sau.
        int totalItems = allList.size();

        // Tính hoặc chuyển đổi tổng số trang từ dữ liệu đầu vào.
        int totalPages = (int) Math.ceil((double) totalItems / pageSize);
        // Kiểm tra điều kiện về tổng số trang.
        if (totalPages <= 0) totalPages = 1;
        // Kiểm tra điều kiện về số trang.
        if (page < 1) page = 1;
        // Kiểm tra điều kiện về số trang và tổng số trang.
        if (page > totalPages) page = totalPages;

        // Tính hoặc chuyển đổi vị trí đầu trang từ dữ liệu đầu vào.
        int startIndex = (page - 1) * pageSize;
        // Tính hoặc chuyển đổi vị trí kết thúc trang từ dữ liệu đầu vào.
        int endIndex = Math.min(startIndex + pageSize, totalItems);

        // Lưu danh sách trên trang hiện tại để dùng ở các bước sau.
        List<PhongChieu> pagedList = startIndex < totalItems
                ? allList.subList(startIndex, endIndex)
                : Collections.emptyList();

        Map<String, List<DinhDang>> dinhDangTheoLoai = dinhDangRepo.getTheoLoaiPhong();
        // Lưu số chỗ hiện có của từng phòng để dùng ở các bước sau.
        Map<Integer, Integer> mapSeatCount = new java.util.HashMap<>();
        Map<Integer, List<DinhDang>> mapDinhDang = new java.util.HashMap<>();
        // Duyệt danh sách trên trang hiện tại để xử lý từng mục.
        for (PhongChieu p : pagedList) {
            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (p.getMaPhong() != null) {
                // Bổ sung dữ liệu vào số chỗ hiện có của từng phòng.
                mapSeatCount.put(p.getMaPhong(), gheRepo.countTotalChoNgoiByPhong(p.getMaPhong()));
                // Bổ sung dữ liệu vào định dạng hỗ trợ theo từng phòng.
                mapDinhDang.put(p.getMaPhong(), DinhDangPhongChieu.choPhong(p, dinhDangTheoLoai));
            }
        }

        // Đưa danh sách phòng chiếu vào dữ liệu hiển thị.
        request.setAttribute("listPhongChieu", pagedList);
        // Đưa số chỗ hiện có của từng phòng vào dữ liệu hiển thị.
        request.setAttribute("mapSeatCount", mapSeatCount);
        // Đưa định dạng hỗ trợ theo từng phòng vào dữ liệu hiển thị.
        request.setAttribute("mapDinhDang", mapDinhDang);
        // Đưa trang hiện tại vào dữ liệu hiển thị.
        request.setAttribute("currentPage", page);
        // Đưa tổng số trang vào dữ liệu hiển thị.
        request.setAttribute("totalPages", totalPages);
        // Đưa tổng số bản ghi vào dữ liệu hiển thị.
        request.setAttribute("totalItems", totalItems);
        // Tra cứu danh mục loại phòng từ cơ sở dữ liệu.
        List<LoaiPhong> listLoaiPhong = loaiPhongRepo.getAll();
        Map<String, LoaiPhong> loaiPhongTheoMa = new HashMap<>();
        // Duyệt danh mục loại phòng để xử lý từng mục.
        for (LoaiPhong loaiPhong : listLoaiPhong) {
            // Bổ sung mục vào tập kết quả đang xây dựng.
            loaiPhongTheoMa.put(loaiPhong.getMaLoaiPhong(), loaiPhong);
        }
        // Mã cũ của các phòng được tạo bằng dữ liệu mẫu.
        loaiPhongTheoMa.putIfAbsent("2D", loaiPhongTheoMa.get("STANDARD"));
        loaiPhongTheoMa.putIfAbsent("3D", loaiPhongTheoMa.get("3D_ROOM"));

        // Đưa danh mục loại phòng vào dữ liệu hiển thị.
        request.setAttribute("listLoaiPhong", listLoaiPhong);
        // Truyền giá trị loaiPhongTheoMa cho JSP.
        request.setAttribute("loaiPhongTheoMa", loaiPhongTheoMa);
        // Đưa định dạng theo loại phòng vào dữ liệu hiển thị.
        request.setAttribute("dinhDangTheoLoai", dinhDangTheoLoai);
        // Đưa danh mục định dạng chiếu vào dữ liệu hiển thị.
        request.setAttribute("listDinhDang", dinhDangRepo.getAll());
    }

    // Lấy các mã định dạng để phòng kế thừa từ loại phòng.
    private List<Integer> dinhDangCuaLoaiPhong(String maLoaiPhong) {
        // Trả danh sách rỗng khi không có dữ liệu phù hợp.
        return dinhDangRepo.getTheoLoaiPhong().getOrDefault(maLoaiPhong, Collections.emptyList()).stream()
                .map(DinhDang::getMaDinhDang)
                .collect(Collectors.toList());
    }

    // Đọc và kiểm tra các định dạng được chọn trong danh mục loại phòng.
    private List<Integer> docDinhDangLoaiPhong(HttpServletRequest request, String maLoaiPhong) {
        String[] giaTri = request.getParameterValues("dinhDangIds");
        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (giaTri == null) return Collections.emptyList();

        Set<Integer> ids = new LinkedHashSet<>();
        // Duyệt các mục để xây dựng kết quả.
        for (String id : giaTri) {
            // Tra cứu định dạng từ cơ sở dữ liệu.
            DinhDang dd = dinhDangRepo.getOne(id);
            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (dd == null || !DinhDangPhongChieu.hoTro(maLoaiPhong, dd.getTenDinhDang())) {
                // Trả danh sách rỗng khi không có dữ liệu phù hợp.
                return Collections.emptyList();
            }
            // Bổ sung mục vào tập kết quả đang xây dựng.
            ids.add(dd.getMaDinhDang());
        }
        // Tạo đối tượng kết quả để chuyển sang bước tiếp theo.
        return new ArrayList<>(ids);
    }

    // Đọc tham số request, trả về chuỗi rỗng nếu null, cắt khoảng trắng hai đầu.
    private String getParameter(HttpServletRequest request, String name) {
        String value = request.getParameter(name);
        return value != null ? value.trim() : "";
    }

    // Forward về JSP kèm thông báo lỗi và mở lại modal tương ứng.
    private void forwardToView(HttpServletRequest request, HttpServletResponse response,
                               PhongChieu pc, String openModal, String error)
            throws ServletException, IOException {

        // Đưa phòng chiếu vào dữ liệu hiển thị.
        request.setAttribute("pc", pc);
        // Đưa hộp thoại cần mở vào dữ liệu hiển thị.
        request.setAttribute("openModal", openModal);
        // Đưa thông báo lỗi vào dữ liệu hiển thị.
        request.setAttribute("error", error);
        loadDataPaging(request);
        // Chuyển nội dung yêu cầu sang JSP để hiển thị.
        request.getRequestDispatcher(VIEW).forward(request, response);
    }
}
