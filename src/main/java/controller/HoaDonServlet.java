package controller;

import entity.ChiTietHoaDon;
import entity.HoaDon;
import entity.Ve;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import repository.HoaDonRepository;

import java.io.IOException;
import java.io.PrintWriter;
import java.text.DecimalFormat;
import java.util.List;
import java.util.Map;

@WebServlet(name = "HoaDonServlet", value = "/hoa-don")
public class HoaDonServlet extends HttpServlet {

    private final HoaDonRepository hoaDonRepo = new HoaDonRepository();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        String action = req.getParameter("action");
        entity.TaiKhoan user = (entity.TaiKhoan)req.getSession().getAttribute("currentUser");

        if ("payNow".equalsIgnoreCase(action) || "cancel".equalsIgnoreCase(action)) {
            resp.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
            return;
        }
        // 1. API trả về JSON chi tiết hóa đơn (cho modal xem lại & in vé)
        if ("detail".equalsIgnoreCase(action)) {
            resp.setContentType("application/json;charset=UTF-8");
            String idStr = req.getParameter("id");
            if (idStr == null || idStr.trim().isEmpty()) {
                resp.getWriter().write("{\"success\":false,\"message\":\"Thiếu mã hóa đơn\"}");
                return;
            }

            try {
                int id = Integer.parseInt(idStr.trim());
                HoaDon hd = hoaDonRepo.getById(id);
                if (hd == null) {
                    resp.getWriter().write("{\"success\":false,\"message\":\"Không tìm thấy hóa đơn #" + id + "\"}");
                    return;
                }

                DecimalFormat df = new DecimalFormat("#,##0");
                java.math.BigDecimal tongTien = hd.getTongTien() != null ? hd.getTongTien() : java.math.BigDecimal.ZERO;
                java.math.BigDecimal tienGiam = hd.getTienGiam() != null ? hd.getTienGiam() : java.math.BigDecimal.ZERO;
                java.math.BigDecimal tamTinh = tongTien.add(tienGiam);

                StringBuilder json = new StringBuilder();
                json.append("{");
                json.append("\"success\":true,");
                json.append("\"maDatVe\":").append(hd.getMaDatVe()).append(",");
                json.append("\"maHienThi\":\"").append(hd.getMaHienThi()).append("\",");
                json.append("\"ngayDat\":\"").append(escapeJson(hd.getNgayDatFormatted())).append("\",");
                json.append("\"tongTien\":").append(tongTien).append(",");
                json.append("\"tongTienFormatted\":\"").append(escapeJson(hd.getTongTienFormatted())).append("\",");
                json.append("\"tienGiam\":").append(tienGiam).append(",");
                json.append("\"tienGiamFormatted\":\"").append(escapeJson(df.format(tienGiam) + " đ")).append("\",");
                json.append("\"tamTinhFormatted\":\"").append(escapeJson(df.format(tamTinh) + " đ")).append("\",");
                json.append("\"tenKhachHang\":\"").append(escapeJson(hd.getTenKhachHang())).append("\",");
                json.append("\"sdtKhachHang\":\"").append(escapeJson(hd.getSdtKhachHang() != null ? hd.getSdtKhachHang() : "")).append("\",");
                json.append("\"tenThuNgan\":\"").append(escapeJson(hd.getTenThuNgan() != null ? hd.getTenThuNgan() : "Nhân viên")).append("\",");
                json.append("\"phuongThuc\":\"").append(escapeJson(hd.getPhuongThuc())).append("\",");
                json.append("\"trangThai\":\"").append(escapeJson(hd.getTrangThai())).append("\",");

                // Danh sách Vé
                json.append("\"veList\":[");
                List<Ve> veList = hd.getDanhSachVe();
                for (int i = 0; i < veList.size(); i++) {
                    Ve v = veList.get(i);
                    if (i > 0) json.append(",");
                    json.append("{");
                    json.append("\"maVe\":").append(v.getMaVe()).append(",");
                    json.append("\"tenGhe\":\"").append(escapeJson(v.getTenGhe())).append("\",");
                    json.append("\"tenPhim\":\"").append(escapeJson(v.getTenPhim())).append("\",");
                    json.append("\"tenPhong\":\"").append(escapeJson(v.getTenPhong())).append("\",");
                    json.append("\"ngayChieu\":\"").append(escapeJson(v.getNgayChieu())).append("\",");
                    json.append("\"gioChieu\":\"").append(escapeJson(v.getGioChieu())).append("\",");
                    json.append("\"giaVeFormatted\":\"").append(escapeJson(v.getGiaVeFormatted())).append("\",");
                    json.append("\"maQR\":\"").append(escapeJson(v.getMaQR())).append("\"");
                    json.append("}");
                }
                json.append("],");

                // Danh sách Combo
                json.append("\"comboList\":[");
                List<ChiTietHoaDon> comboList = hd.getDanhSachChiTiet();
                for (int i = 0; i < comboList.size(); i++) {
                    ChiTietHoaDon c = comboList.get(i);
                    if (i > 0) json.append(",");
                    json.append("{");
                    json.append("\"maCombo\":").append(c.getMaCombo()).append(",");
                    json.append("\"tenCombo\":\"").append(escapeJson(c.getTenCombo())).append("\",");
                    json.append("\"soLuong\":").append(c.getSoLuong()).append(",");
                    json.append("\"donGiaFormatted\":\"").append(escapeJson(c.getDonGiaFormatted())).append("\",");
                    json.append("\"thanhTienFormatted\":\"").append(escapeJson(c.getThanhTienFormatted())).append("\"");
                    json.append("}");
                }
                json.append("]");

                json.append("}");

                resp.getWriter().write(json.toString());
            } catch (Exception e) {
                e.printStackTrace();
                resp.getWriter().write("{\"success\":false,\"message\":\"Lỗi máy chủ: " + escapeJson(e.getMessage()) + "\"}");
            }
            return;
        }

        // 4. Mặc định: Hiển thị trang Quản lý hóa đơn & Thống kê
        repository.CaBanHangRepository caRepo = new repository.CaBanHangRepository();
        req.setAttribute("caDangMo", caRepo.caDuocBan(user));
        req.setAttribute("isManager", user != null && user.isQuanLyCa());
        String keyword = req.getParameter("keyword");
        String fromDate = req.getParameter("fromDate");
        String toDate = req.getParameter("toDate");
        String phuongThuc = req.getParameter("phuongThuc");
        String trangThai = req.getParameter("trangThai");

        Map<String, Object> thongKe = hoaDonRepo.getThongKe();
        List<HoaDon> list = hoaDonRepo.getAll(keyword, fromDate, toDate, phuongThuc, trangThai);

        // Phân trang (Pagination) - Mặc định 10 hóa đơn / trang
        int pageSize = 10;
        String pageSizeParam = req.getParameter("pageSize");
        if (pageSizeParam != null && !pageSizeParam.trim().isEmpty()) {
            try {
                int ps = Integer.parseInt(pageSizeParam.trim());
                if (ps > 0 && ps <= 100) pageSize = ps;
            } catch (NumberFormatException ignored) {}
        }

        int totalItems = list.size();
        int totalPages = (int) Math.ceil((double) totalItems / pageSize);
        if (totalPages <= 0) totalPages = 1;

        int currentPage = 1;
        String pageParam = req.getParameter("page");
        if (pageParam != null && !pageParam.trim().isEmpty()) {
            try {
                currentPage = Integer.parseInt(pageParam.trim());
            } catch (NumberFormatException ignored) {}
        }
        if (currentPage < 1) currentPage = 1;
        if (currentPage > totalPages) currentPage = totalPages;

        int fromIndex = (currentPage - 1) * pageSize;
        int toIndex = Math.min(fromIndex + pageSize, totalItems);
        List<HoaDon> pagedList = (totalItems > 0 && fromIndex < totalItems)
                ? list.subList(fromIndex, toIndex)
                : java.util.Collections.emptyList();

        req.setAttribute("thongKe", thongKe);
        req.setAttribute("danhSachHoaDon", pagedList);
        req.setAttribute("currentPage", currentPage);
        req.setAttribute("totalPages", totalPages);
        req.setAttribute("pageSize", pageSize);
        req.setAttribute("totalItems", totalItems);
        req.setAttribute("fromIndex", totalItems > 0 ? (fromIndex + 1) : 0);
        req.setAttribute("toIndex", toIndex);
        req.setAttribute("keyword", keyword);
        req.setAttribute("fromDate", fromDate);
        req.setAttribute("toDate", toDate);
        req.setAttribute("phuongThuc", phuongThuc);
        req.setAttribute("trangThai", trangThai);

        req.getRequestDispatcher("/hoa-don/view.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");
        entity.TaiKhoan user = (entity.TaiKhoan) req.getSession().getAttribute("currentUser");
        if (user == null) {
            resp.sendError(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        // 2. API Thu tiền hóa đơn Chờ thanh toán
        if ("payNow".equalsIgnoreCase(action)) {
            resp.setContentType("application/json;charset=UTF-8");
            String idStr = req.getParameter("id");
            String phuongThuc = req.getParameter("phuongThuc");
            if (idStr == null || idStr.trim().isEmpty()) {
                resp.getWriter().write("{\"success\":false,\"message\":\"Thiếu mã hóa đơn cần thu tiền!\"}");
                return;
            }
            try {
                int id = Integer.parseInt(idStr.trim());
                int maCaInt = resolveMaCaForAction(req.getParameter("maCa"), user);
                boolean ok = hoaDonRepo.hoanTatThanhToan(id, user.getMaTK(), phuongThuc, null, maCaInt);
                if (ok) {
                    resp.getWriter().write("{\"success\":true,\"message\":\"Đã thu tiền và hoàn tất hóa đơn #" + id + " thành công!\",\"maDatVe\":" + id + "}");
                } else {
                    String errDetail = hoaDonRepo.getLastError();
                    String msg = (errDetail != null && !errDetail.trim().isEmpty())
                            ? errDetail
                            : ("Không thể cập nhật thanh toán cho hóa đơn #" + id);
                    resp.getWriter().write("{\"success\":false,\"message\":\"" + escapeJson(msg) + "\"}");
                }
            } catch (Exception e) {
                e.printStackTrace();
                resp.getWriter().write("{\"success\":false,\"message\":\"Lỗi: " + escapeJson(e.getMessage()) + "\"}");
            }
            return;
        }

        // 3. API Hủy đơn hàng Chờ thanh toán
        if ("cancel".equalsIgnoreCase(action)) {
            resp.setContentType("application/json;charset=UTF-8");
            String idStr = req.getParameter("id");
            if (idStr == null || idStr.trim().isEmpty()) {
                resp.getWriter().write("{\"success\":false,\"message\":\"Thiếu mã hóa đơn cần hủy!\"}");
                return;
            }
            try {
                int id = Integer.parseInt(idStr.trim());
                int maCaInt = resolveMaCaForAction(req.getParameter("maCa"), user);
                boolean ok = hoaDonRepo.huyHoaDon(id, user.getMaTK(), maCaInt);
                if (ok) {
                    resp.getWriter().write("{\"success\":true,\"message\":\"Đã hủy hóa đơn #" + id + " và giải phóng ghế thành công!\"}");
                } else {
                    resp.getWriter().write("{\"success\":false,\"message\":\"Không thể hủy hóa đơn #" + id + "\"}");
                }
            } catch (Exception e) {
                e.printStackTrace();
                resp.getWriter().write("{\"success\":false,\"message\":\"Lỗi: " + escapeJson(e.getMessage()) + "\"}");
            }
            return;
        }

        resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
    }

    private int resolveMaCaForAction(String maCaParam, entity.TaiKhoan user) throws java.sql.SQLException {
        repository.CaBanHangRepository caRepo = new repository.CaBanHangRepository();
        if (!caRepo.isMigrationReady()) {
            return (maCaParam != null && maCaParam.matches("[1-9][0-9]{0,8}")) ? Integer.parseInt(maCaParam) : 0;
        }
        entity.CaBanHang ca = caRepo.caDuocBan(user);
        if (ca != null && ca.getMaCa() != null) {
            return ca.getMaCa();
        }
        if (user != null && user.isQuanLyCa()) {
            throw new IllegalStateException("Chưa có ca bán hàng đang mở! Vui lòng vào Ca bán hàng để Mở ca trước khi thu tiền hoặc hủy hóa đơn.");
        }
        throw new IllegalStateException("Chưa có ca bán hàng đang mở cho bạn. Vui lòng báo Quản lý mở ca & phân công đứng quầy.");
    }

    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "\\r");
    }
}
