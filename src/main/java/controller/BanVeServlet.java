package controller;

import entity.ChiTietHoaDon;
import entity.Combo;
import entity.DinhDang;
import entity.Ghe;
import entity.LoaiGhe;
import entity.Phim;
import entity.SanPham;
import entity.SuatChieu;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import repository.ComboRepository;
import repository.DinhDangRepository;
import repository.GheRepository;
import repository.HoaDonRepository;
import repository.PhimRepository;
import repository.SanPhamRepository;
import repository.SuatChieuRepository;
import repository.TheLoaiRepository;

import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.*;

/**
 * Controller phục vụ màn hình Bán vé tại quầy (POS)
 * Mô hình tối ưu cho rạp chiếu phim:
 * - Bước 1: Ngày chiếu + Các phim có lịch chiếu trong ngày kèm luôn danh sách khung giờ chiếu
 * - Bước 2: Chọn ghế ngồi trên sơ đồ trực quan của phòng chiếu
 * - Bước 3: Chọn Combo bắp nước (F&B) & tổng kết hóa đơn
 */
@WebServlet(name = "BanVeServlet", value = "/ban-ve")
public class BanVeServlet extends HttpServlet {

    private final PhimRepository phimRepo = new PhimRepository();
    private final TheLoaiRepository theLoaiRepo = new TheLoaiRepository();
    private final SuatChieuRepository suatChieuRepo = new SuatChieuRepository();
    private final GheRepository gheRepo = new GheRepository();
    private final ComboRepository comboRepo = new ComboRepository();
    private final SanPhamRepository sanPhamRepo = new SanPhamRepository();
    private final DinhDangRepository dinhDangRepo = new DinhDangRepository();
    private final HoaDonRepository hoaDonRepo = new HoaDonRepository();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        // API kiểm tra nhanh trạng thái ghế/suất chiếu trước khi chuyển bước
        if ("checkSeats".equalsIgnoreCase(req.getParameter("action"))) {
            resp.setContentType("application/json;charset=UTF-8");
            String maSuatParam = req.getParameter("maSuat");
            String seatIdsParam = req.getParameter("seatIds");
            int maSuat = 0;
            try {
                if (maSuatParam != null) maSuat = Integer.parseInt(maSuatParam.trim());
            } catch (NumberFormatException ignored) {}

            List<Integer> seatIds = new ArrayList<>();
            if (seatIdsParam != null && !seatIdsParam.trim().isEmpty()) {
                for (String s : seatIdsParam.split(",")) {
                    try {
                        seatIds.add(Integer.parseInt(s.trim()));
                    } catch (NumberFormatException ignored) {}
                }
            }

            if (maSuat > 0 && !seatIds.isEmpty()) {
                String loi = hoaDonRepo.kiemTraGheHopLe(maSuat, seatIds);
                if (loi != null) {
                    String safeMsg = loi.replace("\\", "\\\\").replace("\"", "\\\"");
                    resp.getWriter().write("{\"ok\":false,\"message\":\"" + safeMsg + "\"}");
                    return;
                }
            }

            // Kiểm tra luôn Combo / Sản phẩm lẻ nếu có gửi kèm từ Bước 3
            String comboItemsParam = req.getParameter("comboItems");
            if (comboItemsParam != null && !comboItemsParam.trim().isEmpty()) {
                List<ChiTietHoaDon> comboList = new ArrayList<>();
                for (String item : comboItemsParam.split(",")) {
                    String[] parts = item.trim().split(":");
                    if (parts.length == 3) {
                        try {
                            String idPart = parts[0];
                            int soLuong = Integer.parseInt(parts[1]);
                            BigDecimal donGia = new BigDecimal(parts[2]);
                            ChiTietHoaDon ct = new ChiTietHoaDon();
                            ct.setSoLuong(soLuong);
                            ct.setDonGia(donGia);
                            if (idPart.startsWith("c_")) {
                                ct.setMaCombo(Integer.parseInt(idPart.substring(2)));
                            } else if (idPart.startsWith("s_")) {
                                ct.setMaSP(Integer.parseInt(idPart.substring(2)));
                            }
                            comboList.add(ct);
                        } catch (Exception ignored) {}
                    }
                }
                String loiCombo = hoaDonRepo.kiemTraComboHopLe(comboList);
                if (loiCombo != null) {
                    String safeMsg = loiCombo.replace("\\", "\\\\").replace("\"", "\\\"");
                    resp.getWriter().write("{\"ok\":false,\"comboError\":true,\"message\":\"" + safeMsg + "\"}");
                    return;
                }
            }

            resp.getWriter().write("{\"ok\":true}");
            return;
        }

        // 1. Xác định ngày chiếu (mặc định hôm nay)
        LocalDate today = LocalDate.now();
        String ngayChieuStr = req.getParameter("ngayChieu");
        LocalDate selectedNgay = today;
        if (ngayChieuStr != null && !ngayChieuStr.trim().isEmpty()) {
            try {
                selectedNgay = LocalDate.parse(ngayChieuStr.trim());
            } catch (Exception ignored) {
                selectedNgay = today;
            }
        }

        // 2. Tạo danh sách 5 - 7 ngày liên tiếp hiển thị trên thanh chọn ngày
        List<DateItem> dateTabs = new ArrayList<>();
        DateTimeFormatter dayFmt = DateTimeFormatter.ofPattern("dd/MM");
        for (int i = 0; i < 7; i++) {
            LocalDate d = today.plusDays(i);
            String label = (i == 0) ? "Hôm nay" : ((i == 1) ? "Ngày mai" : "Thứ " + (d.getDayOfWeek().getValue() + 1));
            if (d.getDayOfWeek().getValue() == 7) {
                label = "Chủ nhật";
            }
            dateTabs.add(new DateItem(d.toString(), label, d.format(dayFmt), d.equals(selectedNgay)));
        }

        // 3. Lấy tất cả suất chiếu của ngày được chọn và gom nhóm theo từng Phim
        List<SuatChieu> allSuatInDay = suatChieuRepo.getByNgay(selectedNgay);
        String keyword = req.getParameter("keyword");
        String kwLower = (keyword != null) ? keyword.trim().toLowerCase() : "";

        // Dùng Map giữ thứ tự xuất hiện của phim
        Map<Integer, MovieScheduleItem> scheduleMap = new LinkedHashMap<>();
        for (SuatChieu sc : allSuatInDay) {
            Phim p = sc.getPhim();
            if (p == null) continue;

            // Chỉ hiển thị phim đang chiếu và suất chiếu chưa bị hủy/đóng bán
            String ttPhim = p.getTrangThai() != null ? p.getTrangThai().trim() : "";
            if (!"Đang chiếu".equalsIgnoreCase(ttPhim)) {
                continue;
            }
            String ttSuat = sc.getTrangThai() != null ? sc.getTrangThai().trim() : "";
            if ("Đã hủy".equalsIgnoreCase(ttSuat) || "Đã đóng bán".equalsIgnoreCase(ttSuat)) {
                continue;
            }

            // Nếu có từ khóa tìm kiếm tên phim thì lọc
            if (!kwLower.isEmpty() && !p.getTenPhim().toLowerCase().contains(kwLower)) {
                continue;
            }

            MovieScheduleItem item = scheduleMap.computeIfAbsent(p.getMaPhim(), k -> new MovieScheduleItem(p));
            item.addSuatChieu(sc);
        }

        List<MovieScheduleItem> movieSchedules = new ArrayList<>(scheduleMap.values());

        // 4. Kiểm tra Suất chiếu và Phim đang chọn (nếu có)
        String maSuatStr = req.getParameter("maSuat");
        SuatChieu selectedSuat = null;
        Phim selectedPhim = null;
        Map<String, List<Ghe>> mapHangGhe = new LinkedHashMap<>();
        List<Integer> bookedSeatIds = new ArrayList<>();
        BigDecimal phuThuDinhDang = BigDecimal.ZERO;
        BigDecimal giaVeSuat = BigDecimal.ZERO;
        List<LoaiGhe> listLoaiGhePhong = new ArrayList<>();

        if (maSuatStr != null && !maSuatStr.trim().isEmpty()) {
            try {
                selectedSuat = suatChieuRepo.getOne(Integer.parseInt(maSuatStr.trim()));
                if (selectedSuat != null) {
                    selectedPhim = selectedSuat.getPhim();
                    String ttSuat = selectedSuat.getTrangThai() != null ? selectedSuat.getTrangThai().trim() : "";
                    String ttPhim = (selectedPhim != null && selectedPhim.getTrangThai() != null)
                            ? selectedPhim.getTrangThai().trim() : "";
                    boolean suatKhongHopLe = "Đã hủy".equalsIgnoreCase(ttSuat)
                            || "Đã đóng bán".equalsIgnoreCase(ttSuat)
                            || "Đã chiếu".equalsIgnoreCase(ttSuat)
                            || selectedSuat.isQuaGio()
                            || !"Đang chiếu".equalsIgnoreCase(ttPhim);
                    if (suatKhongHopLe) {
                        resp.sendRedirect(req.getContextPath() + "/ban-ve?ngayChieu=" + selectedNgay + "&step=1");
                        return;
                    }

                    // Tính phụ thu định dạng (2D/3D/IMAX...) + giá vé cơ bản của suất chiếu
                    if (selectedSuat.getDinhDang() != null) {
                        String tenDd = selectedSuat.getDinhDang().trim();
                        for (DinhDang dd : dinhDangRepo.getAll()) {
                            if (dd.getTenDinhDang() != null && dd.getTenDinhDang().trim().equalsIgnoreCase(tenDd)) {
                                if (dd.getPhuThu() != null) {
                                    phuThuDinhDang = dd.getPhuThu();
                                }
                                break;
                            }
                        }
                    }
                    BigDecimal giaCoBan = selectedSuat.getGiaVeCoBan() != null
                            ? selectedSuat.getGiaVeCoBan()
                            : BigDecimal.valueOf(50000);
                    giaVeSuat = giaCoBan.add(phuThuDinhDang);

                    if (selectedSuat.getPhongChieu() != null) {
                        // Tải sơ đồ ghế của phòng chiếu
                        List<Ghe> listGhe = gheRepo.getAllByPhong(selectedSuat.getPhongChieu().getMaPhong());
                        Map<Integer, LoaiGhe> loaiGheMap = new LinkedHashMap<>();
                        for (Ghe g : listGhe) {
                            String hang = g.getHangGhe().toUpperCase();
                            mapHangGhe.computeIfAbsent(hang, k -> new ArrayList<>()).add(g);
                            if (g.getLoaiGhe() != null && g.getLoaiGhe().getMaLoaiGhe() != null) {
                                loaiGheMap.putIfAbsent(g.getLoaiGhe().getMaLoaiGhe(), g.getLoaiGhe());
                            }
                        }
                        listLoaiGhePhong.addAll(loaiGheMap.values());
                        listLoaiGhePhong.sort(Comparator.comparing(lg -> lg.getPhuThu() != null ? lg.getPhuThu() : BigDecimal.ZERO));

                        // Lấy các ghế đã bán
                        bookedSeatIds = suatChieuRepo.getBookedSeatIds(selectedSuat.getMaSuat());
                    }
                }
            } catch (NumberFormatException ignored) {}
        } else {
            String maPhimStr = req.getParameter("maPhim");
            if (maPhimStr != null && !maPhimStr.trim().isEmpty()) {
                try {
                    selectedPhim = phimRepo.getOne(Integer.parseInt(maPhimStr.trim()));
                } catch (NumberFormatException ignored) {}
            }
        }

        // 5. Tải danh sách Combo bắp nước đang kinh doanh và còn tồn kho (sản phẩm/combo hết hàng không hiện ở POS)
        List<Combo> rawCombo = comboRepo.search(null, "Đang bán");
        List<Combo> listCombo = new ArrayList<>();
        if (rawCombo != null) {
            for (Combo c : rawCombo) {
                if (c != null && c.getSoLuongTon() > 0) {
                    listCombo.add(c);
                }
            }
        }

        // Tải danh sách Sản phẩm lẻ đang kinh doanh và còn tồn kho
        List<SanPham> listSanPham = new ArrayList<>();
        try {
            List<SanPham> activeSp = sanPhamRepo.getAllDangKinhDoanh();
            if (activeSp != null) {
                for (SanPham sp : activeSp) {
                    if (sp != null && sp.getSoLuongTon() > 0) {
                        listSanPham.add(sp);
                    }
                }
            }
        } catch (Exception ex) {
            System.err.println("Không tải được danh sách sản phẩm lẻ: " + ex.getMessage());
        }

        // 6. Xác định bước (1: Phim & Suất, 2: Chọn ghế, 3: Chọn combo / Bán bắp nước lẻ)
        String stepParam = req.getParameter("step");
        boolean isFnbOnly = "1".equals(req.getParameter("fnbOnly")) || "true".equalsIgnoreCase(req.getParameter("fnbOnly"));
        int currentStep = 1;
        if (stepParam != null) {
            try {
                currentStep = Integer.parseInt(stepParam);
            } catch (NumberFormatException ignored) {}
        } else if (isFnbOnly) {
            currentStep = 3;
        } else {
            if (selectedSuat != null) {
                currentStep = 2; // đã có suất chiếu -> mở ngay bước chọn ghế
            } else {
                currentStep = 1; // chưa chọn suất -> bước chọn phim & suất
            }
        }
        if (currentStep == 3 && selectedSuat == null) {
            isFnbOnly = true;
        }

        // 7. Đẩy dữ liệu ra giao diện JSP
        repository.CaBanHangRepository caRepo = new repository.CaBanHangRepository();
        boolean caMigrationReady = caRepo.isMigrationReady();
        entity.TaiKhoan currentUser = (entity.TaiKhoan) req.getSession().getAttribute("currentUser");
        boolean isManager = currentUser != null && currentUser.isQuanLyCa();
        req.setAttribute("caMigrationReady", caMigrationReady);
        req.setAttribute("isManager", isManager);
        req.setAttribute("caHeThongDangMo", caMigrationReady ? caRepo.getCaDangMo() : null);
        req.setAttribute("caDangMo", caMigrationReady ? caRepo.caDuocBan(currentUser) : null);
        req.setAttribute("isFnbOnly", isFnbOnly);
        req.setAttribute("dateTabs", dateTabs);
        req.setAttribute("selectedNgay", selectedNgay.toString());
        req.setAttribute("movieSchedules", movieSchedules);
        req.setAttribute("totalMoviesInDay", movieSchedules.size());
        req.setAttribute("keyword", keyword != null ? keyword.trim() : "");
        req.setAttribute("selectedPhim", selectedPhim);
        req.setAttribute("selectedSuat", selectedSuat);
        req.setAttribute("phuThuDinhDang", phuThuDinhDang);
        req.setAttribute("giaVeSuat", giaVeSuat);
        req.setAttribute("listLoaiGhePhong", listLoaiGhePhong);
        req.setAttribute("mapHangGhe", mapHangGhe);
        req.setAttribute("bookedSeatIds", bookedSeatIds);
        req.setAttribute("listCombo", listCombo);
        req.setAttribute("listSanPham", listSanPham);
        req.setAttribute("currentStep", currentStep);

        req.getRequestDispatcher("/ban-ve/view.jsp").forward(req, resp);
    }

    /**
     * DTO đại diện cho một bộ phim kèm tất cả suất chiếu của phim đó trong ngày
     */
    public static class MovieScheduleItem {
        private final Phim phim;
        private final List<SuatChieu> suatChieus = new ArrayList<>();

        public MovieScheduleItem(Phim phim) {
            this.phim = phim;
        }

        public Phim getPhim() { return phim; }
        public List<SuatChieu> getSuatChieus() { return suatChieus; }
        public void addSuatChieu(SuatChieu sc) { this.suatChieus.add(sc); }
    }

    /**
     * DTO hỗ trợ thanh chọn ngày chiếu
     */
    public static class DateItem {
        private final String dateValue;
        private final String dayLabel;
        private final String dateDisplay;
        private final boolean active;

        public DateItem(String dateValue, String dayLabel, String dateDisplay, boolean active) {
            this.dateValue = dateValue;
            this.dayLabel = dayLabel;
            this.dateDisplay = dateDisplay;
            this.active = active;
        }

        public String getDateValue() { return dateValue; }
        public String getDayLabel() { return dayLabel; }
        public String getDateDisplay() { return dateDisplay; }
        public boolean isActive() { return active; }
    }
}
