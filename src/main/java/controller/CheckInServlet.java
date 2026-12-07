package controller;

import entity.Ve;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import repository.HoaDonRepository;

import java.io.BufferedReader;
import java.io.IOException;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.List;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Controller Soát vé (Check-in) trước khi vào phòng chiếu phim CINEMAX
 * Nghiệp vụ:
 * 1. Nhận mã vé hoặc mã QR từ máy quét mã vạch / camera / thu ngân gõ tay
 * 2. Kiểm tra tính hợp lệ: Vé tồn tại? Đã thanh toán chưa? Có bị hủy không?
 * 3. Chống gian lận: Kiểm tra vé đã check-in vào phòng trước đó hay chưa (tránh 1 vé dùng nhiều lần)
 * 4. Nếu hợp lệ: Cập nhật trạng thái vé thành "Đã check-in", trả về thông tin phim, phòng, ghế để khách vào
 */
@WebServlet(name = "CheckInServlet", value = "/check-in")
public class CheckInServlet extends HttpServlet {

    private final HoaDonRepository hoaDonRepo = new HoaDonRepository();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        // Đọc bộ lọc kiểm soát ca trực
        String maSuatStr = req.getParameter("maSuat");
        Integer maSuatFilter = null;
        if (maSuatStr != null && !maSuatStr.trim().isEmpty()) {
            try {
                maSuatFilter = Integer.parseInt(maSuatStr.trim());
            } catch (NumberFormatException ignored) {}
        }
        String trangThaiFilter = req.getParameter("trangThai");
        if (trangThaiFilter == null || trangThaiFilter.trim().isEmpty()) {
            trangThaiFilter = "Đã check-in";
        } else {
            trangThaiFilter = trangThaiFilter.trim();
        }
        String keywordFilter = req.getParameter("keyword");

        // Lấy danh sách vé kiểm soát & suất chiếu hôm nay
        List<Ve> lichSuCheckIn = hoaDonRepo.getLichSuCheckIn(maSuatFilter, trangThaiFilter, keywordFilter);
        req.setAttribute("lichSuCheckIn", lichSuCheckIn);
        req.setAttribute("suatChieuHomNay", hoaDonRepo.getSuatChieuCheckInHomNay());
        req.setAttribute("filterMaSuat", maSuatFilter);
        req.setAttribute("filterTrangThai", trangThaiFilter);
        req.setAttribute("filterKeyword", keywordFilter != null ? keywordFilter.trim() : "");

        // Lấy thống kê soát vé trong ngày hôm nay
        Map<String, Object> thongKeCheckIn = hoaDonRepo.getThongKeCheckInHomNay();
        req.setAttribute("thongKeCheckIn", thongKeCheckIn);

        // Chuyển tiếp tới giao diện soát vé
        req.getRequestDispatcher("/check-in/view.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=UTF-8");

        // Đọc mã QR / mã vé gửi lên (Hỗ trợ cả form POST lẫn JSON body)
        String code = req.getParameter("code");
        String forceStr = req.getParameter("forceCheckIn");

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
            code = extractJsonField(jsonBody, "code");
            if (forceStr == null) {
                forceStr = extractJsonField(jsonBody, "forceCheckIn");
            }
        }

        boolean forceCheckIn = "true".equalsIgnoreCase(forceStr) || "1".equals(forceStr);
        Map<String, Object> result;

        if (code == null || code.trim().isEmpty()) {
            resp.getWriter().write("{\"success\":false,\"statusCode\":\"INVALID_INPUT\",\"message\":\"Vui lòng nhập hoặc quét mã vé (#VE... / MaQR)!\"}");
            return;
        }
        result = hoaDonRepo.kiemTraVaCheckInVe(code.trim(), forceCheckIn);

        boolean success = Boolean.TRUE.equals(result.get("success"));
        boolean canForce = Boolean.TRUE.equals(result.get("canForce"));
        String statusCode = (String) result.get("statusCode");
        String message = (String) result.get("message");
        Ve ve = (Ve) result.get("ve");
        String tenKhachHang = (String) result.get("tenKhachHang");
        String sdtKhachHang = (String) result.get("sdtKhachHang");
        Integer tongVeDon = (Integer) result.get("tongVeDon");
        Integer daCheckInDon = (Integer) result.get("daCheckInDon");
        String comboSummary = (String) result.get("comboSummary");
        @SuppressWarnings("unchecked")
        List<Ve> orderTickets = (List<Ve>) result.get("orderTickets");
        @SuppressWarnings("unchecked")
        List<Ve> checkedTickets = (List<Ve>) result.get("checkedTickets");

        SimpleDateFormat sdf = new SimpleDateFormat("HH:mm:ss dd/MM/yyyy");
        String nowStr = sdf.format(new Date());

        StringBuilder json = new StringBuilder();
        json.append("{");
        json.append("\"success\":").append(success).append(",");
        json.append("\"canForce\":").append(canForce).append(",");
        json.append("\"statusCode\":\"").append(escapeJson(statusCode)).append("\",");
        json.append("\"message\":\"").append(escapeJson(message)).append("\",");
        json.append("\"tenKhachHang\":\"").append(escapeJson(tenKhachHang != null ? tenKhachHang : "")).append("\",");
        json.append("\"sdtKhachHang\":\"").append(escapeJson(sdtKhachHang != null ? sdtKhachHang : "")).append("\",");
        json.append("\"tongVeDon\":").append(tongVeDon != null ? tongVeDon : 0).append(",");
        json.append("\"daCheckInDon\":").append(daCheckInDon != null ? daCheckInDon : 0).append(",");
        json.append("\"comboSummary\":\"").append(escapeJson(comboSummary != null ? comboSummary : "")).append("\",");
        json.append("\"thoiGianCheckIn\":\"").append(escapeJson(nowStr)).append("\"");

        if (ve != null) {
            json.append(",\"ve\":");
            appendVeJson(json, ve);
        }
        if (orderTickets != null) {
            json.append(",\"orderTickets\":[");
            for (int i = 0; i < orderTickets.size(); i++) {
                if (i > 0) json.append(",");
                appendVeJson(json, orderTickets.get(i));
            }
            json.append("]");
        }
        if (checkedTickets != null) {
            json.append(",\"checkedTickets\":[");
            for (int i = 0; i < checkedTickets.size(); i++) {
                if (i > 0) json.append(",");
                appendVeJson(json, checkedTickets.get(i));
            }
            json.append("]");
        }

        json.append("}");

        resp.getWriter().write(json.toString());
    }

    private void appendVeJson(StringBuilder json, Ve ve) {
        json.append("{");
        json.append("\"maVe\":").append(ve.getMaVe()).append(",");
        json.append("\"maDatVe\":").append(ve.getMaDatVe()).append(",");
        json.append("\"tenGhe\":\"").append(escapeJson(ve.getTenGhe())).append("\",");
        json.append("\"tenPhim\":\"").append(escapeJson(ve.getTenPhim())).append("\",");
        json.append("\"tenPhong\":\"").append(escapeJson(ve.getTenPhong())).append("\",");
        json.append("\"gioChieu\":\"").append(escapeJson(ve.getGioChieu())).append("\",");
        json.append("\"ngayChieu\":\"").append(escapeJson(ve.getNgayChieu())).append("\",");
        json.append("\"giaVeFormatted\":\"").append(escapeJson(ve.getGiaVeFormatted())).append("\",");
        json.append("\"maQR\":\"").append(escapeJson(ve.getMaQR())).append("\",");
        json.append("\"trangThai\":\"").append(escapeJson(ve.getTrangThai())).append("\"");
        json.append("}");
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

    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "\\r");
    }
}
