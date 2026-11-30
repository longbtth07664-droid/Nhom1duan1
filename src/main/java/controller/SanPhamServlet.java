package controller;

import entity.SanPham;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import repository.SanPhamRepository;
import util.AnhDanhMuc;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.ConcurrentModificationException;
import java.util.UUID;

// Tra cứu chức năng: docs/TRA_CUU_COMBO_SAN_PHAM_THONG_KE.txt
@WebServlet(name = "SanPhamServlet", urlPatterns = {"/quan-ly-san-pham"})
@MultipartConfig(maxFileSize = AnhDanhMuc.GIOI_HAN_TEP, maxRequestSize = AnhDanhMuc.GIOI_HAN_YEU_CAU)
public class SanPhamServlet extends HttpServlet {

    private final SanPhamRepository sanPhamRepo = new SanPhamRepository();

    @Override
    // [SP-MO-TRANG] Bấm vào Quản lý sản phẩm thì code nào chạy đầu tiên?
    // doGet tạo token nếu phiên chưa có. xuLyGet đọc action để mở danh sách, tìm kiếm hoặc mở form sửa.
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        try {
            if (req.getSession().getAttribute("sanPhamToken") == null) {
                req.getSession().setAttribute("sanPhamToken", UUID.randomUUID().toString());
            }
            xuLyGet(req, resp);
        } catch (IllegalArgumentException e) {
            resp.sendRedirect(req.getContextPath() + "/quan-ly-san-pham?msg=invalid_data");
        } catch (RuntimeException e) {
            log("Không tải được sản phẩm", e);
            resp.sendError(503, "Không tải được dữ liệu sản phẩm. Vui lòng kiểm tra kết nối cơ sở dữ liệu.");
        }
    }

    private void xuLyGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        String action = req.getParameter("action");
        if (action == null || action.trim().isEmpty()) {
            action = "list";
        }

        switch (action) {
            case "search":
                timKiemSanPham(req, resp);
                break;
            case "edit":
                moFormSua(req, resp);
                break;
            case "delete":
                resp.sendError(405);
                break;
            default:
                hienThiDanhSach(req, resp);
                break;
        }
    }

    @Override
    // [SP-NHAN-FORM] Bấm Thêm, Lưu hoặc Xóa thì code nào nhận yêu cầu?
    // doPost kiểm tra token của phiên rồi chuyển action add/update/delete đến hàm tương ứng.
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws IOException, ServletException {

        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");
        if (!AnhDanhMuc.docForm(req, resp)) return;

        // [SP-POST] Tất cả thao tác ghi đi qua POST và phải có token của phiên quản lý.
        Object token = req.getSession().getAttribute("sanPhamToken");
        if (token == null || !token.equals(req.getParameter("token"))) {
            resp.sendError(403, "Phiên làm việc không hợp lệ. Hãy tải lại trang.");
            return;
        }
        try {
            String action = req.getParameter("action");
            if ("add".equals(action)) themSanPham(req, resp);
            else if ("update".equals(action)) capNhatSanPham(req, resp);
            else if ("delete".equals(action)) xoaSanPham(req, resp);
            else resp.sendError(400);
        } catch (IllegalArgumentException e) {
            log("Dữ liệu sản phẩm không hợp lệ", e);
            resp.sendRedirect(req.getContextPath() + "/quan-ly-san-pham?msg=invalid_data&error="
                    + java.net.URLEncoder.encode(e.getMessage() == null ? "Dữ liệu không hợp lệ." : e.getMessage(),
                    java.nio.charset.StandardCharsets.UTF_8));
        } catch (RuntimeException e) {
            log("Không lưu được sản phẩm", e);
            resp.sendRedirect(req.getContextPath() + "/quan-ly-san-pham?msg=error");
        }
    }

    // [SP-DANH-SACH] Danh sách sản phẩm được lấy ở đâu?
    // sanPhamRepo.getAll lấy danh sách. setAttribute đặt dữ liệu vào request để trang đọc được.
    private void hienThiDanhSach(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        util.PhanTrangDanhMuc.apply(req, "dsSanPham", sanPhamRepo.getAll());
        req.getRequestDispatcher("/quanLySanPham.jsp").forward(req, resp);
    }

    // [SP-TIM-KIEM] Bấm Tìm kiếm sản phẩm thì vào đâu?
    // Đọc keyword và trangThai, gọi sanPhamRepo.search rồi gửi kết quả và bộ lọc về trang.
    private void timKiemSanPham(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String keyword = req.getParameter("keyword");
        String trangThai = req.getParameter("trangThai");

        util.PhanTrangDanhMuc.apply(req, "dsSanPham", sanPhamRepo.search(keyword, trangThai));
        req.setAttribute("keyword", keyword);
        req.setAttribute("trangThaiLoc", trangThai);
        req.getRequestDispatcher("/quanLySanPham.jsp").forward(req, resp);
    }

    // [SP-THEM] Đoạn nào bắt đầu thêm sản phẩm?
    // themSanPham gọi luuSanPham với themMoi=true để đi vào nhánh thêm.
    private void themSanPham(HttpServletRequest req, HttpServletResponse resp)
            throws IOException, ServletException {
        luuSanPham(req, resp, true);
    }

    // [SP-MO-SUA] Bấm Sửa thì dữ liệu cũ và version lấy ở đâu?
    // getOne đọc theo id, fingerprint tạo dấu trạng thái hiện tại để so lại khi bấm Lưu.
    private void moFormSua(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String maSP = req.getParameter("id");
        SanPham product = sanPhamRepo.getOne(maSP);
        if (product == null) {
            resp.sendRedirect(req.getContextPath() + "/quan-ly-san-pham?msg=invalid_data");
            return;
        }
        req.setAttribute("editSP", product);
        req.setAttribute("version", sanPhamRepo.fingerprint(product));
        util.PhanTrangDanhMuc.apply(req, "dsSanPham", sanPhamRepo.getAll());
        req.getRequestDispatcher("/quanLySanPham.jsp").forward(req, resp);
    }

    // [SP-SUA] Bấm Lưu sau khi sửa sản phẩm thì vào đâu?
    // capNhatSanPham gọi luuSanPham với themMoi=false để đi vào nhánh cập nhật.
    private void capNhatSanPham(HttpServletRequest req, HttpServletResponse resp)
            throws IOException, ServletException {
        luuSanPham(req, resp, false);
    }

    // [SP-LUU] Đoạn nào dùng chung cho thêm và sửa sản phẩm?
    // luuSanPham gọi docThongTinSanPham để kiểm tra, rồi luuSanPhamCoAnh để lưu và trả thông báo.
    private void luuSanPham(HttpServletRequest req, HttpServletResponse resp, boolean themMoi)
            throws IOException, ServletException {
        SanPham sp = docThongTinSanPham(req, req.getParameter("maSP"));
        String thongBao = "invalid_data";
        if (sp != null) {
            try {
                boolean thanhCong = luuSanPhamCoAnh(req, sp, themMoi);
                thongBao = "error";
                if (thanhCong) {
                    if (themMoi) thongBao = "add_ok";
                    else thongBao = "update_ok";
                }
            } catch (ConcurrentModificationException e) {
                thongBao = "stale";
            }
        }
        resp.sendRedirect(req.getContextPath() + "/quan-ly-san-pham?msg=" + thongBao);
    }

    // [SP-ANH] Đoạn nào lưu ảnh và gọi thêm hoặc cập nhật sản phẩm?
    // AnhDanhMuc.luu nhận ảnh. themMoi quyết định gọi add hay update. Lưu thất bại thì finally dọn tệp mới.
    private boolean luuSanPhamCoAnh(HttpServletRequest req, SanPham sp, boolean themMoi)
            throws IOException, ServletException {
        String anhMoi = AnhDanhMuc.luu(req);
        sp.setHinhAnh(anhMoi);
        boolean daLuu = false;
        try {
            if (themMoi) daLuu = sanPhamRepo.add(sp);
            else daLuu = sanPhamRepo.update(sp, req.getParameter("version"));
            return daLuu;
        } finally {
            if (!daLuu) AnhDanhMuc.huyTepMoi(anhMoi);
        }
    }

    // [SP-XOA] Bấm Xóa sản phẩm thì code nào kiểm tra trước?
    // isSanPhamUsed kiểm tra sản phẩm đã dùng trong combo hoặc hóa đơn. Chưa dùng thì mới gọi delete.
    private void xoaSanPham(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {
        String maSP = req.getParameter("id");
        if (sanPhamRepo.isSanPhamUsed(maSP)) {
            resp.sendRedirect(req.getContextPath() + "/quan-ly-san-pham?msg=delete_fail");
            return;
        }
        boolean ok = sanPhamRepo.delete(maSP);
        resp.sendRedirect(req.getContextPath() + "/quan-ly-san-pham?msg=" + (ok ? "delete_ok" : "error"));
    }

    // [SP-KIEM-TRA] Đoạn nào chặn giá hoặc tồn kho không hợp lệ?
    // Giá là số nguyên dương. Tồn kho là số nguyên từ 0, lúc thêm để trống thì mặc định 0.
    // Hàm cũng kiểm tra tên, loại, đơn vị và trạng thái trước khi tạo đối tượng SanPham.
    private SanPham docThongTinSanPham(HttpServletRequest req, String maSP) {
        try {
            String tenSP = req.getParameter("tenSP");
            String loaiSP = req.getParameter("loaiSP");
            String donViTinh = req.getParameter("donViTinh");
            String giaStr = req.getParameter("giaBan");
            String tonStr = req.getParameter("soLuongTon");
            // SẢN PHẨM: thêm mới luôn đang kinh doanh, kể cả request sửa tay.
            String trangThai;
            if ("add".equals(req.getParameter("action"))) {
                trangThai = "Đang kinh doanh";
            } else {
                trangThai = req.getParameter("trangThai");
            }

            Integer productId;
            if ("add".equals(req.getParameter("action"))) {
                productId = null;
            } else {
                productId = util.DatabaseId.parse(maSP);
            }
            if (productId != null && (tonStr == null || tonStr.isBlank()
                    || trangThai == null || trangThai.isBlank())) return null;
            if (tenSP == null || tenSP.trim().isEmpty()
                    || loaiSP == null || loaiSP.trim().isEmpty()
                    || donViTinh == null || donViTinh.trim().isEmpty()
                    || giaStr == null || giaStr.trim().isEmpty()) {
                return null;
            }

            BigDecimal giaBan = new BigDecimal(giaStr.trim());
            int soLuongTon;
               if ((tonStr != null && !tonStr.trim().isEmpty())) {
                soLuongTon = Integer.parseInt(tonStr.trim());
            } else {
                soLuongTon = 0;
            }
            // [SP-GIA-TON] Giá bằng 0 hoặc âm, hay tồn kho âm đều bị từ chối tại đây.
            if (giaBan.compareTo(BigDecimal.ZERO) <= 0 || soLuongTon < 0) {
                return null;
            }

            if (trangThai == null || trangThai.trim().isEmpty()) {
                trangThai = "Đang kinh doanh";
            }

            // Giới hạn nhập theo cột và danh mục đã có trong giao diện.
            if (tenSP.trim().length() > 100
                    || !namTrongDanhSach(loaiSP, new String[]{"Bắp", "Nước có gas", "Nước suối", "Snack", "Đồ ăn nóng"})
                    || !namTrongDanhSach(donViTinh, new String[]{"Hộp", "Ly", "Chai", "Gói", "Cây"})
                    || !namTrongDanhSach(trangThai, new String[]{"Đang kinh doanh", "Ngừng kinh doanh"})
                    || giaBan.stripTrailingZeros().scale() > 0
                    || giaBan.compareTo(new BigDecimal("999999999999999999")) > 0) return null;
            if (productId != null && soLuongTon == 0) {
                trangThai = "Ngừng kinh doanh";
            }
            giaBan = giaBan.setScale(0);
            return new SanPham(
                    productId,
                    tenSP.trim(),
                    loaiSP.trim(),
                    donViTinh.trim(),
                    giaBan,
                    soLuongTon,
                    trangThai.trim()
            );
        } catch (IllegalArgumentException e) {
            return null;
        }
    }
    // [SP-DANHMUC] Duyệt từng giá trị cho phép; bằng một giá trị thì hợp lệ.
    private boolean namTrongDanhSach(String giaTri, String[] danhSach) {
        for (String phanTu : danhSach) {
            if (phanTu.equals(giaTri)) {
                return true;
            }
        }
        return false;
    }
}
