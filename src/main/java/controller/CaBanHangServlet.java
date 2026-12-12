package controller;

import entity.CaBanHang;
import entity.GiaoDichCa;
import entity.HoaDon;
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
import java.util.ArrayList;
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
        req.setAttribute("autoPrintReport", "1".equals(req.getParameter("printReport")));

        if (migrationReady) {
            CaBanHang caDangMo = caRepo.getCaDangMo();
            req.setAttribute("caDangMo", caDangMo);
            req.setAttribute("duocBanTrongCa", caRepo.caDuocBan(user) != null);

            if (isManager) {
                List<CaBanHang> lichSuCa = caRepo.getLichSuCa(30, null);
                List<TaiKhoan> listNhanVien = caRepo.getDanhSachNhanVienHoatDong();
                java.util.Map<Integer, String> trangThaiNvHomNay = caRepo.getTrangThaiNhanVienHomNay();
                int soNvSanSang = 0;
                for (TaiKhoan nv : listNhanVien) {
                    if (!trangThaiNvHomNay.containsKey(nv.getMaTK())) soNvSanSang++;
                }
                req.setAttribute("listNhanVien", listNhanVien);
                req.setAttribute("trangThaiNvHomNay", trangThaiNvHomNay);
                req.setAttribute("soNvSanSang", soNvSanSang);
                try {
                    if (caDangMo == null) req.setAttribute("khungCa", caRepo.khungCaHienTai());
                } catch (SQLException ex) {
                    throw new ServletException(ex);
                }

                String viewCaIdStr = req.getParameter("maCa");
                CaBanHang caDangXem = caDangMo;
                if (viewCaIdStr != null && !viewCaIdStr.trim().isEmpty()) {
                    try {
                        CaBanHang found = caRepo.getById(Integer.parseInt(viewCaIdStr.trim()));
                        if (found != null) caDangXem = found;
                    } catch (NumberFormatException ignored) {}
                }

                List<GiaoDichCa> giaoDichList = (caDangXem != null && caDangXem.getMaCa() != null)
                        ? caRepo.getGiaoDichTheoCa(caDangXem.getMaCa())
                        : java.util.Collections.emptyList();
                List<GiaoDichCa> thuChiList = new ArrayList<>();
                for (GiaoDichCa gd : giaoDichList) {
                    if ("THU".equalsIgnoreCase(gd.getLoai()) || "CHI".equalsIgnoreCase(gd.getLoai())) {
                        thuChiList.add(gd);
                    }
                }
                List<HoaDon> hoaDonTrongCa = (caDangXem != null && caDangXem.getMaCa() != null)
                        ? caRepo.getHoaDonTrongCa(caDangXem.getMaCa())
                        : java.util.Collections.emptyList();

                req.setAttribute("caDangXem", caDangXem);
                req.setAttribute("lichSuCa", lichSuCa);
                req.setAttribute("giaoDichList", giaoDichList);
                req.setAttribute("thuChiList", thuChiList);
                req.setAttribute("hoaDonTrongCa", hoaDonTrongCa);

                try {
                    if (caDangXem != null) req.setAttribute("donCho", caRepo.getDonCho(caDangXem.getMaCa()));
                } catch (SQLException ex) {
                    throw new ServletException(ex);
                }

                CaBanHang lastClosedCa = null;
                for (CaBanHang item : lichSuCa) {
                    if (!item.isDangMo()) {
                        lastClosedCa = item;
                        break;
                    }
                }
                req.setAttribute("lastClosedCa", lastClosedCa);
            }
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

        if (!user.isQuanLyCa()) {
            session.setAttribute("caFlashError", "Chỉ Quản lý (Admin) mới có quyền thao tác ca bán hàng!");
            resp.sendRedirect(req.getContextPath() + "/ca-ban-hang");
            return;
        }

        String action = req.getParameter("action");
        int maTK = user.getMaTK();

        try {
            if ("moCa".equals(action)) {
                List<Integer> maNvList = new ArrayList<>();
                String[] rawIds = req.getParameterValues("maNhanVienIds");
                if (rawIds != null) {
                    for (String s : rawIds) {
                        if (s != null && !s.trim().isEmpty()) {
                            try {
                                int parsed = Integer.parseInt(s.trim());
                                if (parsed > 0 && !maNvList.contains(parsed)) maNvList.add(parsed);
                            } catch (NumberFormatException ignored) {}
                        }
                    }
                }
                caRepo.moCa(maTK, money(req, "tienDauCa"), maNvList);
                session.setAttribute("caFlashSuccess", "Đã mở ca bán hàng & phân công " + maNvList.size() + " nhân viên đứng quầy thành công!");
                resp.sendRedirect(req.getContextPath() + "/ca-ban-hang");
                return;
            }

            int ca = id(req, "maCa");
            switch (action == null ? "" : action) {
                case "lapPhieu":
                    String loai = req.getParameter("loai");
                    caRepo.phieu(true, ca, maTK, loai, money(req, "soTien"), req.getParameter("noiDung"),
                            UUID.fromString(req.getParameter("maYeuCau")).toString(),
                            "THU".equals(loai) && "1".equals(req.getParameter("laTienCoc")));
                    session.setAttribute("caFlashSuccess", "Đã ghi nhận phiếu " + ("THU".equals(loai) ? "THU" : "CHI") + " vào két!");
                    resp.sendRedirect(req.getContextPath() + "/ca-ban-hang");
                    return;

                case "chot":
                case "chotVaDangXuat":
                    caRepo.chotCa(ca, maTK, money(req, "tienThucDem"), req.getParameter("ghiChu"));
                    if ("chotVaDangXuat".equals(action)) {
                        resp.sendRedirect(req.getContextPath() + "/logout");
                        return;
                    }
                    session.setAttribute("caFlashSuccess", "Đã chốt ca #" + ca + " thành công!");
                    if ("1".equals(req.getParameter("inBaoCao"))) {
                        resp.sendRedirect(req.getContextPath() + "/ca-ban-hang?maCa=" + ca + "&printReport=1");
                    } else {
                        resp.sendRedirect(req.getContextPath() + "/ca-ban-hang");
                    }
                    return;

                default:
                    throw new IllegalArgumentException("Thao tác ca không hợp lệ.");
            }
        } catch (SQLException ex) {
            session.setAttribute("caFlashError", ex.getMessage());
        } catch (Exception ex) {
            session.setAttribute("caFlashError", "Lỗi xử lý ca bán hàng: " + ex.getMessage());
        }

        resp.sendRedirect(req.getContextPath() + "/ca-ban-hang");
    }

    private static int id(HttpServletRequest req, String name) {
        String value = req.getParameter(name);
        if (value == null || !value.matches("[1-9][0-9]{0,9}")) {
            throw new IllegalArgumentException("Mã ca không hợp lệ.");
        }
        return Integer.parseInt(value);
    }

    private static BigDecimal money(HttpServletRequest req, String name) {
        String value = req.getParameter(name);
        if (value == null || !value.matches("[0-9]{1,16}")) {
            throw new IllegalArgumentException("Nhập số tiền VND nguyên, từ 0 trở lên.");
        }
        return new BigDecimal(value);
    }
}
