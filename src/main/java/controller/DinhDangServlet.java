package controller;

import entity.DinhDang;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import repository.DinhDangRepository;

import java.io.IOException;
import java.math.BigDecimal;

@WebServlet(name = "DinhDangServlet", value = {
        "/dinh-dang/view",
        "/dinh-dang/add",
        "/dinh-dang/update",
        "/dinh-dang/delete"
})
public class DinhDangServlet extends HttpServlet {

    private final DinhDangRepository repo = new DinhDangRepository();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        hienThiDanhSach(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String uri = req.getRequestURI();
        if (uri.contains("add")) {
            saveDinhDang(req, resp, false);
        } else if (uri.contains("update")) {
            saveDinhDang(req, resp, true);
        } else if (uri.contains("delete")) {
            xoaDinhDang(req, resp);
        }
    }

    private void hienThiDanhSach(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setAttribute("listDinhDang", repo.getAll());
        req.getRequestDispatcher("/dinh-dang/view.jsp").forward(req, resp);
    }

    private void saveDinhDang(HttpServletRequest req, HttpServletResponse resp, boolean isUpdate)
            throws ServletException, IOException {
        String idStr = trimParam(req, "maDinhDang");
        String ten = trimParam(req, "tenDinhDang");
        String phuThuStr = trimParam(req, "phuThu");

        Integer id = null;
        if (isUpdate) {
            try {
                id = Integer.parseInt(idStr);
            } catch (NumberFormatException e) {
                resp.sendRedirect(req.getContextPath() + "/dinh-dang/view");
                return;
            }
        }

        String error = null;
        BigDecimal phuThu = BigDecimal.ZERO;

        if (ten.isEmpty()) {
            error = "Vui lòng nhập tên định dạng (VD: 2D, 3D, IMAX)!";
        } else if (ten.length() > 50) {
            error = "Tên định dạng tối đa 50 ký tự!";
        } else if (repo.isTenTrung(ten, id)) {
            error = "Định dạng '" + ten + "' đã tồn tại!";
        } else if (!phuThuStr.isEmpty()) {
            try {
                phuThu = new BigDecimal(phuThuStr.replace(".", "").replace(",", ""));
                if (phuThu.compareTo(BigDecimal.ZERO) < 0) {
                    error = "Phụ thu không được nhỏ hơn 0!";
                }
            } catch (NumberFormatException e) {
                error = "Phụ thu phải là số hợp lệ!";
            }
        }

        DinhDang dd = new DinhDang();
        dd.setMaDinhDang(id);
        dd.setTenDinhDang(ten);
        dd.setPhuThu(phuThu);

        if (error != null) {
            req.setAttribute("error", error);
            req.setAttribute("dd", dd);
            req.setAttribute("openModal", isUpdate ? "update" : "add");
            hienThiDanhSach(req, resp);
            return;
        }

        boolean ok = isUpdate ? repo.update(dd) : repo.add(dd);
        if (!ok) {
            req.setAttribute("error", "Không thể lưu định dạng. Vui lòng thử lại!");
            req.setAttribute("dd", dd);
            req.setAttribute("openModal", isUpdate ? "update" : "add");
            hienThiDanhSach(req, resp);
            return;
        }

        resp.sendRedirect(req.getContextPath() + "/dinh-dang/view?msg=" + (isUpdate ? "update_ok" : "add_ok"));
    }

    private void xoaDinhDang(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        Integer id = null;
        try {
            id = Integer.parseInt(trimParam(req, "id"));
        } catch (NumberFormatException ignored) {}

        if (id == null) {
            resp.sendRedirect(req.getContextPath() + "/dinh-dang/view?msg=error");
            return;
        }
        boolean ok = repo.delete(id);
        resp.sendRedirect(req.getContextPath() + "/dinh-dang/view?msg=" + (ok ? "delete_ok" : "in_use"));
    }

    private String trimParam(HttpServletRequest req, String name) {
        String val = req.getParameter(name);
        return val != null ? val.trim() : "";
    }
}
