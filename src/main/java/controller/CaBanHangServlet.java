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
        TaiKhoan user = null;
        if (session != null) {
            try {
                Object cu = session.getAttribute("currentUser");
                if (cu instanceof TaiKhoan) user = (TaiKhoan) cu;
            } catch (IllegalStateException ignored) {}
        }
        if (user == null || user.getMaTK() == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        boolean isManager = user.isQuanLyCa();
        boolean migrationReady = caRepo.isMigrationReady();
        req.setAttribute("migrationReady", migrationReady);
        req.setAttribute("isManager", isManager);
        req.setAttribute("requestUuid", UUID.randomUUID().toString());
        req.setAttribute("autoPrintReport", "1".equals(req.getParameter("printReport")));

        String filterNgay = req.getParameter("filterNgay");
        String filterNvStr = req.getParameter("filterNv");
        String filterTrangThai = req.getParameter("filterTrangThai");
        String activeTab = req.getParameter("tab");
        if (activeTab == null || (!activeTab.equals("thuchi") && !activeTab.equals("history") && !activeTab.equals("orders"))) {
            activeTab = (filterNgay != null && !filterNgay.trim().isEmpty())
                    || (filterNvStr != null && !filterNvStr.trim().isEmpty())
                    || (filterTrangThai != null && !filterTrangThai.trim().isEmpty())
                    ? "history" : "orders";
        }
        req.setAttribute("activeTab", activeTab);
        req.setAttribute("filterNgay", filterNgay != null ? filterNgay.trim() : "");
        req.setAttribute("filterNv", filterNvStr != null ? filterNvStr.trim() : "");
        req.setAttribute("filterTrangThai", filterTrangThai != null ? filterTrangThai.trim() : "");

        if (migrationReady) {
            CaBanHang caDangMo = caRepo.getCaDangMo();
            CaBanHang caDuocBan = caRepo.caDuocBan(user);
            req.setAttribute("caDangMo", caDangMo);
            req.setAttribute("duocBanTrongCa", caDuocBan != null);

            Integer filterNvId = null;
            if (filterNvStr != null && filterNvStr.matches("[1-9][0-9]{0,9}")) {
                filterNvId = Integer.parseInt(filterNvStr);
            }

            List<CaBanHang> lichSuCa;
            CaBanHang caDangXem = null;
            String viewCaIdStr = req.getParameter("maCa");

            if (isManager) {
                lichSuCa = caRepo.getLichSuCaFiltered(30, filterNgay, filterNvId, filterTrangThai, null, null);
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

                caDangXem = caDangMo;
                if (viewCaIdStr != null && !viewCaIdStr.trim().isEmpty()) {
                    try {
                        CaBanHang found = caRepo.getById(Integer.parseInt(viewCaIdStr.trim()));
                        if (found != null) caDangXem = found;
                    } catch (NumberFormatException ignored) {}
                }

                List<CaBanHang> allRecent = caRepo.getLichSuCa(10, null);
                CaBanHang lastClosedCa = null;
                for (CaBanHang item : allRecent) {
                    if (!item.isDangMo()) {
                        lastClosedCa = item;
                        break;
                    }
                }
                req.setAttribute("lastClosedCa", lastClosedCa);
                long suggestedOpening = 1000000L;
                if (lastClosedCa != null && lastClosedCa.getTienGiuLai() != null) {
                    suggestedOpening = lastClosedCa.getTienGiuLai().longValue();
                }
                req.setAttribute("suggestedTienDauCa", suggestedOpening);
            } else {
                lichSuCa = caRepo.getLichSuCaFiltered(30, filterNgay, null, filterTrangThai, user.getMaTK(), null);
                caDangXem = caDuocBan;
                if (viewCaIdStr != null && !viewCaIdStr.trim().isEmpty()) {
                    try {
                        int reqMaCa = Integer.parseInt(viewCaIdStr.trim());
                        for (CaBanHang item : lichSuCa) {
                            if (item.getMaCa() != null && item.getMaCa() == reqMaCa) {
                                caDangXem = item;
                                break;
                            }
                        }
                    } catch (NumberFormatException ignored) {}
                }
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
            int soDonHoanTat = 0;
            int soDonChoTT = 0;
            int soDonHuy = 0;
            for (HoaDon hd : hoaDonTrongCa) {
                if ("Chờ thanh toán".equalsIgnoreCase(hd.getTrangThai())) soDonChoTT++;
                else if ("Đã hủy".equalsIgnoreCase(hd.getTrangThai())) soDonHuy++;
                else soDonHoanTat++;
            }

            List<java.util.Map<String, Object>> deNghiList = java.util.Collections.emptyList();
            int soDeNghiCho = 0;
            try {
                if (caDangXem != null && caDangXem.getMaCa() != null) {
                    deNghiList = caRepo.deNghi(caDangXem.getMaCa());
                    for (java.util.Map<String, Object> dn : deNghiList) {
                        if ("CHO".equals(dn.get("TrangThai"))) soDeNghiCho++;
                    }
                    req.setAttribute("donCho", caRepo.getDonCho(caDangXem.getMaCa()));
                }
            } catch (SQLException ex) {
                throw new ServletException(ex);
            }

            req.setAttribute("caDangXem", caDangXem);
            req.setAttribute("lichSuCa", lichSuCa);
            req.setAttribute("giaoDichList", giaoDichList);
            req.setAttribute("thuChiList", thuChiList);
            req.setAttribute("hoaDonTrongCa", hoaDonTrongCa);
            req.setAttribute("soDonHoanTat", soDonHoanTat);
            req.setAttribute("soDonChoTT", soDonChoTT);
            req.setAttribute("soDonHuy", soDonHuy);
            req.setAttribute("deNghiList", deNghiList);
            req.setAttribute("soDeNghiCho", soDeNghiCho);
        }

        if (session != null) {
            try {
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
            } catch (IllegalStateException ignored) {}
        }

        req.getRequestDispatcher("/ca-ban-hang/view.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        HttpSession session = req.getSession(false);
        TaiKhoan user = null;
        if (session != null) {
            try {
                Object cu = session.getAttribute("currentUser");
                if (cu instanceof TaiKhoan) user = (TaiKhoan) cu;
            } catch (IllegalStateException ignored) {}
        }
        if (user == null || user.getMaTK() == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String action = req.getParameter("action");
        int maTK = user.getMaTK();
        String redirectSuffix = "";

        try {
            // Nhân viên đang được phân công trong ca có quyền gửi đề nghị Thu / Chi để Quản lý duyệt
            if ("deNghiPhieu".equals(action)) {
                int ca = id(req, "maCa");
                CaBanHang caDuocBan = caRepo.caDuocBan(user);
                if (caDuocBan == null || caDuocBan.getMaCa() == null || caDuocBan.getMaCa() != ca) {
                    throw new IllegalArgumentException("Bạn không được phân công trong ca đang mở này để gửi đề nghị.");
                }
                String loai = req.getParameter("loai");
                caRepo.phieu(false, ca, maTK, loai, money(req, "soTien"), req.getParameter("noiDung"),
                        UUID.fromString(req.getParameter("maYeuCau")).toString(), false);
                session.setAttribute("caFlashSuccess", "Đã gửi đề nghị phiếu " + ("THU".equals(loai) ? "THU" : "CHI") + " — chờ Quản lý duyệt!");
                resp.sendRedirect(req.getContextPath() + "/ca-ban-hang?tab=thuchi");
                return;
            }

            if (!user.isQuanLyCa()) {
                session.setAttribute("caFlashError", "Chỉ Quản lý (Admin) mới có quyền thực hiện thao tác ca này!");
                resp.sendRedirect(req.getContextPath() + "/ca-ban-hang");
                return;
            }

            if ("moCa".equals(action)) {
                boolean tuDungQuay = "self".equals(req.getParameter("cheDoPhanCong"));
                List<Integer> maNvList = parseNvIds(req.getParameterValues("maNhanVienIds"));
                String tenCa = req.getParameter("tenCa");
                caRepo.moCa(maTK, tenCa, money(req, "tienDauCa"), maNvList, tuDungQuay);
                String msg = (tuDungQuay || maNvList.isEmpty())
                        ? "Đã mở " + (tenCa != null && !tenCa.trim().isEmpty() ? tenCa.trim() : "ca bán hàng") + " (Quản lý tự đứng quầy) thành công!"
                        : "Đã mở " + (tenCa != null && !tenCa.trim().isEmpty() ? tenCa.trim() : "ca bán hàng") + " & phân công " + maNvList.size() + " nhân viên đứng quầy!";
                session.setAttribute("caFlashSuccess", msg);
                resp.sendRedirect(req.getContextPath() + "/ca-ban-hang");
                return;
            }

            int ca = id(req, "maCa");
            switch (action == null ? "" : action) {
                case "capNhatNhanVien":
                    boolean tuDungQuay = "self".equals(req.getParameter("cheDoPhanCong"));
                    List<Integer> maNvList = parseNvIds(req.getParameterValues("maNhanVienIds"));
                    caRepo.capNhatNhanVienCa(ca, maNvList, tuDungQuay);
                    String msgNv = (tuDungQuay || maNvList.isEmpty())
                            ? "Đã chuyển ca #" + ca + " sang Quản lý tự đứng quầy!"
                            : "Đã cập nhật lại " + maNvList.size() + " nhân viên đứng ca #" + ca + "!";
                    session.setAttribute("caFlashSuccess", msgNv);
                    resp.sendRedirect(req.getContextPath() + "/ca-ban-hang");
                    return;

                case "lapPhieu":
                    redirectSuffix = "?tab=thuchi";
                    String loai = req.getParameter("loai");
                    caRepo.phieu(true, ca, maTK, loai, money(req, "soTien"), req.getParameter("noiDung"),
                            UUID.fromString(req.getParameter("maYeuCau")).toString(),
                            "THU".equals(loai) && "1".equals(req.getParameter("laTienCoc")));
                    session.setAttribute("caFlashSuccess", "THU".equals(loai)
                            ? "Đã ghi nhận phiếu THU vào két!"
                            : "Đã ghi nhận phiếu CHI xuất khỏi két!");
                    resp.sendRedirect(req.getContextPath() + "/ca-ban-hang?tab=thuchi");
                    return;

                case "duyetPhieu":
                    redirectSuffix = "?tab=thuchi";
                    String maYeuCau = UUID.fromString(req.getParameter("maYeuCau")).toString();
                    boolean chapNhan = "1".equals(req.getParameter("chapNhan"));
                    caRepo.duyet(ca, maTK, maYeuCau, chapNhan);
                    session.setAttribute("caFlashSuccess", chapNhan
                            ? "Đã duyệt và ghi nhận phiếu thu/chi vào sổ két!"
                            : "Đã từ chối đề nghị phiếu thu/chi.");
                    resp.sendRedirect(req.getContextPath() + "/ca-ban-hang?tab=thuchi");
                    return;

                case "chot":
                case "chotVaDangXuat":
                    BigDecimal tienThucDem = money(req, "tienThucDem");
                    String giuLaiStr = req.getParameter("tienGiuLai");
                    BigDecimal tienNop = null;
                    if (giuLaiStr != null && !giuLaiStr.trim().isEmpty()) {
                        BigDecimal tienGiuLai = money(req, "tienGiuLai");
                        if (tienGiuLai.compareTo(tienThucDem) > 0) {
                            throw new IllegalArgumentException("Tiền giữ lại két cho ca sau không được lớn hơn tiền mặt thực đếm.");
                        }
                        tienNop = tienThucDem.subtract(tienGiuLai);
                    }
                    caRepo.chotCa(ca, maTK, tienThucDem, tienNop, req.getParameter("ghiChu"));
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

        resp.sendRedirect(req.getContextPath() + "/ca-ban-hang" + redirectSuffix);
    }

    private static List<Integer> parseNvIds(String[] rawIds) {
        List<Integer> list = new ArrayList<>();
        if (rawIds != null) {
            for (String s : rawIds) {
                if (s != null && !s.trim().isEmpty()) {
                    try {
                        int parsed = Integer.parseInt(s.trim());
                        if (parsed > 0 && !list.contains(parsed)) list.add(parsed);
                    } catch (NumberFormatException ignored) {}
                }
            }
        }
        return list;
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
