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

        String role = user.getVaiTro() != null ? user.getVaiTro().trim() : "";
        boolean isManager = "QuanLy".equalsIgnoreCase(role)
                || "Quản lý".equalsIgnoreCase(role)
                || "Admin".equalsIgnoreCase(role);
        boolean canOperateShift = isManager
                || "ThuNgan".equalsIgnoreCase(role)
                || "Thu ngân".equalsIgnoreCase(role);

        boolean migrationReady = caRepo.isMigrationReady();
        req.setAttribute("migrationReady", migrationReady);
        req.setAttribute("isManager", isManager);
        req.setAttribute("canOperateShift", canOperateShift);
        req.setAttribute("requestUuid", UUID.randomUUID().toString());

        if (migrationReady) {
            CaBanHang caDangMo = caRepo.getCaDangMo();
            List<CaBanHang> lichSuCa = caRepo.getLichSuCa(30);
            List<GiaoDichCa> phieuCocKhaDung = caRepo.getPhieuCocKhaDung();

            String viewCaIdStr = req.getParameter("maCa");
            CaBanHang caDangXem = caDangMo;
            if (viewCaIdStr != null && !viewCaIdStr.trim().isEmpty()) {
                try {
                    CaBanHang found = caRepo.getById(Integer.parseInt(viewCaIdStr.trim()));
                    if (found != null) caDangXem = found;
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
            req.setAttribute("phieuCocKhaDung", phieuCocKhaDung);

            int vnHour = java.time.ZonedDateTime.now(java.time.ZoneId.of("Asia/Ho_Chi_Minh")).getHour();
            String suggestedShiftName = vnHour < 12 ? "Ca Sáng" : (vnHour < 17 ? "Ca Chiều" : "Ca Tối");
            req.setAttribute("suggestedShiftName", suggestedShiftName);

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

        try {
            if ("moCa".equalsIgnoreCase(action)) {
                BigDecimal tienDauCa = parseMoney(req.getParameter("tienDauCa"));
                String tenCa = req.getParameter("tenCa");
                if (tienDauCa == null || tienDauCa.compareTo(BigDecimal.ZERO) < 0) {
                    session.setAttribute("caFlashError", "Tiền đầu ca phải là số >= 0!");
                } else {
                    CaBanHang moi = caRepo.moCa(maTK, tienDauCa, tenCa);
                    session.setAttribute("caFlashSuccess", "Đã mở " + (moi != null ? moi.getTenCa() + " (#" + moi.getMaCa() + ")" : "ca mới") + " thành công!");
                }
            } else if ("lapPhieu".equalsIgnoreCase(action)) {
                CaBanHang caMo = caRepo.getCaDangMo();
                if (caMo == null) {
                    session.setAttribute("caFlashError", "Chưa có ca bán hàng nào đang mở!");
                    resp.sendRedirect(req.getContextPath() + "/ca-ban-hang");
                    return;
                }
                String loai = req.getParameter("loai");
                BigDecimal soTien = parseMoney(req.getParameter("soTien"));
                String noiDung = req.getParameter("noiDung");
                String maYeuCau = req.getParameter("maYeuCau");
                if (maYeuCau == null || maYeuCau.trim().isEmpty()) {
                    maYeuCau = UUID.randomUUID().toString();
                }
                boolean laTienCoc = "THU".equalsIgnoreCase(loai) && ("1".equals(req.getParameter("laTienCoc")) || "true".equalsIgnoreCase(req.getParameter("laTienCoc")));
                Long maPhieuCocHoan = null;
                String cocHoanStr = req.getParameter("maPhieuCocHoan");
                if ("CHI".equalsIgnoreCase(loai) && cocHoanStr != null && !cocHoanStr.trim().isEmpty()) {
                    try {
                        maPhieuCocHoan = Long.parseLong(cocHoanStr.trim());
                    } catch (NumberFormatException ignored) {}
                }

                if (soTien == null || soTien.compareTo(BigDecimal.ZERO) <= 0 || noiDung == null || noiDung.trim().isEmpty()) {
                    session.setAttribute("caFlashError", "Vui lòng nhập số tiền > 0 và nội dung phiếu thu/chi!");
                } else {
                    long maPhieu = caRepo.lapPhieu(caMo.getMaCa(), maTK, loai, soTien, noiDung.trim(), maYeuCau, laTienCoc, maPhieuCocHoan);
                    session.setAttribute("caFlashSuccess", "Đã lập phiếu " + ("THU".equalsIgnoreCase(loai) ? "THU" : "CHI") + " #GD" + maPhieu + " thành công!");
                }
            } else if ("chotCa".equalsIgnoreCase(action)) {
                CaBanHang caMo = caRepo.getCaDangMo();
                if (caMo == null) {
                    session.setAttribute("caFlashError", "Không có ca nào đang mở để chốt!");
                    resp.sendRedirect(req.getContextPath() + "/ca-ban-hang");
                    return;
                }
                BigDecimal tienThucDem = parseMoney(req.getParameter("tienThucDem"));
                String ghiChu = req.getParameter("ghiChu");
                if (tienThucDem == null || tienThucDem.compareTo(BigDecimal.ZERO) < 0) {
                    session.setAttribute("caFlashError", "Tiền thực đếm khi chốt ca phải >= 0!");
                } else {
                    CaBanHang closed = caRepo.chotCa(caMo.getMaCa(), maTK, tienThucDem, ghiChu);
                    session.setAttribute("caFlashSuccess", "Đã chốt ca #" + caMo.getMaCa() + " thành công!"
                            + (closed != null ? (" Chênh lệch két: " + closed.getChenhLechFormatted()) : ""));
                }
            }
        } catch (SQLException ex) {
            session.setAttribute("caFlashError", ex.getMessage());
        } catch (Exception ex) {
            session.setAttribute("caFlashError", "Lỗi xử lý ca bán hàng: " + ex.getMessage());
        }

        resp.sendRedirect(req.getContextPath() + "/ca-ban-hang");
    }

    private BigDecimal parseMoney(String raw) {
        if (raw == null) return null;
        String clean = raw.replaceAll("[^0-9.]", "").trim();
        if (clean.isEmpty()) return null;
        try {
            return new BigDecimal(clean);
        } catch (NumberFormatException e) {
            return null;
        }
    }
}
