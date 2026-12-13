package controller;

import entity.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import repository.ComboRepository;
import repository.HoaDonRepository;
import repository.KhuyenMaiRepository;
import repository.SuatChieuRepository;

import java.io.BufferedReader;
import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@WebServlet(name = "ThanhToanServlet", value = "/thanh-toan")
public class ThanhToanServlet extends HttpServlet {

    private final HoaDonRepository hoaDonRepo = new HoaDonRepository();
    private final SuatChieuRepository suatChieuRepo = new SuatChieuRepository();
    private final ComboRepository comboRepo = new ComboRepository();
    private final repository.KhachHangRepository khachHangRepo = new repository.KhachHangRepository();
    private final KhuyenMaiRepository khuyenMaiRepo = new KhuyenMaiRepository();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        String action = req.getParameter("action");

        // 1. API AJAX tra cứu thông tin khách hàng qua Số điện thoại
        if ("checkCustomer".equalsIgnoreCase(action)) {
            resp.setContentType("application/json;charset=UTF-8");
            String sdt = req.getParameter("sdt");
            if (sdt == null || sdt.trim().isEmpty()) {
                resp.getWriter().write("{\"found\":false}");
                return;
            }

            KhachHang kh = hoaDonRepo.timKhachHangTheoSDT(sdt.trim());
            if (kh != null) {
                StringBuilder sb = new StringBuilder();
                sb.append("{\"found\":true,");
                sb.append("\"maKH\":\"").append(escapeJson(kh.getMaKH())).append("\",");
                sb.append("\"hoTen\":\"").append(escapeJson(kh.getHoTen())).append("\",");
                sb.append("\"sdt\":\"").append(escapeJson(kh.getSdt())).append("\",");
                sb.append("\"diemTichLuy\":").append(kh.getDiemTichLuy()).append("}");
                resp.getWriter().write(sb.toString());
            } else {
                resp.getWriter().write("{\"found\":false}");
            }
            return;
        }

        // 1.1 API tìm kiếm danh sách khách hàng theo tên hoặc số điện thoại
        if ("searchCustomers".equalsIgnoreCase(action)) {
            resp.setContentType("application/json;charset=UTF-8");
            String q = req.getParameter("q");
            List<KhachHang> list = khachHangRepo.search(q, 1, 15);
            StringBuilder sb = new StringBuilder("[");
            for (int i = 0; i < list.size(); i++) {
                KhachHang k = list.get(i);
                if (i > 0) sb.append(",");
                sb.append("{")
                  .append("\"maKH\":\"").append(escapeJson(k.getMaKH())).append("\",")
                  .append("\"hoTen\":\"").append(escapeJson(k.getHoTen())).append("\",")
                  .append("\"sdt\":\"").append(escapeJson(k.getSdt())).append("\",")
                  .append("\"diemTichLuy\":").append(k.getDiemTichLuy())
                  .append("}");
            }
            sb.append("]");
            resp.getWriter().write(sb.toString());
            return;
        }

        // 1.2 API thêm nhanh khách hàng mới ngay tại quầy thanh toán
        if ("createCustomer".equalsIgnoreCase(action)) {
            resp.setContentType("application/json;charset=UTF-8");
            String hoTen = req.getParameter("hoTen");
            String sdt = req.getParameter("sdt");
            if (hoTen == null || hoTen.trim().isEmpty() || sdt == null || sdt.trim().isEmpty()) {
                resp.getWriter().write("{\"success\":false,\"message\":\"Vui lòng nhập đầy đủ Họ tên và Số điện thoại!\"}");
                return;
            }

            sdt = sdt.trim();
            hoTen = hoTen.trim();

            KhachHang existing = hoaDonRepo.timKhachHangTheoSDT(sdt);
            if (existing != null) {
                resp.getWriter().write("{\"success\":true,\"isExisting\":true,\"message\":\"Khách hàng đã có trong hệ thống!\",\"maKH\":\""
                        + escapeJson(existing.getMaKH()) + "\",\"hoTen\":\""
                        + escapeJson(existing.getHoTen()) + "\",\"sdt\":\""
                        + escapeJson(existing.getSdt()) + "\",\"diemTichLuy\":"
                        + existing.getDiemTichLuy() + "}");
                return;
            }

            // Sinh mã KH mới
            int nextIndex = khachHangRepo.count() + 1;
            String newMa = String.format("KH%03d", nextIndex);
            while (khachHangRepo.getById(newMa) != null) {
                nextIndex++;
                newMa = String.format("KH%03d", nextIndex);
            }

            KhachHang newKh = new KhachHang();
            newKh.setMaKH(newMa);
            newKh.setHoTen(hoTen);
            newKh.setSdt(sdt);
            newKh.setDiemTichLuy(0);

            boolean ok = khachHangRepo.add(newKh);
            if (ok) {
                resp.getWriter().write("{\"success\":true,\"message\":\"Đăng ký thành viên mới thành công!\",\"maKH\":\""
                        + escapeJson(newKh.getMaKH()) + "\",\"hoTen\":\""
                        + escapeJson(newKh.getHoTen()) + "\",\"sdt\":\""
                        + escapeJson(newKh.getSdt()) + "\",\"diemTichLuy\":0}");
            } else {
                resp.getWriter().write("{\"success\":false,\"message\":\"Không thể lưu khách hàng vào hệ thống!\"}");
            }
            return;
        }

        // 1.3 API AJAX kiểm tra và áp dụng mã giảm giá (Voucher)
        if ("applyVoucher".equalsIgnoreCase(action)) {
            resp.setContentType("application/json;charset=UTF-8");
            String code = req.getParameter("code");
            String maSuatStr = req.getParameter("maSuat");
            String sdt = req.getParameter("sdt");
            String tongTienStr = req.getParameter("tongTien");
            String tienVeStr = req.getParameter("tienVe");
            String seatsCountStr = req.getParameter("seatsCount");
            String eligibleTicketsStr = req.getParameter("eligibleTickets");
            String eligibleAmountStr = req.getParameter("eligibleAmount");
            String namSinhStr = req.getParameter("namSinh");

            if (code == null || code.trim().isEmpty()) {
                resp.getWriter().write("{\"success\":false,\"message\":\"Vui lòng nhập mã giảm giá!\"}");
                return;
            }

            KhuyenMai km = khuyenMaiRepo.getByCode(code.trim());
            if (km == null) {
                resp.getWriter().write("{\"success\":false,\"message\":\"Mã giảm giá [" + escapeJson(code.trim().toUpperCase()) + "] không tồn tại trong hệ thống!\"}");
                return;
            }

            SuatChieu sc = null;
            if (maSuatStr != null && !maSuatStr.trim().isEmpty()) {
                try {
                    sc = suatChieuRepo.getOne(Integer.parseInt(maSuatStr.trim()));
                } catch (Exception ignored) {}
            }

            KhachHang kh = null;
            if (sdt != null && !sdt.trim().isEmpty()) {
                kh = hoaDonRepo.timKhachHangTheoSDT(sdt.trim());
            }
            // Nếu thu ngân nhập Năm sinh (VD: 2013) hoặc Tuổi (VD: 13) của người hưởng ưu đãi,
            // ưu tiên dùng giá trị này để kiểm tra điều kiện tuổi của Voucher mà vẫn giữ tích điểm cho thẻ thành viên.
            if (namSinhStr != null && !namSinhStr.trim().isEmpty()) {
                try {
                    int val = Integer.parseInt(namSinhStr.trim());
                    int curYear = LocalDate.now().getYear();
                    if (val >= 1 && val <= 120) {
                        KhachHang khForAge = new KhachHang();
                        khForAge.setNgaySinh(LocalDate.of(curYear - val, 1, 1));
                        kh = khForAge;
                    } else if (val >= 1920 && val <= curYear) {
                        KhachHang khForAge = new KhachHang();
                        khForAge.setNgaySinh(LocalDate.of(val, 1, 1));
                        kh = khForAge;
                    }
                } catch (Exception ignored) {}
            }

            int seatsCount = 1;
            if (seatsCountStr != null && !seatsCountStr.trim().isEmpty()) {
                try {
                    seatsCount = Math.max(1, Integer.parseInt(seatsCountStr.trim()));
                } catch (Exception ignored) {}
            }

            BigDecimal tongTienVal = BigDecimal.ZERO;
            if (tongTienStr != null && !tongTienStr.trim().isEmpty()) {
                try {
                    tongTienVal = new BigDecimal(tongTienStr.replaceAll("[^0-9.]", ""));
                } catch (Exception ignored) {}
            }

            BigDecimal tienVeVal = tongTienVal;
            if (tienVeStr != null && !tienVeStr.trim().isEmpty()) {
                try {
                    tienVeVal = new BigDecimal(tienVeStr.replaceAll("[^0-9.]", ""));
                } catch (Exception ignored) {}
            }

            int eligibleTickets = seatsCount;
            if (eligibleTicketsStr != null && !eligibleTicketsStr.trim().isEmpty()) {
                try {
                    int parsedEl = Integer.parseInt(eligibleTicketsStr.trim());
                    if (parsedEl >= 1 && parsedEl <= seatsCount) eligibleTickets = parsedEl;
                } catch (Exception ignored) {}
            }

            BigDecimal eligibleAmountVal = null;
            if (eligibleAmountStr != null && !eligibleAmountStr.trim().isEmpty()) {
                try {
                    BigDecimal parsedAmt = new BigDecimal(eligibleAmountStr.replaceAll("[^0-9.]", ""));
                    if (parsedAmt.compareTo(BigDecimal.ZERO) > 0) eligibleAmountVal = parsedAmt;
                } catch (Exception ignored) {}
            }

            KhuyenMai.ValidationResult res = km.validate(sc, kh, seatsCount, tongTienVal, tienVeVal, eligibleTickets, eligibleAmountVal, true);
            if (res.isValid()) {
                boolean hasAgeLimit = km.getTuoiToiThieu() != null || km.getTuoiToiDa() != null;
                StringBuilder sb = new StringBuilder();
                sb.append("{\"success\":true,");
                sb.append("\"maKM\":").append(km.getMaKM()).append(",");
                sb.append("\"maCode\":\"").append(escapeJson(km.getMaCode())).append("\",");
                sb.append("\"tenKM\":\"").append(escapeJson(km.getTenKM())).append("\",");
                sb.append("\"hasAgeLimit\":").append(hasAgeLimit).append(",");
                sb.append("\"tienGiam\":").append(res.getTienGiam()).append(",");
                sb.append("\"message\":\"").append(escapeJson(res.getMessage())).append("\"}");
                resp.getWriter().write(sb.toString());
            } else {
                resp.getWriter().write("{\"success\":false,\"message\":\"" + escapeJson(res.getMessage()) + "\"}");
            }
            return;
        }

        // 2. Màn hình hoàn tất thanh toán / Xem in vé & hóa đơn
        String completedIdStr = req.getParameter("completedId");
        if (completedIdStr != null && !completedIdStr.trim().isEmpty()) {
            try {
                int maDatVe = Integer.parseInt(completedIdStr.trim());
                HoaDon hd = hoaDonRepo.getById(maDatVe);
                if (hd != null) {
                    req.setAttribute("hoaDon", hd);
                    req.setAttribute("isCompleted", true);
                }
            } catch (Exception ignored) {}
        }

        // 3. Chuẩn bị dữ liệu suất chiếu nếu điều hướng từ giỏ hàng bán vé sang
        String maSuatStr = req.getParameter("maSuat");
        SuatChieu selectedSuatObj = null;
        if (maSuatStr != null && !maSuatStr.trim().isEmpty()) {
            try {
                int maSuat = Integer.parseInt(maSuatStr.trim());
                selectedSuatObj = suatChieuRepo.getOne(maSuat);
                if (selectedSuatObj != null) {
                    req.setAttribute("selectedSuat", selectedSuatObj);
                    req.setAttribute("selectedPhim", selectedSuatObj.getPhim());
                }
            } catch (Exception ignored) {}
        }

        // Danh sách Combo để tham chiếu
        req.setAttribute("listCombo", comboRepo.getAll());
        // Danh sách toàn bộ khách hàng có sẵn trong cơ sở dữ liệu để chọn trên dropdown
        req.setAttribute("danhSachKhachHang", khachHangRepo.getAll());
        // Danh sách mã giảm giá đang hoạt động, phân nhóm theo Độ tuổi / Thời gian / Chung & kiểm tra hợp lệ với suất chiếu
        List<KhuyenMai> activeVouchers = khuyenMaiRepo.getActiveVouchers();
        List<java.util.Map<String, Object>> timeVouchers = new ArrayList<>();
        List<java.util.Map<String, Object>> ageVouchers = new ArrayList<>();
        List<java.util.Map<String, Object>> generalVouchers = new ArrayList<>();

        for (KhuyenMai km : activeVouchers) {
            boolean hasAge = km.getTuoiToiThieu() != null || km.getTuoiToiDa() != null;
            boolean hasTime = km.getGioChieuTu() != null || km.getGioChieuDen() != null
                    || (km.getThuTrongTuan() != null && !km.getThuTrongTuan().trim().isEmpty() && !"ALL".equalsIgnoreCase(km.getThuTrongTuan().trim()));

            String invalidReason = null;
            if (selectedSuatObj == null) {
                if (hasAge || hasTime || km.getSoVeToiThieu() > 0) {
                    invalidReason = "Chỉ áp dụng cho đơn có vé xem phim";
                }
            } else {
                if (km.getGioChieuTu() != null && selectedSuatObj.getGioBatDau() != null
                        && selectedSuatObj.getGioBatDau().isBefore(km.getGioChieuTu())) {
                    invalidReason = "Từ " + km.getGioChieuTu().toString().substring(0, 5);
                } else if (km.getGioChieuDen() != null && selectedSuatObj.getGioBatDau() != null
                        && selectedSuatObj.getGioBatDau().isAfter(km.getGioChieuDen())) {
                    invalidReason = "Trước " + km.getGioChieuDen().toString().substring(0, 5);
                } else if (km.getThuTrongTuan() != null && !km.getThuTrongTuan().trim().isEmpty()
                        && !"ALL".equalsIgnoreCase(km.getThuTrongTuan().trim()) && selectedSuatObj.getNgayChieu() != null) {
                    int dow = selectedSuatObj.getNgayChieu().getDayOfWeek().getValue();
                    int thuVn = (dow == 7) ? 8 : (dow + 1);
                    String thuStr = (thuVn == 8) ? "CN" : String.valueOf(thuVn);
                    boolean okThu = false;
                    for (String t : km.getThuTrongTuan().split(",")) {
                        if (t.trim().equalsIgnoreCase(thuStr) || t.trim().equalsIgnoreCase(String.valueOf(thuVn))) {
                            okThu = true;
                            break;
                        }
                    }
                    if (!okThu) {
                        invalidReason = "Sai thứ áp dụng";
                    }
                }
            }

            java.util.Map<String, Object> vMap = new java.util.HashMap<>();
            vMap.put("maCode", km.getMaCode());
            vMap.put("tenKM", km.getTenKM());
            vMap.put("phanTram", km.getPhanTramGiam() != null ? km.getPhanTramGiam().intValue() : 0);
            vMap.put("donToiThieu", km.getDonToiThieu() != null ? km.getDonToiThieu().longValue() : 0L);
            vMap.put("soVeToiThieu", km.getSoVeToiThieu());
            vMap.put("tuoiToiThieu", km.getTuoiToiThieu());
            vMap.put("tuoiToiDa", km.getTuoiToiDa());
            vMap.put("suatHopLe", invalidReason == null);
            vMap.put("invalidReason", invalidReason != null ? invalidReason : "");

            if (hasAge) {
                ageVouchers.add(vMap);
            } else if (hasTime) {
                timeVouchers.add(vMap);
            } else {
                generalVouchers.add(vMap);
            }
        }

        req.setAttribute("activeVouchers", activeVouchers);
        req.setAttribute("timeVouchers", timeVouchers);
        req.setAttribute("ageVouchers", ageVouchers);
        req.setAttribute("generalVouchers", generalVouchers);

        // Thông tin ca bán hàng đang mở & phiếu cọc khả dụng (nếu đã cài migration ca)
        repository.CaBanHangRepository caRepo = new repository.CaBanHangRepository();
        boolean caMigrationReady = caRepo.isMigrationReady();
        entity.TaiKhoan currentUser = (entity.TaiKhoan) req.getSession().getAttribute("currentUser");
        boolean isManager = currentUser != null && currentUser.isQuanLyCa();
        req.setAttribute("yeuCauPOS", java.util.UUID.randomUUID().toString());
        req.setAttribute("caMigrationReady", caMigrationReady);
        req.setAttribute("isManager", isManager);
        if (caMigrationReady) {
            req.setAttribute("caHeThongDangMo", caRepo.getCaDangMo());
            req.setAttribute("caDangMo", caRepo.caDuocBan(currentUser));
            req.setAttribute("phieuCocKhaDung", caRepo.getPhieuCocKhaDung());
        }

        req.getRequestDispatcher("/thanh-toan/view.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=UTF-8");

        // Lấy thông tin tài khoản thu ngân đang đăng nhập
        HttpSession session = req.getSession(false);
        TaiKhoan nguoiBan = session == null ? null : (TaiKhoan)session.getAttribute("currentUser");
        String maCa = req.getParameter("maCa");
        String yeuCau = req.getParameter("yeuCau");
        if (nguoiBan == null || yeuCau == null || !yeuCau.matches("[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}")) {
            resp.getWriter().write("{\"success\":false,\"message\":\"Phiên đăng nhập hoặc mã yêu cầu không hợp lệ. Vui lòng tải lại trang!\"}");
            return;
        }
        int maCaInt = 0;
        if (maCa != null && maCa.matches("[1-9][0-9]{0,8}")) {
            maCaInt = Integer.parseInt(maCa);
        }
        repository.CaBanHangRepository caRepoPost = new repository.CaBanHangRepository();
        if (maCaInt <= 0) {
            if (nguoiBan.isQuanLyCa()) {
                try {
                    maCaInt = caRepoPost.damBaoCaChoQuanLy(nguoiBan);
                } catch (java.sql.SQLException ex) {
                    resp.getWriter().write("{\"success\":false,\"message\":\"" + escapeJson(ex.getMessage()) + "\"}");
                    return;
                }
            } else {
                entity.CaBanHang caNv = caRepoPost.caDuocBan(nguoiBan);
                if (caNv != null && caNv.getMaCa() != null) {
                    maCaInt = caNv.getMaCa();
                } else {
                    resp.getWriter().write("{\"success\":false,\"message\":\"Chưa có ca bán hàng mở cho tài khoản của bạn. Vui lòng báo Quản lý mở ca & phân công đứng quầy!\"}");
                    return;
                }
            }
        }
        int maTK = nguoiBan.getMaTK();

        // Đọc dữ liệu gửi lên (Hỗ trợ cả JSON body lẫn Form params)
        String sdt = req.getParameter("sdt");
        String hoTenKh = req.getParameter("hoTen");
        String phuongThuc = req.getParameter("phuongThuc");
        String tongTienStr = req.getParameter("tongTien");
        String tienGiamStr = req.getParameter("tienGiam");
        String tienGiamDiemStr = req.getParameter("tienGiamDiem");
        String seatsData = req.getParameter("seatsData");
        String combosData = req.getParameter("combosData");
        String maSuatStr = req.getParameter("maSuat");
        String maKMStr = req.getParameter("maKM");
        String isPendingStr = req.getParameter("isPending");

        // Nếu gửi qua Content-Type application/json thì đọc từ body
        String contentType = req.getContentType();
        if (contentType != null && contentType.contains("application/json")) {
            StringBuilder sb = new StringBuilder();
            try (BufferedReader reader = req.getReader()) {
                String line;
                while ((line = reader.readLine()) != null) {
                    sb.append(line);
                }
            }
            String jsonBody = sb.toString();
            sdt = extractJsonField(jsonBody, "sdt");
            hoTenKh = extractJsonField(jsonBody, "hoTen");
            phuongThuc = extractJsonField(jsonBody, "phuongThuc");
            tongTienStr = extractJsonField(jsonBody, "tongTien");
            tienGiamStr = extractJsonField(jsonBody, "tienGiam");
            tienGiamDiemStr = extractJsonField(jsonBody, "tienGiamDiem");
            seatsData = extractJsonArray(jsonBody, "seatsData");
            combosData = extractJsonArray(jsonBody, "combosData");
            maSuatStr = extractJsonField(jsonBody, "maSuat");
            maKMStr = extractJsonField(jsonBody, "maKM");
            if (isPendingStr == null) {
                isPendingStr = extractJsonField(jsonBody, "isPending");
            }
        }

        boolean isPending = "true".equalsIgnoreCase(isPendingStr) || "1".equals(isPendingStr);

        if (phuongThuc == null || phuongThuc.trim().isEmpty()) {
            phuongThuc = "Tiền mặt";
        }

        BigDecimal tongTien = BigDecimal.ZERO;
        if (tongTienStr != null && !tongTienStr.trim().isEmpty()) {
            try {
                tongTien = new BigDecimal(tongTienStr.replaceAll("[^0-9.]", ""));
            } catch (Exception ignored) {}
        }

        BigDecimal tienGiam = BigDecimal.ZERO;
        if (tienGiamStr != null && !tienGiamStr.trim().isEmpty()) {
            try {
                tienGiam = new BigDecimal(tienGiamStr.replaceAll("[^0-9.]", ""));
            } catch (Exception ignored) {}
        }

        BigDecimal tienGiamDiem = null;
        if (tienGiamDiemStr != null && !tienGiamDiemStr.trim().isEmpty()) {
            try {
                tienGiamDiem = new BigDecimal(tienGiamDiemStr.replaceAll("[^0-9.]", ""));
            } catch (Exception ignored) {}
        }

        int maSuat = 1;
        if (maSuatStr != null && !maSuatStr.trim().isEmpty()) {
            try {
                maSuat = Integer.parseInt(maSuatStr.trim());
            } catch (Exception ignored) {}
        }

        Integer maKM = null;
        if (maKMStr != null && !maKMStr.trim().isEmpty() && !"null".equalsIgnoreCase(maKMStr.trim())) {
            try {
                int parsedKm = Integer.parseInt(maKMStr.trim());
                if (parsedKm > 0) maKM = parsedKm;
            } catch (Exception ignored) {}
        }

        // Xử lý khách hàng
        String maKH = null;
        if (sdt != null && !sdt.trim().isEmpty()) {
            KhachHang kh = hoaDonRepo.timKhachHangTheoSDT(sdt.trim());
            if (kh != null) {
                maKH = kh.getMaKH();
            } else if (hoTenKh != null && !hoTenKh.trim().isEmpty()) {
                KhachHang newKh = hoaDonRepo.taoKhachHangNhanh(hoTenKh.trim(), sdt.trim());
                if (newKh != null) {
                    maKH = newKh.getMaKH();
                }
            }
        }

        // Phân tích danh sách Ghế & Vé
        List<Ve> listVe = parseVeList(seatsData, maSuat);

        // Phân tích danh sách Combo
        List<ChiTietHoaDon> listCombo = parseComboList(combosData);

        System.out.println(">>> ThanhToanServlet doPost: seatsData=" + seatsData);
        System.out.println(">>> ThanhToanServlet doPost: listVe.size=" + listVe.size());
        System.out.println(">>> ThanhToanServlet doPost: combosData=" + combosData);
        System.out.println(">>> ThanhToanServlet doPost: listCombo.size=" + listCombo.size());

        boolean hasTickets = (listVe != null && !listVe.isEmpty());
        boolean hasCombos = (listCombo != null && !listCombo.isEmpty());

        if (!hasTickets && !hasCombos) {
            resp.getWriter().write("{\"success\":false,\"message\":\"Chưa có thông tin vé hoặc bắp nước để thanh toán!\"}");
            return;
        }

        // Kiểm tra suất chiếu và ghế trước khi lưu hóa đơn (chỉ kiểm tra nếu có mua vé)
        if (hasTickets) {
            List<Integer> dsMaGhe = new ArrayList<>();
            for (Ve v : listVe) {
                if (v.getMaGhe() != null) dsMaGhe.add(v.getMaGhe());
            }
            String loiGhe = hoaDonRepo.kiemTraGheHopLe(maSuat, dsMaGhe);
            if (loiGhe != null) {
                resp.getWriter().write("{\"success\":false,\"seatConflict\":true,\"message\":\"" + escapeJson(loiGhe) + "\"}");
                return;
            }
        }

        String loiCombo = hoaDonRepo.kiemTraComboHopLe(listCombo);
        if (loiCombo != null) {
            resp.getWriter().write("{\"success\":false,\"message\":\"" + escapeJson(loiCombo) + "\"}");
            return;
        }

        // Kiểm tra lại Voucher lần cuối trên server trước khi chốt hóa đơn (tránh dùng mã vừa bị tắt/hết hạn)
        if (maKM != null && maKM > 0) {
            KhuyenMai km = khuyenMaiRepo.getById(maKM);
            if (km == null) {
                resp.getWriter().write("{\"success\":false,\"message\":\"Mã giảm giá không còn tồn tại trong hệ thống!\"}");
                return;
            }
            SuatChieu scCheck = maSuat > 0 ? suatChieuRepo.getOne(maSuat) : null;
            KhachHang khCheck = (sdt != null && !sdt.trim().isEmpty()) ? hoaDonRepo.timKhachHangTheoSDT(sdt.trim()) : null;
            String namSinhPost = req.getParameter("namSinh");
            if (namSinhPost == null && contentType != null && contentType.contains("application/json")) {
                // Đã đọc ở body nếu có
            }
            if (km.getTuoiToiThieu() != null || km.getTuoiToiDa() != null) {
                if (khCheck == null || khCheck.getNgaySinh() == null || (namSinhPost != null && !namSinhPost.trim().isEmpty())) {
                    khCheck = new KhachHang();
                    int age = km.getTuoiToiThieu() != null ? km.getTuoiToiThieu() : km.getTuoiToiDa();
                    khCheck.setNgaySinh(LocalDate.now().minusYears(age));
                }
            }
            BigDecimal rawTotal = tongTien.add(tienGiam != null ? tienGiam : BigDecimal.ZERO);
            KhuyenMai.ValidationResult kmRes = km.validate(scCheck, khCheck, listVe.size(), rawTotal, rawTotal, listVe.size(), true);
            if (!kmRes.isValid()) {
                resp.getWriter().write("{\"success\":false,\"message\":\"Mã giảm giá không còn hợp lệ: " + escapeJson(kmRes.getMessage()) + "\"}");
                return;
            }
        }

        String maPhieuCocStr = req.getParameter("maPhieuCoc");
        if (maPhieuCocStr == null && contentType != null && contentType.contains("application/json")) {
            // Sẽ đọc bên dưới nếu cần, hoặc truyền từ param
        }
        Long maPhieuCoc = null;
        if (maPhieuCocStr != null && !maPhieuCocStr.trim().isEmpty()) {
            try {
                long parsedCoc = Long.parseLong(maPhieuCocStr.trim());
                if (parsedCoc > 0) maPhieuCoc = parsedCoc;
            } catch (Exception ignored) {}
        }

        // Gọi Repository tạo hóa đơn và thanh toán (có cờ isPending để lưu Chờ thanh toán)
        int maDatVe = hoaDonRepo.taoHoaDonThanhToan(
                maTK, maKH, maKM, tongTien, tienGiam,
                tienGiamDiem != null ? tienGiamDiem : BigDecimal.ZERO,
                phuongThuc, listVe, listCombo, isPending, maPhieuCoc, maCaInt, yeuCau);

        if (maDatVe > 0) {
            if (isPending) {
                String redirectUrl = req.getContextPath() + "/hoa-don";
                resp.getWriter().write("{\"success\":true,\"isPending\":true,\"maDatVe\":" + maDatVe + ",\"message\":\"Đã tạo và lưu hóa đơn #" + maDatVe + " ở trạng thái Chờ thanh toán!\",\"redirectUrl\":\"" + redirectUrl + "\"}");
            } else {
                String redirectUrl = req.getContextPath() + "/thanh-toan?completedId=" + maDatVe;
                resp.getWriter().write("{\"success\":true,\"isPending\":false,\"maDatVe\":" + maDatVe + ",\"message\":\"Thanh toán đơn vé #HD" + maDatVe + " thành công!\",\"redirectUrl\":\"" + redirectUrl + "\"}");
            }
        } else {
            String errDetail = hoaDonRepo.getLastError();
            String errMsg = (errDetail != null && !errDetail.trim().isEmpty())
                    ? errDetail
                    : "Không thể lưu hóa đơn vào CSDL. Vui lòng thử lại!";
            resp.getWriter().write("{\"success\":false,\"message\":\"" + escapeJson(errMsg) + "\"}");
        }
    }

    private List<Ve> parseVeList(String json, int defaultMaSuat) {
        List<Ve> list = new ArrayList<>();
        if (json == null || json.trim().isEmpty()) return list;
        json = json.replace("\\\"", "\"");

        // Trích xuất các object {"maGhe":..., "gia":...}
        Pattern p = Pattern.compile("\\{([^\\}]+)\\}");
        Matcher m = p.matcher(json);
        while (m.find()) {
            String block = m.group(1);
            String maGheVal = extractFieldFromBlock(block, "maGhe");
            String giaVal = extractFieldFromBlock(block, "gia");

            if (maGheVal != null) {
                try {
                    int maGhe = Integer.parseInt(maGheVal.trim());
                    BigDecimal gia = BigDecimal.ZERO;
                    if (giaVal != null) {
                        gia = new BigDecimal(giaVal.replaceAll("[^0-9.]", ""));
                    }
                    Ve v = new Ve();
                    v.setMaSuat(defaultMaSuat);
                    v.setMaGhe(maGhe);
                    v.setGiaVe(gia);
                    list.add(v);
                } catch (Exception ignored) {}
            }
        }
        return list;
    }

    private List<ChiTietHoaDon> parseComboList(String json) {
        List<ChiTietHoaDon> list = new ArrayList<>();
        if (json == null || json.trim().isEmpty()) return list;
        json = json.replace("\\\"", "\"");

        Pattern p = Pattern.compile("\\{([^\\}]+)\\}");
        Matcher m = p.matcher(json);
        while (m.find()) {
            String block = m.group(1);
            String maComboVal = extractFieldFromBlock(block, "maCombo");
            String maSPVal = extractFieldFromBlock(block, "maSP");
            String soLuongVal = extractFieldFromBlock(block, "soLuong");
            String giaVal = extractFieldFromBlock(block, "gia");
            if (giaVal == null) {
                giaVal = extractFieldFromBlock(block, "donGia");
            }

            if (soLuongVal != null) {
                try {
                    int soLuong = Integer.parseInt(soLuongVal.trim());
                    BigDecimal gia = BigDecimal.ZERO;
                    if (giaVal != null) {
                        gia = new BigDecimal(giaVal.replaceAll("[^0-9.]", ""));
                    }
                    if (soLuong > 0) {
                        ChiTietHoaDon ct = new ChiTietHoaDon();
                        if (maComboVal != null && !maComboVal.isEmpty() && !"null".equalsIgnoreCase(maComboVal)) {
                            ct.setMaCombo(Integer.parseInt(maComboVal.trim()));
                        }
                        if (maSPVal != null && !maSPVal.isEmpty() && !"null".equalsIgnoreCase(maSPVal)) {
                            ct.setMaSP(Integer.parseInt(maSPVal.trim()));
                        }
                        if (ct.getMaCombo() != null || ct.getMaSP() != null) {
                            ct.setSoLuong(soLuong);
                            ct.setDonGia(gia);
                            list.add(ct);
                        }
                    }
                } catch (Exception ignored) {}
            }
        }
        return list;
    }

    private String extractFieldFromBlock(String block, String field) {
        if (block == null) return null;
        String clean = block.replace("\\", "").replace("\"", "").replace("'", "");
        Pattern p = Pattern.compile("\\b" + field + "\\s*:\\s*([^,}]+)");
        Matcher m = p.matcher(clean);
        if (m.find()) {
            return m.group(1).trim();
        }
        return null;
    }

    private String extractJsonField(String json, String field) {
        if (json == null) return null;
        Pattern p = Pattern.compile("\"" + field + "\"\\s*:\\s*\"?([^,\"}]+)\"?");
        Matcher m = p.matcher(json);
        if (m.find()) {
            return m.group(1).trim();
        }
        return null;
    }

    private String extractJsonArray(String json, String field) {
        if (json == null) return null;
        int idx = json.indexOf("\"" + field + "\"");
        if (idx == -1) return null;
        int startBracket = json.indexOf("[", idx);
        if (startBracket == -1) return null;
        int depth = 0;
        for (int i = startBracket; i < json.length(); i++) {
            char c = json.charAt(i);
            if (c == '[') depth++;
            else if (c == ']') {
                depth--;
                if (depth == 0) {
                    return json.substring(startBracket, i + 1);
                }
            }
        }
        return null;
    }

    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "\\r");
    }
}
