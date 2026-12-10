package controller;

import entity.TaiKhoan;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import repository.TaiKhoanRepository;

import java.io.IOException;
import java.util.List;

@WebServlet(name = "TaiKhoanServlet", value = {
        "/tai-khoan/view",
        "/tai-khoan/detail",
        "/tai-khoan/view-update",
        "/tai-khoan/update",
        "/tai-khoan/add"
})
public class TaiKhoanServlet extends HttpServlet {
    private final TaiKhoanRepository taiKhoanRepository = new TaiKhoanRepository();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String uri = req.getRequestURI();

        // Ưu tiên kiểm tra các đường dẫn đặc thù trước để tránh nhầm với "view"
        if (uri.contains("view-update")) {
            viewUpdate(req, resp);
        } else if (uri.contains("detail")) {
            detail(req, resp);
        } else if (uri.contains("view")) {
            view(req, resp);
        }
    }

    private void view(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String keyword = req.getParameter("keyword");
        String vaiTro = req.getParameter("vaiTro");
        String trangThai = req.getParameter("trangThai");

        List<TaiKhoan> list = taiKhoanRepository.search(keyword, vaiTro, trangThai);

        req.setAttribute("listTaiKhoan", list);
        req.setAttribute("keyword", keyword != null ? keyword.trim() : "");
        req.setAttribute("vaiTroFilter", vaiTro != null ? vaiTro.trim() : "");
        req.setAttribute("trangThaiFilter", trangThai != null ? trangThai.trim() : "");
        req.getRequestDispatcher("/tai-khoan/view.jsp").forward(req, resp);
    }

    private void detail(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        // Ép kiểu id từ String sang Integer
        Integer id = Integer.valueOf(req.getParameter("id"));
        req.setAttribute("tk", taiKhoanRepository.getOne(id));
        req.setAttribute("listTaiKhoan", taiKhoanRepository.getAll());
        req.setAttribute("openDetailModal", true);
        req.getRequestDispatcher("/tai-khoan/view.jsp").forward(req, resp);
    }

    private void viewUpdate(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        // Ép kiểu id từ String sang Integer
        Integer id = Integer.valueOf(req.getParameter("id"));
        req.setAttribute("tk", taiKhoanRepository.getOne(id));
        req.getRequestDispatcher("/tai-khoan/view-update.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String uri = req.getRequestURI();
        if (uri.contains("add")) {
            add(req, resp);
        } else if (uri.contains("update")) {
            update(req, resp);
        }
    }

    private void add(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        TaiKhoan tk = new TaiKhoan();
        tk.setHoTen(req.getParameter("hoTen"));
        tk.setCccd(req.getParameter("cccd"));
        tk.setEmail(req.getParameter("email"));
        tk.setSoDienThoai(req.getParameter("soDienThoai"));
        tk.setDiaChi(req.getParameter("diaChi"));
        String vaiTro = req.getParameter("vaiTro");
        if (!TaiKhoan.laVaiTroQuay(vaiTro) && !"QuanLy".equals(vaiTro)) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Vai trò phải là Nhân viên hoặc Quản lý.");
            return;
        }
        tk.setVaiTro(vaiTro);
        tk.setUsername(req.getParameter("username"));
        tk.setPassword(req.getParameter("password"));
        tk.setTrangThai("Đang làm việc"); // Mặc định khi thêm mới

        taiKhoanRepository.add(tk);
        resp.sendRedirect(req.getContextPath() + "/tai-khoan/view");
    }

    private void update(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            String idStr = req.getParameter("maTK");
            if (idStr != null && !idStr.trim().isEmpty()) {
                Integer maTK = Integer.valueOf(idStr.trim());
                TaiKhoan tkCu = taiKhoanRepository.getOne(maTK);
                if (tkCu == null) {
                    resp.sendRedirect(req.getContextPath() + "/tai-khoan/view");
                    return;
                }

                String username = req.getParameter("username");
                String password = req.getParameter("password");
                String vaiTroGuiLen = req.getParameter("vaiTro");
                String trangThaiGuiLen = req.getParameter("trangThai");

                String vaiTroGoc = tkCu.getVaiTro() != null ? tkCu.getVaiTro().trim() : "";
                boolean isQuanLy = tkCu.isQuanLyCa();

                // Kiểm tra nếu cố tình đổi vai trò khác với vai trò hiện tại
                if (vaiTroGuiLen != null && !vaiTroGuiLen.trim().isEmpty()
                        && !vaiTroGuiLen.trim().equalsIgnoreCase(vaiTroGoc)
                        && !(TaiKhoan.laVaiTroQuay(vaiTroGoc) && TaiKhoan.laVaiTroQuay(vaiTroGuiLen))) {
                    TaiKhoan tkForm = new TaiKhoan();
                    tkForm.setMaTK(maTK);
                    tkForm.setHoTen(tkCu.getHoTen());
                    tkForm.setUsername(username);
                    tkForm.setPassword(password);
                    tkForm.setVaiTro(vaiTroGoc);
                    tkForm.setTrangThai(isQuanLy ? "Đang làm việc" : tkCu.getTrangThai());

                    req.setAttribute("tk", tkForm);
                    req.setAttribute("errorMessage", "Không được phép thay đổi vai trò giữa Quản lý và Nhân viên!");
                    req.getRequestDispatcher("/tai-khoan/view-update.jsp").forward(req, resp);
                    return;
                }

                String tt = trangThaiGuiLen != null ? trangThaiGuiLen.trim() : "";
                if (!"Đang làm việc".equals(tt) && !"Nghỉ việc".equals(tt)) {
                    tt = "Đang làm việc";
                }

                if (isQuanLy && "Nghỉ việc".equals(tt)) {
                    TaiKhoan tkForm = new TaiKhoan();
                    tkForm.setMaTK(maTK);
                    tkForm.setHoTen(tkCu.getHoTen());
                    tkForm.setUsername(username);
                    tkForm.setPassword(password);
                    tkForm.setVaiTro(vaiTroGoc);
                    tkForm.setTrangThai("Đang làm việc");

                    req.setAttribute("tk", tkForm);
                    req.setAttribute("errorMessage", "Không thể chuyển tài khoản Quản lý sang trạng thái Nghỉ việc!");
                    req.getRequestDispatcher("/tai-khoan/view-update.jsp").forward(req, resp);
                    return;
                }

                TaiKhoan tk = new TaiKhoan();
                tk.setMaTK(maTK);
                tk.setUsername(username != null ? username.trim() : null);
                tk.setPassword(password);
                tk.setVaiTro(TaiKhoan.laVaiTroQuay(vaiTroGuiLen) ? vaiTroGuiLen : vaiTroGoc);
                tk.setTrangThai(isQuanLy ? "Đang làm việc" : tt);

                taiKhoanRepository.update(tk);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        resp.sendRedirect(req.getContextPath() + "/tai-khoan/view");
    }
}