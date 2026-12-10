package controller;

import entity.CaBanHang;
import entity.GiaoDichCa;
import entity.TaiKhoan;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import repository.CaBanHangRepository;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.List;
import java.util.UUID;

@WebServlet(name = "CaBanHangServlet", value = "/ca-ban-hang")
public class CaBanHangServlet extends HttpServlet {

    private final CaBanHangRepository caRepo = new CaBanHangRepository();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        HttpSession session = req.getSession(false);
        TaiKhoan user = (session != null && session.getAttribute("currentUser") instanceof TaiKhoan)
                ? (TaiKhoan) session.getAttribute("currentUser") : null;
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        boolean isManager = user.isQuanLyCa();
        boolean migrationReady = caRepo.isMigrationReady();
        req.setAttribute("migrationReady", migrationReady);
        req.setAttribute("isManager", isManager);

        req.setAttribute("requestUuid", UUID.randomUUID().toString());

        if (migrationReady && user.isDuocMoCa()) {
            CaBanHang caDangMo = caRepo.getCaDangMo();
            List<CaBanHang> lichSuCa = caRepo.getLichSuCa(30, isManager ? null : user.getMaTK());
            try {
                if (caDangMo == null) req.setAttribute("khungCa", caRepo.khungCaHienTai());
            } catch (SQLException ex) { throw new ServletException(ex); }

            String viewCaIdStr = req.getParameter("maCa");
            CaBanHang caDangXem = caDangMo;
            if (viewCaIdStr != null && !viewCaIdStr.trim().isEmpty()) {
                try {
                    CaBanHang found = caRepo.getById(Integer.parseInt(viewCaIdStr.trim()));
                    if (found != null && (isManager || found.isDangMo() || user.getMaTK().equals(found.getMaTKMo()))) caDangXem = found;
                } catch (NumberFormatException ignored) {}
            } else if (caDangXem == null && !lichSuCa.isEmpty()) {
                caDangXem = lichSuCa.get(0);
            }

            List<GiaoDichCa> giaoDichList = (caDangXem != null && caDangXem.getMaCa() != null)
                    ? caRepo.getGiaoDichTheoCa(caDangXem.getMaCa())
                    : java.util.Collections.emptyList();

            req.setAttribute("caDangMo", caDangMo);
            req.setAttribute("caDangXem", caDangXem);
            req.setAttribute("lichSuCa", lichSuCa);
            req.setAttribute("giaoDichList", giaoDichList);
            try {
                if (caDangMo != null) req.setAttribute("deNghiList", caRepo.deNghi(caDangMo.getMaCa()));
                if (caDangXem != null) req.setAttribute("donCho", caRepo.getDonCho(caDangXem.getMaCa()));
            } catch (SQLException ex) { throw new ServletException(ex); }

            CaBanHang lastClosedCa = null;
            for (CaBanHang item : lichSuCa) {
                if (!item.isDangMo()) {
                    lastClosedCa = item;
                    break;
                }
            }
            req.setAttribute("lastClosedCa", lastClosedCa);
        }

        if (session != null) {
            Object okMsg = session.getAttribute("caFlashSuccess");
            if (okMsg != null) {
                req.setAttribute("flashSuccess", okMsg.toString());
                session.removeAttribute("caFlashSuccess");
            }
            Object errMsg = session.getAttribute("caFlashError");
            if (errMsg != null) {
                req.setAttribute("flashError", errMsg.toString());
                session.removeAttribute("caFlashError");
            }
        }

        req.getRequestDispatcher("/ca-ban-hang/view.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        HttpSession session = req.getSession(true);
        TaiKhoan user = (session.getAttribute("currentUser") instanceof TaiKhoan)
                ? (TaiKhoan) session.getAttribute("currentUser") : null;
        if (user == null || user.getMaTK() == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String action = req.getParameter("action");
        int maTK = user.getMaTK();

        boolean manager = user.isQuanLyCa();
        try {
            if ("moCa".equals(action)) {
                if (!user.isDuocMoCa()) throw new IllegalArgumentException("Chỉ thu ngân hoặc quản lý được mở ca.");
                caRepo.moCa(maTK, money(req,"tienDauCa"));
            } else {
                int ca = id(req,"maCa");
                switch (action == null ? "" : action) {
                    case "lapPhieu":
                        String loai = req.getParameter("loai");
                        if (req.getParameter("maPhieuCocHoan") != null && !req.getParameter("maPhieuCocHoan").isBlank())
                            throw new IllegalArgumentException("Phiếu chi này dành cho chi phí cửa hàng. Vui lòng tải lại biểu mẫu.");
                        caRepo.phieu(manager,ca,maTK,loai,money(req,"soTien"),req.getParameter("noiDung"),
                                UUID.fromString(req.getParameter("maYeuCau")).toString(),
                                "THU".equals(loai) && "1".equals(req.getParameter("laTienCoc")));
                        break;
                    case "duyet": case "tuChoi":
                        caRepo.duyet(ca,maTK,UUID.fromString(req.getParameter("maYeuCau")).toString(),"duyet".equals(action));
                        break;
                    case "chot":
                        if (!manager) throw new IllegalArgumentException("Chỉ quản lý được chốt ca.");
                        caRepo.chotCa(ca, maTK, money(req,"tienThucDem"), req.getParameter("ghiChu"));
                        break;
                    default: throw new IllegalArgumentException("Thao tác ca không hợp lệ.");
                }
            }
            session.setAttribute("caFlashSuccess","Đã ghi nhận thành công.");
        } catch (SQLException ex) {
            session.setAttribute("caFlashError", ex.getMessage());
        } catch (Exception ex) {
            session.setAttribute("caFlashError", "Lỗi xử lý ca bán hàng: " + ex.getMessage());
        }

        resp.sendRedirect(req.getContextPath() + "/ca-ban-hang");
    }

    private static int id(HttpServletRequest req,String name) {
        String value=req.getParameter(name);
        if (value == null || !value.matches("[1-9][0-9]{0,9}")) throw new IllegalArgumentException("Mã ca không hợp lệ.");
        return Integer.parseInt(value);
    }

    private static BigDecimal money(HttpServletRequest req,String name) {
        String value=req.getParameter(name);
        if (value == null || !value.matches("[0-9]{1,16}")) throw new IllegalArgumentException("Nhập số tiền VND nguyên, từ 0 trở lên.");
        return new BigDecimal(value);
    }
}
