package controller;

import entity.DinhDang;
import entity.Phim;
import entity.PhongChieu;
import entity.SuatChieu;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import repository.DinhDangRepository;
import repository.PhimRepository;
import repository.PhongChieuRepository;
import repository.SuatChieuRepository;

import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.format.DateTimeParseException;
import java.util.List;

@WebServlet(name = "SuatChieuServlet", value = {
        "/suat-chieu",
        "/suat-chieu/",
        "/suat-chieu/view",
        "/suat-chieu/detail",
        "/suat-chieu/view-update",
        "/suat-chieu/add",
        "/suat-chieu/update",
        "/suat-chieu/cancel"
})
public class SuatChieuServlet extends HttpServlet {

    private final SuatChieuRepository suatChieuRepo = new SuatChieuRepository();
    private final PhimRepository phimRepo = new PhimRepository();
    private final PhongChieuRepository phongChieuRepo = new PhongChieuRepository();
    private final DinhDangRepository dinhDangRepo = new DinhDangRepository();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        if ("getBookedSlotsByDate".equalsIgnoreCase(action)) {
            resp.setContentType("application/json;charset=UTF-8");
            String ngayStr = trimParam(req, "ngayChieu");
            LocalDate ngay = null;
            try {
                if (!ngayStr.isEmpty()) ngay = LocalDate.parse(ngayStr);
            } catch (DateTimeParseException ignored) {}
            if (ngay == null) {
                resp.getWriter().write("{}");
                return;
            }
            List<SuatChieu> dayList = suatChieuRepo.getByNgay(ngay);
            java.util.Map<Integer, List<SuatChieu>> byRoom = new java.util.LinkedHashMap<>();
            for (SuatChieu sc : dayList) {
                if (sc.getPhongChieu() == null) continue;
                byRoom.computeIfAbsent(sc.getPhongChieu().getMaPhong(), k -> new java.util.ArrayList<>()).add(sc);
            }
            StringBuilder sb = new StringBuilder("{");
            int rIdx = 0;
            for (java.util.Map.Entry<Integer, List<SuatChieu>> entry : byRoom.entrySet()) {
                if (rIdx++ > 0) sb.append(",");
                sb.append("\"").append(entry.getKey()).append("\":[");
                List<SuatChieu> rSlots = entry.getValue();
                for (int i = 0; i < rSlots.size(); i++) {
                    SuatChieu sc = rSlots.get(i);
                    if (i > 0) sb.append(",");
                    String sStart = sc.getGioBatDau() != null ? sc.getGioBatDau().toString().substring(0, 5) : "";
                    String sEnd = sc.getGioKetThuc() != null ? sc.getGioKetThuc().toString().substring(0, 5) : "";
                    String tenPhim = (sc.getPhim() != null && sc.getPhim().getTenPhim() != null)
                            ? sc.getPhim().getTenPhim().replace("\"", "\\\"") : "";
                    sb.append("{\"start\":\"").append(sStart).append("\",\"end\":\"").append(sEnd)
                      .append("\",\"movie\":\"").append(tenPhim).append("\"}");
                }
                sb.append("]");
            }
            sb.append("}");
            resp.getWriter().write(sb.toString());
            return;
        }
        if ("getCommonFormats".equalsIgnoreCase(action)) {
            resp.setContentType("application/json;charset=UTF-8");
            Integer maPhimId = parseIntOrNull(req.getParameter("maPhim"));
            Integer maPhongId = parseIntOrNull(req.getParameter("maPhong"));
            List<DinhDang> list = dinhDangRepo.getCommonFormats(maPhimId, maPhongId);
            StringBuilder sb = new StringBuilder("[");
            for (int i = 0; i < list.size(); i++) {
                DinhDang dd = list.get(i);
                if (i > 0) sb.append(",");
                BigDecimal phuThu = dd.getPhuThu() != null ? dd.getPhuThu() : BigDecimal.ZERO;
                sb.append("{\"maDinhDang\":").append(dd.getMaDinhDang())
                  .append(",\"tenDinhDang\":\"").append(dd.getTenDinhDang() != null ? dd.getTenDinhDang().replace("\"", "\\\"") : "").append("\"")
                  .append(",\"phuThu\":").append(phuThu)
                  .append("}");
            }
            sb.append("]");
            resp.getWriter().write(sb.toString());
            return;
        }

        String uri = req.getRequestURI();
        if (uri.contains("cancel")) {
            handleCancel(req, resp);
            return;
        }

        if (uri.contains("view-update")) {
            String idStr = req.getParameter("id");
            if (idStr != null && !idStr.trim().isEmpty()) {
                try {
                    int id = Integer.parseInt(idStr.trim());
                    SuatChieu sc = suatChieuRepo.getOne(id);
                    if (sc != null) {
                        int bookedCount = suatChieuRepo.getBookedSeatIds(id).size();
                        if (bookedCount > 0) {
                            req.setAttribute("errorMessage", "Suất chiếu " + sc.getMaSuatFormatted()
                                    + " đã có " + bookedCount + " vé được đặt/bán, không thể chỉnh sửa lịch chiếu!");
                        } else {
                            req.setAttribute("scUpdate", sc);
                            req.setAttribute("openModal", "update");
                        }
                    }
                } catch (NumberFormatException ignored) {}
            }
            renderView(req, resp);
            return;
        }

        if (uri.contains("detail")) {
            String idStr = req.getParameter("id");
            if (idStr != null && !idStr.trim().isEmpty()) {
                try {
                    int id = Integer.parseInt(idStr.trim());
                    SuatChieu sc = suatChieuRepo.getOne(id);
                    if (sc != null) {
                        req.setAttribute("scDetail", sc);
                        req.setAttribute("openModal", "detail");
                    }
                } catch (NumberFormatException ignored) {}
            }
            renderView(req, resp);
            return;
        }

        renderView(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String uri = req.getRequestURI();
        if (uri.contains("add")) {
            saveSuatChieu(req, resp, false);
        } else if (uri.contains("update")) {
            saveSuatChieu(req, resp, true);
        } else if (uri.contains("cancel")) {
            handleCancel(req, resp);
        }
    }

    private void handleCancel(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String idStr = req.getParameter("id");
        String lyDo = req.getParameter("lyDo");
        if (idStr != null && !idStr.trim().isEmpty()) {
            try {
                int id = Integer.parseInt(idStr.trim());
                int bookedCount = suatChieuRepo.getBookedSeatIds(id).size();
                if (bookedCount > 0) {
                    SuatChieu sc = suatChieuRepo.getOne(id);
                    String code = sc != null ? sc.getMaSuatFormatted() : ("SC" + id);
                    req.getSession(true).setAttribute("flashWarning",
                            "Suất chiếu " + code + " đã có " + bookedCount + " vé được đặt/bán, không thể hủy lịch chiếu!");
                } else {
                    suatChieuRepo.cancel(id, lyDo);
                    req.getSession(true).setAttribute("flashSuccess", "Đã hủy suất chiếu thành công!");
                }
            } catch (NumberFormatException ignored) {}
        }
        resp.sendRedirect(req.getContextPath() + "/suat-chieu/view");
    }

    private void renderView(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        suatChieuRepo.dongBoTrangThaiQuaGio();
        String maPhim = trimParam(req, "maPhim");
        String maPhong = trimParam(req, "maPhong");
        String dinhDang = trimParam(req, "dinhDang");
        String trangThai = trimParam(req, "trangThai");
        String tuNgayStr = trimParam(req, "tuNgay");
        String denNgayStr = trimParam(req, "denNgay");
        String keyword = trimParam(req, "keyword");
        boolean allDates = "1".equals(trimParam(req, "allDates")) || "true".equalsIgnoreCase(trimParam(req, "allDates"));

        LocalDate tuNgay = null;
        LocalDate denNgay = null;
        try {
            if (!tuNgayStr.isEmpty()) tuNgay = LocalDate.parse(tuNgayStr);
            if (!denNgayStr.isEmpty()) denNgay = LocalDate.parse(denNgayStr);
        } catch (DateTimeParseException ignored) {}

        // Mặc định lọc theo ngày hiện tại nếu người dùng không chọn ngày/bộ lọc khác và không bấm "Tất cả ngày"
        boolean hasFilter = !maPhim.isEmpty() || !maPhong.isEmpty() || !dinhDang.isEmpty()
                || !trangThai.isEmpty() || tuNgay != null || denNgay != null || !keyword.isEmpty();

        if (!hasFilter && !allDates) {
            LocalDate today = LocalDate.now();
            tuNgay = today;
            denNgay = today;
            tuNgayStr = today.toString();
            denNgayStr = today.toString();
            hasFilter = true;
        }

        List<SuatChieu> list;
        if (hasFilter) {
            list = suatChieuRepo.filter(maPhim, maPhong, dinhDang, trangThai, tuNgay, denNgay, keyword);
        } else {
            list = suatChieuRepo.getAll();
        }

        // Phân trang (Pagination) - Mặc định 10 suất chiếu / 1 trang
        int pageSize = 10;
        String pageSizeParam = trimParam(req, "pageSize");
        if (!pageSizeParam.isEmpty()) {
            try {
                int ps = Integer.parseInt(pageSizeParam);
                if (ps > 0 && ps <= 100) {
                    pageSize = ps;
                }
            } catch (NumberFormatException ignored) {}
        }

        int totalItems = list.size();
        int totalPages = (int) Math.ceil((double) totalItems / pageSize);
        if (totalPages <= 0) totalPages = 1;

        int currentPage = 1;
        String pageParam = trimParam(req, "page");
        if (!pageParam.isEmpty()) {
            try {
                currentPage = Integer.parseInt(pageParam);
            } catch (NumberFormatException ignored) {}
        }
        if (currentPage < 1) currentPage = 1;
        if (currentPage > totalPages) currentPage = totalPages;

        int fromIndex = (currentPage - 1) * pageSize;
        int toIndex = Math.min(fromIndex + pageSize, totalItems);

        List<SuatChieu> pagedList = (totalItems > 0 && fromIndex < totalItems)
                ? list.subList(fromIndex, toIndex)
                : java.util.Collections.emptyList();

        // Tính toán 5 chỉ số thống kê cards
        int total = 0;
        int active = 0;
        int upcoming = 0;
        int cancelled = 0;

        List<SuatChieu> allList = suatChieuRepo.getAll();
        for (SuatChieu sc : allList) {
            total++;
            String st = sc.getTrangThai();
            if ("Đang mở bán".equalsIgnoreCase(st)) {
                active++;
            } else if ("Sắp diễn ra".equalsIgnoreCase(st)) {
                upcoming++;
            } else if ("Đã hủy".equalsIgnoreCase(st)) {
                cancelled++;
            }
        }

        req.setAttribute("listSuatChieu", pagedList);
        req.setAttribute("allSuatChieu", list);
        req.setAttribute("currentPage", currentPage);
        req.setAttribute("totalPages", totalPages);
        req.setAttribute("pageSize", pageSize);
        req.setAttribute("totalItems", totalItems);
        req.setAttribute("fromIndex", totalItems > 0 ? (fromIndex + 1) : 0);
        req.setAttribute("toIndex", toIndex);
        List<Phim> allPhim = phimRepo.getAll();
        List<Phim> listPhimDangChieu = new java.util.ArrayList<>();
        for (Phim p : allPhim) {
            if (p.getTrangThai() != null && "Đang chiếu".equalsIgnoreCase(p.getTrangThai().trim())) {
                listPhimDangChieu.add(p);
            }
        }

        List<PhongChieu> listPhong = phongChieuRepo.getAll();
        java.util.Map<Integer, String> mapPhongDinhDang = new java.util.HashMap<>();
        for (PhongChieu pc : listPhong) {
            List<DinhDang> dds = dinhDangRepo.getByPhong(pc.getMaPhong());
            if (!dds.isEmpty()) {
                StringBuilder sbDd = new StringBuilder();
                for (int i = 0; i < dds.size(); i++) {
                    if (i > 0) sbDd.append(", ");
                    sbDd.append(dds.get(i).getTenDinhDang());
                }
                mapPhongDinhDang.put(pc.getMaPhong(), sbDd.toString());
            }
        }

        req.setAttribute("listPhim", allPhim);
        req.setAttribute("listPhimDangChieu", listPhimDangChieu);
        req.setAttribute("listPhong", listPhong);
        req.setAttribute("mapPhongDinhDang", mapPhongDinhDang);
        req.setAttribute("listDinhDang", dinhDangRepo.getAll());
        req.setAttribute("todayStr", LocalDate.now().toString());

        jakarta.servlet.http.HttpSession httpSession = req.getSession(false);
        if (httpSession != null) {
            Object fs = httpSession.getAttribute("flashSuccess");
            if (fs != null) {
                req.setAttribute("flashSuccess", fs.toString());
                httpSession.removeAttribute("flashSuccess");
            }
            Object fw = httpSession.getAttribute("flashWarning");
            if (fw != null) {
                req.setAttribute("flashWarning", fw.toString());
                httpSession.removeAttribute("flashWarning");
            }
        }

        req.setAttribute("statTotal", total);
        req.setAttribute("statActive", active);
        req.setAttribute("statUpcoming", upcoming);
        req.setAttribute("statCancelled", cancelled);
        req.setAttribute("statRate", "85%");

        req.setAttribute("filterMaPhim", maPhim);
        req.setAttribute("filterMaPhong", maPhong);
        req.setAttribute("filterDinhDang", dinhDang);
        req.setAttribute("filterTrangThai", trangThai);
        req.setAttribute("filterTuNgay", tuNgayStr);
        req.setAttribute("filterDenNgay", denNgayStr);
        req.setAttribute("filterAllDates", allDates);
        req.setAttribute("filterKeyword", keyword);
        req.setAttribute("bookedCountMap", suatChieuRepo.getBookedCountsMap());

        req.getRequestDispatcher("/suat-chieu/view.jsp").forward(req, resp);
    }

    private void saveSuatChieu(HttpServletRequest req, HttpServletResponse resp, boolean isUpdate)
            throws ServletException, IOException {
        if (!isUpdate) {
            saveBatchSuatChieu(req, resp);
            return;
        }
        String idStr = trimParam(req, "maSuat");
        String maPhim = trimParam(req, "maPhim");
        String maPhong = trimParam(req, "maPhong");
        String dinhDang = trimParam(req, "dinhDang");
        String ngayChieuStr = trimParam(req, "ngayChieu");
        String gioBatDauStr = trimParam(req, "gioBatDau");
        String giaVeStr = trimParam(req, "giaVeCoBan");
        String trangThai = trimParam(req, "trangThai");
        String thoiGianDonDepStr = trimParam(req, "thoiGianDonDep");
        int thoiGianDonDep = 15;
        if (!thoiGianDonDepStr.isEmpty()) {
            try {
                int dd = Integer.parseInt(thoiGianDonDepStr);
                if (dd >= 0 && dd <= 120) {
                    thoiGianDonDep = dd;
                }
            } catch (NumberFormatException ignored) {}
        }

        if (dinhDang.isEmpty()) dinhDang = "2D";
        if (trangThai.isEmpty()) trangThai = "Đang mở bán";

        String error = null;
        if (maPhim.isEmpty() || maPhong.isEmpty() || ngayChieuStr.isEmpty() || gioBatDauStr.isEmpty()) {
            error = "Vui lòng nhập đầy đủ các trường thông tin bắt buộc (*)!";
        }

        Integer maSuat = null;
        if (isUpdate) {
            try {
                maSuat = Integer.parseInt(idStr);
            } catch (NumberFormatException e) {
                error = "Mã suất chiếu không hợp lệ!";
            }
        }

        if (error == null && isUpdate && maSuat != null) {
            int bookedCount = suatChieuRepo.getBookedSeatIds(maSuat).size();
            if (bookedCount > 0) {
                error = "Suất chiếu đã có " + bookedCount + " vé được đặt/bán, không được phép chỉnh sửa thông tin lịch chiếu!";
            }
        }

        LocalDate ngayChieu = null;
        LocalTime gioBatDau = null;
        LocalTime gioKetThuc = null;

        LocalDate today = LocalDate.now();
        LocalTime now = LocalTime.now();

        if (error == null) {
            try {
                ngayChieu = LocalDate.parse(ngayChieuStr);
                if (ngayChieu.isBefore(today)) {
                    error = "Không thể xếp suất chiếu cho ngày trong quá khứ (" + ngayChieu + ")!";
                }
            } catch (DateTimeParseException e) {
                error = "Định dạng ngày chiếu không hợp lệ (yyyy-MM-dd)!";
            }
        }

        if (error == null) {
            try {
                if (gioBatDauStr.length() == 5) {
                    gioBatDauStr += ":00";
                }
                gioBatDau = LocalTime.parse(gioBatDauStr);
                if (ngayChieu.isEqual(today) && !gioBatDau.isAfter(now)) {
                    error = "Giờ bắt đầu (" + gioBatDauStr.substring(0, 5) + ") đã qua so với hiện tại! Vui lòng chọn giờ chiếu ở tương lai.";
                }
            } catch (DateTimeParseException e) {
                error = "Định dạng giờ bắt đầu không hợp lệ (HH:mm)!";
            }
        }

        BigDecimal giaVeCoBan = BigDecimal.valueOf(50000);
        if (error == null && !giaVeStr.isEmpty()) {
            try {
                giaVeCoBan = parseGiaVe(giaVeStr);
                if (giaVeCoBan.compareTo(BigDecimal.ZERO) <= 0) {
                    error = "Giá vé cơ bản phải lớn hơn 0đ!";
                }
            } catch (Exception e) {
                error = "Giá vé cơ bản không hợp lệ!";
            }
        }

        Phim phim = null;
        PhongChieu phong = null;

        if (error == null) {
            phim = phimRepo.getOne(maPhim);
            phong = phongChieuRepo.getById(maPhong);

            if (phim == null) {
                error = "Phim đã chọn không tồn tại!";
            } else if (phong == null) {
                error = "Phòng chiếu đã chọn không tồn tại!";
            } else {
                String ttPhim = phim.getTrangThai() != null ? phim.getTrangThai().trim() : "";
                if (!"Đang chiếu".equalsIgnoreCase(ttPhim)) {
                    error = "Không thể xếp suất chiếu cho phim '" + phim.getTenPhim()
                            + "' vì phim đang ở trạng thái [" + (ttPhim.isEmpty() ? "Không xác định" : ttPhim)
                            + "]. Chỉ được chọn phim Đang chiếu!";
                } else if (phim.getNgayKhoiChieu() != null && ngayChieu.isBefore(phim.getNgayKhoiChieu())) {
                    error = "Ngày chiếu (" + ngayChieu + ") không được trước ngày khởi chiếu của phim (" + phim.getNgayKhoiChieu() + ")!";
                } else if (phim.getNgayKetThuc() != null && ngayChieu.isAfter(phim.getNgayKetThuc())) {
                    error = "Ngày chiếu (" + ngayChieu + ") không được sau ngày kết thúc của phim (" + phim.getNgayKetThuc() + ")!";
                }
            }
        }

        if (error == null && phim != null && gioBatDau != null) {
            int tongPhut = phim.getThoiLuong() + thoiGianDonDep;
            gioKetThuc = gioBatDau.plusMinutes(tongPhut);
        }

        if (error == null && phim != null && phong != null) {
            List<DinhDang> common = dinhDangRepo.getCommonFormats(phim.getMaPhim(), phong.getMaPhong());
            boolean hopLe = false;
            for (DinhDang dd : common) {
                if (dinhDang.equalsIgnoreCase(dd.getTenDinhDang())) {
                    hopLe = true;
                    break;
                }
            }
            if (!hopLe) {
                error = "Định dạng '" + dinhDang + "' không được phim và phòng đã chọn hỗ trợ.";
            }
        }

        if (error == null) {
            synchronized (SuatChieuServlet.class) {
                boolean trungLich = suatChieuRepo.checkTrungLich(maPhong, ngayChieu, gioBatDau, gioKetThuc, maSuat);
                if (trungLich) {
                    error = "Phòng '" + phong.getTenPhong() + "' đã có suất chiếu khác trong khung giờ "
                            + gioBatDau + " - " + gioKetThuc + " ngày " + ngayChieu + "!";
                } else {
                    SuatChieu sc = isUpdate ? suatChieuRepo.getOne(maSuat) : new SuatChieu();
                    if (isUpdate && sc == null) {
                        req.setAttribute("errorMessage", "Suất chiếu không tồn tại hoặc đã bị xóa ở tab khác!");
                        renderView(req, resp);
                        return;
                    }
                    if (isUpdate && maSuat != null) {
                        int latestBooked = suatChieuRepo.getBookedSeatIds(maSuat).size();
                        if (latestBooked > 0) {
                            req.setAttribute("errorMessage", "Suất chiếu vừa có " + latestBooked + " vé được đặt/bán nên không thể lưu chỉnh sửa!");
                            renderView(req, resp);
                            return;
                        }
                    }
                    if (sc == null) sc = new SuatChieu();

                    // Tự động tính trạng thái theo ngày/giờ chiếu (giữ nguyên nếu đã hủy)
                    String trangThaiTuDong;
                    if (isUpdate && "Đã hủy".equalsIgnoreCase(sc.getTrangThai())) {
                        trangThaiTuDong = "Đã hủy";
                    } else if (ngayChieu.isAfter(today)) {
                        trangThaiTuDong = "Sắp diễn ra";
                    } else {
                        trangThaiTuDong = "Đang mở bán";
                    }

                    sc.setPhim(phim);
                    sc.setPhongChieu(phong);
                    sc.setDinhDang(dinhDang);
                    sc.setNgayChieu(ngayChieu);
                    sc.setGioBatDau(gioBatDau);
                    sc.setGioKetThuc(gioKetThuc);
                    sc.setGiaVeCoBan(giaVeCoBan);
                    sc.setTrangThai(trangThaiTuDong);

                    if (isUpdate) {
                        suatChieuRepo.update(sc);
                    } else {
                        suatChieuRepo.add(sc);
                    }

                    resp.sendRedirect(req.getContextPath() + "/suat-chieu/view");
                    return;
                }
            }
        }

        SuatChieu formSc = new SuatChieu();
        formSc.setMaSuat(maSuat);
        formSc.setPhim(phim);
        formSc.setPhongChieu(phong);
        formSc.setDinhDang(dinhDang);
        formSc.setNgayChieu(ngayChieu);
        formSc.setGioBatDau(gioBatDau);
        formSc.setGioKetThuc(gioKetThuc);
        formSc.setGiaVeCoBan(giaVeCoBan);
        formSc.setTrangThai(trangThai);

        req.setAttribute("errorMessage", error);
        req.setAttribute("formSc", formSc);
        req.setAttribute("rawMaPhim", maPhim);
        req.setAttribute("rawMaPhong", maPhong);
        req.setAttribute("rawNgayChieu", ngayChieuStr);
        req.setAttribute("rawGioBatDau", gioBatDauStr);
        req.setAttribute("rawThoiGianDonDep", thoiGianDonDep);
        req.setAttribute("openModal", isUpdate ? "update" : "add");
        renderView(req, resp);
    }

    private void saveBatchSuatChieu(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String maPhim = trimParam(req, "maPhim");
        String dinhDang = trimParam(req, "dinhDang");
        String ngayChieuStr = trimParam(req, "ngayChieu");
        String giaVeStr = trimParam(req, "giaVeCoBan");
        String thoiGianDonDepStr = trimParam(req, "thoiGianDonDep");
        int thoiGianDonDep = 15;
        if (!thoiGianDonDepStr.isEmpty()) {
            try {
                int dd = Integer.parseInt(thoiGianDonDepStr);
                if (dd >= 0 && dd <= 120) thoiGianDonDep = dd;
            } catch (NumberFormatException ignored) {}
        }

        if (dinhDang.isEmpty()) dinhDang = "2D";

        String[] phongParams = req.getParameterValues("maPhong");
        java.util.List<String> listMaPhong = new java.util.ArrayList<>();
        if (phongParams != null) {
            for (String p : phongParams) {
                if (p != null && !p.trim().isEmpty() && !listMaPhong.contains(p.trim())) {
                    listMaPhong.add(p.trim());
                }
            }
        }

        String[] gioParams = req.getParameterValues("gioBatDau");
        String gioListStr = trimParam(req, "gioBatDauList");
        java.util.List<String> listGioStr = new java.util.ArrayList<>();
        if (gioParams != null) {
            for (String g : gioParams) {
                if (g != null && !g.trim().isEmpty()) {
                    for (String part : g.split(",")) {
                        String t = part.trim();
                        if (!t.isEmpty() && !listGioStr.contains(t)) listGioStr.add(t);
                    }
                }
            }
        }
        if (!gioListStr.isEmpty()) {
            for (String part : gioListStr.split(",")) {
                String t = part.trim();
                if (!t.isEmpty() && !listGioStr.contains(t)) listGioStr.add(t);
            }
        }

        String error = null;
        if (maPhim.isEmpty() || listMaPhong.isEmpty() || ngayChieuStr.isEmpty() || listGioStr.isEmpty()) {
            error = "Vui lòng chọn Phim, ít nhất 1 Phòng chiếu, Ngày chiếu và ít nhất 1 Khung giờ bắt đầu (*)!";
        }

        LocalDate today = LocalDate.now();
        LocalTime now = LocalTime.now();
        LocalDate ngayChieu = null;
        if (error == null) {
            try {
                ngayChieu = LocalDate.parse(ngayChieuStr);
                if (ngayChieu.isBefore(today)) {
                    error = "Không thể xếp suất chiếu cho ngày trong quá khứ (" + ngayChieu + ")!";
                }
            } catch (DateTimeParseException e) {
                error = "Định dạng ngày chiếu không hợp lệ (yyyy-MM-dd)!";
            }
        }

        BigDecimal giaVeCoBan = BigDecimal.valueOf(50000);
        if (error == null && !giaVeStr.isEmpty()) {
            try {
                giaVeCoBan = parseGiaVe(giaVeStr);
                if (giaVeCoBan.compareTo(BigDecimal.ZERO) <= 0) {
                    error = "Giá vé cơ bản phải lớn hơn 0đ!";
                }
            } catch (Exception e) {
                error = "Giá vé cơ bản không hợp lệ!";
            }
        }

        Phim phim = null;
        if (error == null) {
            phim = phimRepo.getOne(maPhim);
            if (phim == null) {
                error = "Phim đã chọn không tồn tại!";
            } else {
                String ttPhim = phim.getTrangThai() != null ? phim.getTrangThai().trim() : "";
                if (!"Đang chiếu".equalsIgnoreCase(ttPhim)) {
                    error = "Không thể xếp suất chiếu cho phim '" + phim.getTenPhim()
                            + "' vì phim đang ở trạng thái [" + (ttPhim.isEmpty() ? "Không xác định" : ttPhim)
                            + "]. Chỉ được chọn phim Đang chiếu!";
                } else if (phim.getNgayKhoiChieu() != null && ngayChieu.isBefore(phim.getNgayKhoiChieu())) {
                    error = "Ngày chiếu (" + ngayChieu + ") không được trước ngày khởi chiếu của phim (" + phim.getNgayKhoiChieu() + ")!";
                } else if (phim.getNgayKetThuc() != null && ngayChieu.isAfter(phim.getNgayKetThuc())) {
                    error = "Ngày chiếu (" + ngayChieu + ") không được sau ngày kết thúc của phim (" + phim.getNgayKetThuc() + ")!";
                }
            }
        }

        java.util.List<LocalTime> listGioBatDau = new java.util.ArrayList<>();
        if (error == null) {
            for (String gs : listGioStr) {
                try {
                    String normalized = gs.length() == 5 ? gs + ":00" : gs;
                    listGioBatDau.add(LocalTime.parse(normalized));
                } catch (DateTimeParseException e) {
                    error = "Định dạng giờ bắt đầu không hợp lệ (" + gs + ")!";
                    break;
                }
            }
        }

        if (error == null) {
            int createdCount = 0;
            java.util.List<String> skippedDetails = new java.util.ArrayList<>();
            int tongPhut = phim.getThoiLuong() + thoiGianDonDep;

            synchronized (SuatChieuServlet.class) {
                for (String pId : listMaPhong) {
                    PhongChieu phong = phongChieuRepo.getById(pId);
                    if (phong == null) {
                        skippedDetails.add("Phòng #" + pId + " (không tồn tại)");
                        continue;
                    }

                    List<DinhDang> common = dinhDangRepo.getCommonFormats(phim.getMaPhim(), phong.getMaPhong());
                    boolean hopLe = false;
                    for (DinhDang dd : common) {
                        if (dinhDang.equalsIgnoreCase(dd.getTenDinhDang())) {
                            hopLe = true;
                            break;
                        }
                    }
                    if (!hopLe) {
                        skippedDetails.add(phong.getTenPhong() + " (không hỗ trợ " + dinhDang + ")");
                        continue;
                    }

                    for (LocalTime gioBatDau : listGioBatDau) {
                        String gioFmt = gioBatDau.toString().substring(0, 5);
                        if (ngayChieu.isEqual(today) && !gioBatDau.isAfter(now)) {
                            skippedDetails.add(phong.getTenPhong() + " - " + gioFmt + " (đã qua giờ)");
                            continue;
                        }
                        LocalTime gioKetThuc = gioBatDau.plusMinutes(tongPhut);
                        boolean trungLich = suatChieuRepo.checkTrungLich(phong.getMaPhong(), ngayChieu, gioBatDau, gioKetThuc, null);
                        if (trungLich) {
                            skippedDetails.add(phong.getTenPhong() + " - " + gioFmt + " (trùng lịch)");
                            continue;
                        }

                        SuatChieu sc = new SuatChieu();
                        sc.setPhim(phim);
                        sc.setPhongChieu(phong);
                        sc.setDinhDang(dinhDang);
                        sc.setNgayChieu(ngayChieu);
                        sc.setGioBatDau(gioBatDau);
                        sc.setGioKetThuc(gioKetThuc);
                        sc.setGiaVeCoBan(giaVeCoBan);
                        sc.setTrangThai(ngayChieu.isAfter(today) ? "Sắp diễn ra" : "Đang mở bán");
                        if (suatChieuRepo.add(sc)) {
                            createdCount++;
                        }
                    }
                }
            }

            if (createdCount == 0) {
                error = "Không tạo được suất chiếu nào! Chi tiết: " + String.join("; ", skippedDetails);
            } else {
                jakarta.servlet.http.HttpSession session = req.getSession();
                session.setAttribute("flashSuccess", "Đã tạo thành công " + createdCount + " suất chiếu cho phim '" + phim.getTenPhim() + "' (" + dinhDang + ").");
                if (!skippedDetails.isEmpty()) {
                    session.setAttribute("flashWarning", "Bỏ qua " + skippedDetails.size() + " suất không hợp lệ/trùng lịch: " + String.join("; ", skippedDetails));
                }
                resp.sendRedirect(req.getContextPath() + "/suat-chieu/view");
                return;
            }
        }

        SuatChieu formSc = new SuatChieu();
        formSc.setPhim(phim);
        formSc.setDinhDang(dinhDang);
        formSc.setNgayChieu(ngayChieu);
        formSc.setGiaVeCoBan(giaVeCoBan);

        req.setAttribute("errorMessage", error);
        req.setAttribute("formSc", formSc);
        req.setAttribute("rawMaPhim", maPhim);
        req.setAttribute("rawMaPhong", listMaPhong.isEmpty() ? "" : listMaPhong.get(0));
        req.setAttribute("rawNgayChieu", ngayChieuStr);
        req.setAttribute("rawGioBatDau", listGioStr.isEmpty() ? "" : listGioStr.get(0));
        req.setAttribute("rawThoiGianDonDep", thoiGianDonDep);
        req.setAttribute("openModal", "add");
        renderView(req, resp);
    }

    private BigDecimal parseGiaVe(String raw) {
        if (raw == null || raw.trim().isEmpty()) return BigDecimal.valueOf(50000);
        String s = raw.trim().replaceAll("\\s+", "");
        if (s.matches("^\\d+[.,]\\d{1,2}$")) {
            s = s.substring(0, s.length() - (s.contains(".") ? s.length() - s.indexOf('.') : s.length() - s.indexOf(',')));
        }
        s = s.replace(".", "").replace(",", "");
        return new BigDecimal(s);
    }

    private String trimParam(HttpServletRequest req, String name) {
        String val = req.getParameter(name);
        return val == null ? "" : val.trim();
    }

    private Integer parseIntOrNull(String s) {
        if (s == null || s.trim().isEmpty()) return null;
        try {
            return Integer.parseInt(s.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }
}
