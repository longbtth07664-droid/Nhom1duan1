// Khai báo gói chứa phần xử lý ghế.
package controller;

import entity.Ghe;
import entity.LoaiGhe;
import entity.PhongChieu;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import repository.GheRepository;
import repository.LoaiGheRepository;
import repository.PhongChieuRepository;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

// Đăng ký các đường dẫn dẫn đến servlet ghế.
@WebServlet(name = "GheServlet", urlPatterns = {
        "/ghe",
        "/ghe/view",
        "/ghe/add",
        "/ghe/update",
        "/ghe/loai-ghe-add",
        "/ghe/loai-ghe-update",
        "/ghe/loai-ghe-delete"
})
public class GheServlet extends HttpServlet {

    // Khởi tạo lớp truy cập dữ liệu mà phần xử lý này sử dụng.
    private final GheRepository gheRepo = new GheRepository();
    private final PhongChieuRepository phongChieuRepo = new PhongChieuRepository();
    private final LoaiGheRepository loaiGheRepo = new LoaiGheRepository();

    // Hiển thị sơ đồ ghế của phòng chiếu được chọn, kèm thống kê theo loại ghế.
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        // Đọc dữ liệu biểu mẫu theo UTF-8.
        req.setCharacterEncoding("UTF-8");
        // Đặt bảng mã UTF-8 cho dữ liệu trả về.
        resp.setCharacterEncoding("UTF-8");

        // Lưu đường dẫn yêu cầu để dùng ở các bước sau.
        String path = req.getServletPath();
        // Điều hướng theo đường dẫn yêu cầu.
        if (path.equals("/ghe/loai-ghe-delete")) {
            handleDeleteLoaiGhe(req, resp);
            return;
        }

        List<PhongChieu> listPhong = phongChieuRepo.getAll();
        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (listPhong.isEmpty()) {
            // Truyền giá trị errorMessage cho JSP.
            req.setAttribute("errorMessage", "Chưa có phòng chiếu nào trong hệ thống! Vui lòng tạo phòng chiếu trước.");
            // Chuyển nội dung yêu cầu sang JSP để hiển thị.
            req.getRequestDispatcher("/ghe/view.jsp").forward(req, resp);
            return;
        }

        // Lấy mã phòng từ tham số URL, mặc định chọn phòng đầu tiên nếu không có.
        String maPhong = req.getParameter("maPhong");
        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (maPhong == null || maPhong.trim().isEmpty()) {
            maPhong = String.valueOf(listPhong.get(0).getMaPhong());
        } else {
            maPhong = maPhong.trim();
        }

        // Tra cứu phòng đang chọn từ cơ sở dữ liệu.
        PhongChieu selectedPhong = phongChieuRepo.getById(maPhong);
        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (selectedPhong == null) {
            selectedPhong = listPhong.get(0);
            maPhong = String.valueOf(selectedPhong.getMaPhong());
        }

        // Nhóm danh sách ghế theo hàng (A, B, C...) và đếm từng loại để hiển thị thống kê.
        List<Ghe> listGhe = gheRepo.getAllByPhong(maPhong);
        Map<String, List<Ghe>> mapHangGhe = new LinkedHashMap<>();
        int cntThuong = 0, cntVip = 0, cntDoi = 0, cntBaoTri = 0, totalChoNgoi = 0;

        // Duyệt các mục để xây dựng kết quả.
        for (Ghe g : listGhe) {
            // Chuẩn hóa ký hiệu hàng ghế để gom ghế vào đúng hàng.
            String hang = g.getHangGhe().toUpperCase();
            // Bổ sung dữ liệu vào sơ đồ ghế theo hàng.
            mapHangGhe.computeIfAbsent(hang, k -> new ArrayList<>()).add(g);

            int soCho = g.isGheDoi() ? 2 : 1;
            totalChoNgoi += soCho;

            if ("Bảo trì".equalsIgnoreCase(g.getTrangThai()) || "Hỏng".equalsIgnoreCase(g.getTrangThai())) {
                cntBaoTri++;
            // Phân nhánh theo trạng thái hoặc cấu hình hiện tại.
            } else if (g.isGheDoi()) {
                cntDoi++;
            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            } else if (g.getLoaiGhe() != null && g.getLoaiGhe().getMaLoaiGhe() == 2) {
                cntVip++;
            } else {
                cntThuong++;
            }
        }

        // Truyền giá trị listPhong cho JSP.
        req.setAttribute("listPhong", listPhong);
        // Đưa phòng đang chọn vào dữ liệu hiển thị.
        req.setAttribute("selectedPhong", selectedPhong);
        // Đưa sơ đồ ghế theo hàng vào dữ liệu hiển thị.
        req.setAttribute("mapHangGhe", mapHangGhe);
        // Truyền giá trị listGhe cho JSP.
        req.setAttribute("listGhe", listGhe);
        // Đưa danh sách loại ghế vào dữ liệu hiển thị.
        req.setAttribute("listLoaiGhe", loaiGheRepo.getAll());
        // Truyền giá trị totalGhe cho JSP.
        req.setAttribute("totalGhe", listGhe.size());
        // Truyền giá trị totalChoNgoi cho JSP.
        req.setAttribute("totalChoNgoi", totalChoNgoi);
        // Truyền giá trị cntThuong cho JSP.
        req.setAttribute("cntThuong", cntThuong);
        // Truyền giá trị cntVip cho JSP.
        req.setAttribute("cntVip", cntVip);
        // Truyền giá trị cntDoi cho JSP.
        req.setAttribute("cntDoi", cntDoi);
        // Truyền giá trị cntBaoTri cho JSP.
        req.setAttribute("cntBaoTri", cntBaoTri);
        // Đưa mã thông báo vào dữ liệu hiển thị.
        req.setAttribute("msg", req.getParameter("msg"));
        // Truyền giá trị lgMsg cho JSP.
        req.setAttribute("lgMsg", req.getParameter("lgMsg"));
        // Đưa hộp thoại cần mở vào dữ liệu hiển thị.
        req.setAttribute("openModal", req.getParameter("openModal"));

        // Chuyển nội dung yêu cầu sang JSP để hiển thị.
        req.getRequestDispatcher("/ghe/view.jsp").forward(req, resp);
    }

    // Phân phối POST tới hàm xử lý tương ứng (thêm/sửa ghế, thêm/sửa loại ghế).
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        // Đọc dữ liệu biểu mẫu theo UTF-8.
        req.setCharacterEncoding("UTF-8");
        // Đặt bảng mã UTF-8 cho dữ liệu trả về.
        resp.setCharacterEncoding("UTF-8");

        // Lưu đường dẫn yêu cầu để dùng ở các bước sau.
        String path = req.getServletPath();
        // Điều hướng theo đường dẫn yêu cầu.
        if (path.equals("/ghe/add")) {
            handleAdd(req, resp);
        } else if (path.equals("/ghe/update")) {
            handleUpdate(req, resp);
        // Điều hướng theo đường dẫn yêu cầu.
        } else if (path.equals("/ghe/loai-ghe-add")) {
            handleAddLoaiGhe(req, resp);
        } else if (path.equals("/ghe/loai-ghe-update")) {
            handleUpdateLoaiGhe(req, resp);
        } else {
            // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
            resp.sendRedirect(req.getContextPath() + "/ghe");
        }
    }

    // ==================== QUẢN LÝ GHẾ ====================

    // Validate đầu vào, kiểm tra trùng vị trí và sức chứa, rồi thêm ghế mới vào phòng.
    private void handleAdd(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        // Đọc mã phòng từ yêu cầu.
        String maPhong = trimParam(req, "maPhong");
        // Đọc hàng ghế từ yêu cầu.
        String hangGhe = trimParam(req, "hangGhe").toUpperCase();
        String soGheStr = trimParam(req, "soGhe");
        String maLoaiStr = trimParam(req, "maLoaiGhe");
        // Đọc trạng thái từ yêu cầu.
        String trangThai = trimParam(req, "trangThai");

        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (maPhong.isEmpty() || hangGhe.isEmpty() || soGheStr.isEmpty() || maLoaiStr.isEmpty()) {
            // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
            resp.sendRedirect(req.getContextPath() + "/ghe?maPhong=" + maPhong + "&msg=empty");
            return;
        }

        try {
            // Tính hoặc chuyển đổi số ghế từ dữ liệu đầu vào.
            int soGhe = Integer.parseInt(soGheStr);
            // Tính hoặc chuyển đổi mã loại từ dữ liệu đầu vào.
            int maLoai = Integer.parseInt(maLoaiStr);
            // Kiểm tra điều kiện về số ghế.
            if (soGhe <= 0) {
                // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
                resp.sendRedirect(req.getContextPath() + "/ghe?maPhong=" + maPhong + "&msg=invalid_seat");
                return;
            }

            // Chặn trùng vị trí hàng + số ghế trong cùng phòng.
            if (gheRepo.existsSeat(maPhong, hangGhe, soGhe, null)) {
                // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
                resp.sendRedirect(req.getContextPath() + "/ghe?maPhong=" + maPhong + "&msg=duplicate_seat");
                return;
            }

            // Tra cứu phòng chiếu từ cơ sở dữ liệu.
            PhongChieu pc = phongChieuRepo.getById(maPhong);
            // Tra cứu loại ghế từ cơ sở dữ liệu.
            LoaiGhe lg = loaiGheRepo.getOne(maLoai);
            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (pc == null || lg == null) {
                // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
                resp.sendRedirect(req.getContextPath() + "/ghe?maPhong=" + maPhong + "&msg=error");
                return;
            }

            // Tính tổng chỗ ngồi hiện tại (ghế đôi = 2 chỗ) rồi kiểm tra không vượt sức chứa.
            List<Ghe> currentSeats = gheRepo.getAllByPhong(maPhong);
            int currentCapacity = 0;
            // Duyệt các mục để xây dựng kết quả.
            for (Ghe s : currentSeats) {
                currentCapacity += s.isGheDoi() ? 2 : 1;
            }

            boolean isDoi = (lg.getMaLoaiGhe() != null && lg.getMaLoaiGhe() == 3)
                    || (lg.getTenLoaiGhe() != null && (lg.getTenLoaiGhe().toLowerCase().contains("đôi") || lg.getTenLoaiGhe().toLowerCase().contains("sweetbox")));
            int newCho = isDoi ? 2 : 1;

            int sucChuaToiDa = pc.getSucChua() != null ? pc.getSucChua() : 0;
            // Đối chiếu sức chứa với số chỗ hiện có.
            if (currentCapacity + newCho > sucChuaToiDa) {
                // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
                resp.sendRedirect(req.getContextPath() + "/ghe?maPhong=" + maPhong + "&msg=full_capacity");
                return;
            }


            // Khởi tạo ghế để xử lý dữ liệu.
            Ghe ghe = new Ghe();
            ghe.setPhongChieu(pc);
            // Gán loại ghế cho bản ghi đang xử lý.
            ghe.setLoaiGhe(lg);
            // Gán hàng ghế cho bản ghi đang xử lý.
            ghe.setHangGhe(hangGhe);
            // Gán số ghế cho bản ghi đang xử lý.
            ghe.setSoGhe(soGhe);
            // Gán trạng thái cho bản ghi đang xử lý.
            ghe.setTrangThai(trangThai.isEmpty() ? "Hoạt động" : trangThai);

            // Bổ sung mục vào tập kết quả đang xây dựng.
            boolean ok = gheRepo.add(ghe);
            // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
            resp.sendRedirect(req.getContextPath() + "/ghe?maPhong=" + maPhong + "&msg=" + (ok ? "add_ok" : "error"));
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
            // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
            resp.sendRedirect(req.getContextPath() + "/ghe?maPhong=" + maPhong + "&msg=error");
        }
    }

    // Validate đầu vào, kiểm tra sức chứa khi đổi sang ghế đôi, rồi lưu thay đổi ghế.
    private void handleUpdate(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String maGheStr = trimParam(req, "maGhe");
        // Đọc mã phòng từ yêu cầu.
        String maPhong = trimParam(req, "maPhong");
        // Đọc hàng ghế từ yêu cầu.
        String hangGhe = trimParam(req, "hangGhe").toUpperCase();
        String soGheStr = trimParam(req, "soGhe");
        String maLoaiStr = trimParam(req, "maLoaiGhe");
        // Đọc trạng thái từ yêu cầu.
        String trangThai = trimParam(req, "trangThai");

        try {
            // Tính hoặc chuyển đổi mã ghế từ dữ liệu đầu vào.
            int maGhe = Integer.parseInt(maGheStr);
            // Tính hoặc chuyển đổi số ghế từ dữ liệu đầu vào.
            int soGhe = Integer.parseInt(soGheStr);
            // Tính hoặc chuyển đổi mã loại từ dữ liệu đầu vào.
            int maLoai = Integer.parseInt(maLoaiStr);

            // Tra cứu ghế từ cơ sở dữ liệu.
            Ghe ghe = gheRepo.getOne(maGhe);
            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (ghe == null) {
                // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
                resp.sendRedirect(req.getContextPath() + "/ghe?maPhong=" + maPhong + "&msg=not_found");
                return;
            }

            // Chặn trùng vị trí với ghế khác (loại trừ chính ghế đang sửa).
            if (gheRepo.existsSeat(maPhong, hangGhe, soGhe, maGhe)) {
                // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
                resp.sendRedirect(req.getContextPath() + "/ghe?maPhong=" + maPhong + "&msg=duplicate_seat");
                return;
            }

            // Tra cứu loại ghế từ cơ sở dữ liệu.
            LoaiGhe lg = loaiGheRepo.getOne(maLoai);
            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (lg == null) {
                // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
                resp.sendRedirect(req.getContextPath() + "/ghe?maPhong=" + maPhong + "&msg=error");
                return;
            }

            // Kiểm tra sức chứa khi nâng cấp từ ghế đơn lên ghế đôi.
            PhongChieu pc = ghe.getPhongChieu();
            int sucChuaToiDa = (pc != null && pc.getSucChua() != null) ? pc.getSucChua() : 0;
            boolean oldIsDoi = ghe.isGheDoi();
            boolean newIsDoi = (lg.getMaLoaiGhe() != null && lg.getMaLoaiGhe() == 3)
                    || (lg.getTenLoaiGhe() != null && (lg.getTenLoaiGhe().toLowerCase().contains("đôi") || lg.getTenLoaiGhe().toLowerCase().contains("sweetbox")));
            int oldCho = oldIsDoi ? 2 : 1;
            int newCho = newIsDoi ? 2 : 1;

            if (newCho > oldCho) {
                List<Ghe> currentSeats = gheRepo.getAllByPhong(maPhong);
                int currentCapacity = 0;
                // Duyệt các mục để xây dựng kết quả.
                for (Ghe s : currentSeats) {
                    currentCapacity += s.isGheDoi() ? 2 : 1;
                }
                // Đối chiếu sức chứa với số chỗ hiện có.
                if (currentCapacity - oldCho + newCho > sucChuaToiDa) {
                    // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
                    resp.sendRedirect(req.getContextPath() + "/ghe?maPhong=" + maPhong + "&msg=exceed_capacity");
                    return;
                }
            }

            // Gán loại ghế cho bản ghi đang xử lý.
            ghe.setLoaiGhe(lg);
            // Gán hàng ghế cho bản ghi đang xử lý.
            ghe.setHangGhe(hangGhe);
            // Gán số ghế cho bản ghi đang xử lý.
            ghe.setSoGhe(soGhe);
            // Gán trạng thái cho bản ghi đang xử lý.
            ghe.setTrangThai(trangThai.isEmpty() ? "Hoạt động" : trangThai);

            // Tra cứu kết quả thao tác từ cơ sở dữ liệu.
            boolean ok = gheRepo.update(ghe);
            // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
            resp.sendRedirect(req.getContextPath() + "/ghe?maPhong=" + maPhong + "&msg=" + (ok ? "update_ok" : "error"));
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
            // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
            resp.sendRedirect(req.getContextPath() + "/ghe?maPhong=" + maPhong + "&msg=error");
        }
    }

    // ==================== QUẢN LÝ LOẠI GHẾ ====================

    // Validate tên, kiểm tra trùng tên, rồi thêm mới một loại ghế.
    private void handleAddLoaiGhe(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        // Đọc mã phòng từ yêu cầu.
        String maPhong = trimParam(req, "maPhong");
        // Đọc tên loại ghế từ yêu cầu.
        String tenLoaiGhe = trimParam(req, "tenLoaiGhe");
        String phuThuStr = trimParam(req, "phuThu");

        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (tenLoaiGhe.isEmpty()) {
            // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
            resp.sendRedirect(req.getContextPath() + "/ghe?maPhong=" + maPhong + "&openModal=loaiGhe&lgMsg=empty");
            return;
        }

        // Kiểm tra điều kiện về tên loại ghế.
        if (loaiGheRepo.existsByTen(tenLoaiGhe, null)) {
            // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
            resp.sendRedirect(req.getContextPath() + "/ghe?maPhong=" + maPhong + "&openModal=loaiGhe&lgMsg=duplicate");
            return;
        }

        // Lưu phụ thu để dùng ở các bước sau.
        BigDecimal phuThu = BigDecimal.ZERO;
        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (!phuThuStr.isEmpty()) {
            try {
                phuThu = new BigDecimal(phuThuStr.replace(".", "").replace(",", "").trim());
            // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
            } catch (Exception ignored) {}
        }

        // Khởi tạo loại ghế để xử lý dữ liệu.
        LoaiGhe lg = new LoaiGhe();
        // Gán tên loại ghế cho bản ghi đang xử lý.
        lg.setTenLoaiGhe(tenLoaiGhe);
        // Gán phụ thu cho bản ghi đang xử lý.
        lg.setPhuThu(phuThu);

        // Bổ sung mục vào tập kết quả đang xây dựng.
        boolean ok = loaiGheRepo.add(lg);
        // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
        resp.sendRedirect(req.getContextPath() + "/ghe?maPhong=" + maPhong + "&openModal=loaiGhe&lgMsg=" + (ok ? "add_ok" : "error"));
    }

    // Validate, kiểm tra trùng tên (loại trừ chính nó), rồi lưu thay đổi loại ghế.
    private void handleUpdateLoaiGhe(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        // Đọc mã phòng từ yêu cầu.
        String maPhong = trimParam(req, "maPhong");
        String maLoaiStr = trimParam(req, "maLoaiGhe");
        // Đọc tên loại ghế từ yêu cầu.
        String tenLoaiGhe = trimParam(req, "tenLoaiGhe");
        String phuThuStr = trimParam(req, "phuThu");

        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (maLoaiStr.isEmpty() || tenLoaiGhe.isEmpty()) {
            // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
            resp.sendRedirect(req.getContextPath() + "/ghe?maPhong=" + maPhong + "&openModal=loaiGhe&lgMsg=empty");
            return;
        }

        try {
            // Tính hoặc chuyển đổi mã loại từ dữ liệu đầu vào.
            int maLoai = Integer.parseInt(maLoaiStr);
            // Kiểm tra điều kiện về tên loại ghế và mã loại.
            if (loaiGheRepo.existsByTen(tenLoaiGhe, maLoai)) {
                // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
                resp.sendRedirect(req.getContextPath() + "/ghe?maPhong=" + maPhong + "&openModal=loaiGhe&lgMsg=duplicate");
                return;
            }

            // Tra cứu loại ghế từ cơ sở dữ liệu.
            LoaiGhe lg = loaiGheRepo.getOne(maLoai);
            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (lg == null) {
                // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
                resp.sendRedirect(req.getContextPath() + "/ghe?maPhong=" + maPhong + "&openModal=loaiGhe&lgMsg=not_found");
                return;
            }

            // Lưu phụ thu để dùng ở các bước sau.
            BigDecimal phuThu = BigDecimal.ZERO;
            // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
            if (!phuThuStr.isEmpty()) {
                phuThu = new BigDecimal(phuThuStr.replace(".", "").replace(",", "").trim());
            }

            // Gán tên loại ghế cho bản ghi đang xử lý.
            lg.setTenLoaiGhe(tenLoaiGhe);
            // Gán phụ thu cho bản ghi đang xử lý.
            lg.setPhuThu(phuThu);

            // Tra cứu kết quả thao tác từ cơ sở dữ liệu.
            boolean ok = loaiGheRepo.update(lg);
            // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
            resp.sendRedirect(req.getContextPath() + "/ghe?maPhong=" + maPhong + "&openModal=loaiGhe&lgMsg=" + (ok ? "update_ok" : "error"));
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
            // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
            resp.sendRedirect(req.getContextPath() + "/ghe?maPhong=" + maPhong + "&openModal=loaiGhe&lgMsg=error");
        }
    }

    // Kiểm tra loại ghế không còn được dùng bởi ghế nào, rồi xóa.
    private void handleDeleteLoaiGhe(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        // Đọc mã phòng từ yêu cầu.
        String maPhong = trimParam(req, "maPhong");
        String idStr = trimParam(req, "id");

        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (idStr.isEmpty()) {
            // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
            resp.sendRedirect(req.getContextPath() + "/ghe?maPhong=" + maPhong + "&openModal=loaiGhe&lgMsg=error");
            return;
        }

        try {
            // Tính hoặc chuyển đổi mã loại từ dữ liệu đầu vào.
            int maLoai = Integer.parseInt(idStr);
            // Kiểm tra điều kiện về mã loại.
            if (loaiGheRepo.isLoaiGheUsed(maLoai)) {
                // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
                resp.sendRedirect(req.getContextPath() + "/ghe?maPhong=" + maPhong + "&openModal=loaiGhe&lgMsg=in_use");
                return;
            }

            // Tra cứu kết quả thao tác từ cơ sở dữ liệu.
            boolean ok = loaiGheRepo.delete(maLoai);
            // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
            resp.sendRedirect(req.getContextPath() + "/ghe?maPhong=" + maPhong + "&openModal=loaiGhe&lgMsg=" + (ok ? "delete_ok" : "error"));
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
            // Chuyển trình duyệt về trang phù hợp sau khi xử lý.
            resp.sendRedirect(req.getContextPath() + "/ghe?maPhong=" + maPhong + "&openModal=loaiGhe&lgMsg=error");
        }
    }

    // Đọc tham số request, trả về chuỗi rỗng nếu null, cắt khoảng trắng hai đầu.
    private String trimParam(HttpServletRequest req, String name) {
        String v = req.getParameter(name);
        return v != null ? v.trim() : "";
    }
}
