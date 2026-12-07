package controller;

import entity.ChiTietCombo;
import entity.Combo;
import entity.SanPham;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import repository.ComboRepository;
import repository.SanPhamRepository;
import util.AnhDanhMuc;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

// Controller điều phối toàn bộ chức năng Quản lý Combo bắp nước
// URL: /quan-ly-combo
// Chức năng: Xem danh sách, Tìm kiếm, Thêm, Sửa, Xem chi tiết JSON
// Tra cứu chức năng: docs/TRA_CUU_COMBO_SAN_PHAM_THONG_KE.txt
@WebServlet(name = "ComboServlet", urlPatterns = {"/quan-ly-combo"})
@MultipartConfig(maxFileSize = AnhDanhMuc.GIOI_HAN_TEP, maxRequestSize = AnhDanhMuc.GIOI_HAN_YEU_CAU)
public class ComboServlet extends HttpServlet {

    private final ComboRepository comboRepo = new ComboRepository();
    private final SanPhamRepository sanPhamRepo = new SanPhamRepository();

    // ======================== XỬ LÝ GET ========================

    @Override
    // [CB-MO-TRANG] Bấm vào Quản lý combo thì code nào chạy đầu tiên?
    // doGet tạo token cho phiên làm việc, rồi gọi xuLyGet để chọn cách xử lý theo action.
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            if (req.getSession().getAttribute("comboToken") == null)
                req.getSession().setAttribute("comboToken", java.util.UUID.randomUUID().toString());
            req.setAttribute("tonKhaDung", util.GiuChoCombo.INSTANCE.snapshot(this::docTonKho));
            xuLyGet(req, resp);
        } catch (IllegalArgumentException e) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Mã combo không hợp lệ.");
        }
        catch (RuntimeException e) {
            log("Không tải được combo", e);
            resp.sendError(500, "Không tải được dữ liệu combo. Vui lòng thử lại.");
        }
    }

    protected void xuLyGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        // Đọc tham số action từ URL, mặc định là "list"
        String action = req.getParameter("action");
        if (action == null || action.trim().isEmpty()) {
            action = "list";
        }

        // Điều hướng tới hàm xử lý tương ứng
        switch (action) {
            case "search":   timKiemCombo(req, resp);    break;  // ?action=search
            case "edit":     moFormSua(req, resp);       break;  // ?action=edit&id=1
            case "delete":   resp.sendError(405);        break;
            case "tonKho": traTonKho(req,resp); break;
            case "chiTiet":  traChiTietJson(req, resp);  break;  // ?action=chiTiet&id=1
            default:         hienThiDanhSach(req, resp); break;  // Mặc định: hiển thị danh sách
        }
    }

    // ======================== XỬ LÝ POST ========================

    @Override
    // [CB-NHAN-FORM] Bấm Lưu combo thì code nào nhận yêu cầu?
    // doPost so token gửi lên với token trong phiên. add/update gọi luuCombo.
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws IOException, ServletException {

        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");
        if (!AnhDanhMuc.docForm(req, resp)) return;

        try {
            // Token bảo vệ thao tác thay đổi dữ liệu combo.
            Object token = req.getSession().getAttribute("comboToken");
            if (token == null || !token.equals(req.getParameter("token"))) {
                resp.sendError(403, "Phiên làm việc không hợp lệ. Hãy tải lại trang.");
                return;
            }
            String action = req.getParameter("action");
            if ("giuCho".equals(action) || "huyGiuCho".equals(action)) { giuCho(req,resp); return; }
            if ("add".equals(action)) luuCombo(req, resp, true);
            else if ("update".equals(action)) luuCombo(req, resp, false);
            else resp.sendError(400);
        } catch (RuntimeException e) {
            String draft=req.getParameter("banNhap");
            if(draft!=null && draft.matches("[a-fA-F0-9-]{36}"))
                util.GiuChoCombo.INSTANCE.release(req.getSession().getId()+":"+draft,Long.MAX_VALUE);
            log("Không lưu được combo", e);
            String message;
            if (e instanceof IllegalArgumentException) {
                message = e.getMessage();
            } else {
                message = "Không thể lưu dữ liệu. Vui lòng thử lại.";
            }
            String edit = "update".equals(req.getParameter("action")) ? "&action=edit&id="
                + java.net.URLEncoder.encode(java.util.Objects.toString(req.getParameter("maCombo"), ""), java.nio.charset.StandardCharsets.UTF_8) : "";
            resp.sendRedirect(req.getContextPath() + "/quan-ly-combo?msg=error" + edit + "&error="
                + java.net.URLEncoder.encode(message, java.nio.charset.StandardCharsets.UTF_8));
        }
    }

    // ======================== CÁC HÀM XỬ LÝ ========================

    // [CB-DANH-SACH] Danh sách combo và danh sách món để chọn lấy ở đâu?
    // comboRepo.getAll lấy combo, sanPhamRepo.getAllDangKinhDoanh lấy món đang kinh doanh.
    private void hienThiDanhSach(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        util.PhanTrangDanhMuc.apply(req, "dsCombo", comboRepo.getAll());           // Danh sách combo
        req.setAttribute("dsSanPham", sanPhamRepo.getAllDangKinhDoanh()); // Sản phẩm đang bán
        req.getRequestDispatcher("/quanLyCombo.jsp").forward(req, resp);
    }

    // [CB-TIM-KIEM] Bấm Tìm kiếm combo thì chạy đoạn nào?
    // Hàm nhận keyword và trangThai, rồi chuyển hai giá trị đó cho comboRepo.search.
    private void timKiemCombo(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String keyword = req.getParameter("keyword");
        String trangThai = req.getParameter("trangThai");

        util.PhanTrangDanhMuc.apply(req, "dsCombo", comboRepo.search(keyword, trangThai));
        req.setAttribute("dsSanPham", sanPhamRepo.getAllDangKinhDoanh());
        req.setAttribute("keyword", keyword);           // Giữ lại từ khóa trên ô tìm kiếm
        req.setAttribute("trangThaiLoc", trangThai);    // Giữ lại trạng thái đã chọn
        req.getRequestDispatcher("/quanLyCombo.jsp").forward(req, resp);
    }

    // [CB-MO-SUA] Bấm Sửa thì thông tin cũ và các món đã chọn lấy ở đâu?
    // getOne lấy combo, getChiTiet lấy thành phần. Map theo mã món giúp điền lại ô đã chọn.
    // Giữ cả món cũ đã ngừng kinh doanh và gửi version để so sánh khi lưu.
    private void moFormSua(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String maCombo = req.getParameter("id");
        Combo editCombo = comboRepo.getOne(maCombo);
        if (editCombo == null) {
            resp.sendRedirect(req.getContextPath() + "/quan-ly-combo?msg=invalid_data");
            return;
        }
        List<ChiTietCombo> editChiTiet = comboRepo.getChiTiet(maCombo);

        // Chuyển danh sách chi tiết → Map<MaSP, ChiTietCombo>
        // để JSP tra cứu nhanh xem sản phẩm nào đã tích checkbox
        Map<Integer, ChiTietCombo> editChiTietMap = new LinkedHashMap<>();
        if (editChiTiet != null) {
            for (ChiTietCombo ct : editChiTiet) {
                editChiTietMap.put(ct.getMaSP(), ct);
            }
        }

        util.PhanTrangDanhMuc.apply(req, "dsCombo", comboRepo.getAll());
        req.setAttribute("editCombo", editCombo);           // Thông tin combo đang sửa
        req.setAttribute("editChiTietMap", editChiTietMap); // Map sản phẩm đã chọn
        // Giữ cả sản phẩm cũ đã ngừng bán để việc sửa không làm mất chi tiết.
        Map<Integer, SanPham> sanPhamChon = new LinkedHashMap<>();
        List<SanPham> dangBan = sanPhamRepo.getAllDangKinhDoanh();
        req.setAttribute("dsSanPham", dangBan);
        for (SanPham sp : dangBan) {
            sanPhamChon.put(sp.getMaSP(), sp);
        }
        for (ChiTietCombo ct : editChiTiet) {
            if (!sanPhamChon.containsKey(ct.getMaSP())) {
                sanPhamChon.put(ct.getMaSP(), ct.getSanPham());
            }
        }
        req.setAttribute("dsSanPhamSua", new ArrayList<>(sanPhamChon.values()));
        req.setAttribute("version", comboRepo.fingerprint(editCombo, editChiTiet));
        req.getRequestDispatcher("/quanLyCombo.jsp").forward(req, resp);
    }

    // [CB-LUU] Thêm và sửa combo dùng chung đoạn code nào?
    // luuCombo đọc thông tin, món, mức giảm và ảnh. Dòng comboRepo.save chuyển dữ liệu đi tính giá và lưu.
    private void luuCombo(HttpServletRequest req, HttpServletResponse resp, boolean adding)
            throws IOException, ServletException {
        String id;
        if (adding) {
            id = null;
        } else {
            id = req.getParameter("maCombo");
        }
        Combo combo = docThongTinCombo(req, id);
        if (combo == null) throw new IllegalArgumentException("Kiểm tra mã, tên, mô tả, trạng thái và tên ảnh (jpg, jpeg, png, webp).");
        if (adding) combo.setTrangThai("Đang bán");
        List<ChiTietCombo> details = docDanhSachChiTiet(req, combo.getMaCombo());
        String rate = req.getParameter("giamGia");
        int discount;
        try { discount = Integer.parseInt(rate); }
        catch (Exception e) { throw new IllegalArgumentException("Hãy chọn mức giảm giá."); }
        int quantity;
        try{quantity=Integer.parseInt(req.getParameter("soLuongTao"));}
        catch(Exception ex){throw new IllegalArgumentException("Hãy nhập số combo tạo mới hoặc tạo thêm.");}
        if(quantity<(adding?1:0))throw new IllegalArgumentException("Số lượng combo không hợp lệ.");
        Map<Integer, BigDecimal> displayedPrices = new LinkedHashMap<>();
        if (adding || discount != -1) {
            for (ChiTietCombo detail : details) {
                String price = req.getParameter("ctGia_" + detail.getMaSP());
                try {
                    displayedPrices.put(detail.getMaSP(), new BigDecimal(price));
                } catch (NumberFormatException | NullPointerException e) {
                    throw new IllegalArgumentException("Thiếu giá thành phần combo. Hãy tải lại trang.");
                }
            }
        }
        // [CB-ANH] Ảnh combo được tải ở đâu và xử lý thế nào khi lưu thất bại?
        // AnhDanhMuc.luu nhận ảnh mới. finally dọn tệp mới nếu cơ sở dữ liệu chưa lưu thành công.
        String anhMoi = AnhDanhMuc.luu(req);
        if (anhMoi != null) combo.setHinhAnh(anhMoi);
        boolean daLuu = false;
        try {
            daLuu = util.GiuChoCombo.INSTANCE.save(khoaBanNhap(req, false), this::docTonKho, nguyenLieu(req,details,quantity),
                () -> comboRepo.save(combo, details, discount, adding, req.getParameter("version"), displayedPrices, quantity));
        } finally {
            if (!daLuu) AnhDanhMuc.huyTepMoi(anhMoi);
        }
        resp.sendRedirect(req.getContextPath() + "/quan-ly-combo?msg=" + (adding ? "add_ok" : "update_ok"));
    }

    // [CB-CHI-TIET] Bấm Xem chi tiết thì danh sách món được trả ở đâu?
    // getChiTiet lấy món theo id. Vòng lặp đóng gói từng món thành JSON để trình duyệt hiển thị.
    private void traChiTietJson(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {
        String maCombo = req.getParameter("id");
        List<ChiTietCombo> dsChiTiet = comboRepo.getChiTiet(maCombo);

        resp.setContentType("application/json;charset=UTF-8");

        // Ghép JSON thủ công (không dùng thư viện bên ngoài)
        StringBuilder json = new StringBuilder("[");
        for (int i = 0; i < dsChiTiet.size(); i++) {
            ChiTietCombo ct = dsChiTiet.get(i);
            SanPham sp = ct.getSanPham();

            if (i > 0) json.append(","); // Dấu phẩy ngăn cách giữa các phần tử

            json.append("{")
                    .append("\"maSP\":\"").append(ct.getMaSP()).append("\",")
                    .append("\"tenSP\":\"").append(escapeJson(sp != null ? sp.getTenSP() : "")).append("\",")
                    .append("\"donViTinh\":\"").append(escapeJson(sp != null ? sp.getDonViTinh() : "")).append("\",")
                    .append("\"soLuong\":").append(ct.getSoLuong()).append(",")
                    .append("\"giaBan\":").append(sp != null && sp.getGiaBan() != null ? sp.getGiaBan().toPlainString() : "0").append(",")
                    .append("\"ghiChu\":\"").append(escapeJson(ct.getGhiChu())).append("\"")
                    .append("}");
        }
        json.append("]");
        resp.getWriter().write(json.toString());
    }

    private void traTonKho(HttpServletRequest req,HttpServletResponse resp) throws IOException {
        resp.setContentType("application/json;charset=UTF-8");resp.setHeader("Cache-Control","no-store");
        Map<Integer,String> states=new LinkedHashMap<>();
        Map<Integer,Integer> available=util.GiuChoCombo.INSTANCE.snapshot(()->{
            Map<Integer,Integer> stock=new LinkedHashMap<>();
            for(SanPham product:sanPhamRepo.getAll()){
                stock.put(product.getMaSP(),product.getSoLuongTon());
                states.put(product.getMaSP(),product.getTrangThai());
            }
            return stock;
        });
        StringBuilder json=new StringBuilder("{\"sanPham\":{");boolean first=true;
        for(Map.Entry<Integer,Integer> p:available.entrySet()){
            if(!first)json.append(",");first=false;
            json.append("\"").append(p.getKey()).append("\":").append(p.getValue());
        }
        json.append("},\"trangThai\":{");first=true;
        for(Map.Entry<Integer,String> state:states.entrySet()){
            if(!first)json.append(",");first=false;
            json.append("\"").append(state.getKey()).append("\":\"").append(escapeJson(state.getValue())).append("\"");
        }
        json.append("},\"combo\":{");first=true;
        List<Combo> combos=comboRepo.getAll();
        for(Combo c:combos){
            if(!first)json.append(",");first=false;
            json.append("\"").append(c.getMaCombo()).append("\":").append(c.getSoLuongTon());
        }
        json.append("},\"trangThaiCombo\":{");first=true;
        for(Combo c:combos){
            if(!first)json.append(",");first=false;
            json.append("\"").append(c.getMaCombo()).append("\":\"").append(escapeJson(c.getTrangThai())).append("\"");
        }
        json.append("},\"giuCho\":{");first=true;
        for(Map.Entry<String,Map<Integer,Integer>> entry:util.GiuChoCombo.INSTANCE.own(req.getSession().getId()).entrySet()){
            if(!first)json.append(",");first=false;
            json.append("\"").append(entry.getKey()).append("\":{");boolean itemFirst=true;
            for(Map.Entry<Integer,Integer> item:entry.getValue().entrySet()){
                if(!itemFirst)json.append(",");itemFirst=false;
                json.append("\"").append(item.getKey()).append("\":").append(item.getValue());
            }
            json.append("}");
        }
        resp.getWriter().write(json.append("}}").toString());
    }

    private Map<Integer,Integer> docTonKho() {
        Map<Integer,Integer> stock=new LinkedHashMap<>();
        for(SanPham sp:sanPhamRepo.getAll()) stock.put(sp.getMaSP(),sp.getSoLuongTon());
        return stock;
    }
    private String khoaBanNhap(HttpServletRequest req, boolean required) {
        String id=req.getParameter("banNhap");
        if(id==null && !required)return req.getSession().getId()+":legacy";
        if(id==null || !id.matches("[a-fA-F0-9-]{36}"))throw new IllegalArgumentException("Mã bản nháp không hợp lệ.");
        return req.getSession().getId()+":"+id;
    }
    private Map<Integer,Integer> nguyenLieu(HttpServletRequest req,List<ChiTietCombo> details,int quantity) {
        Combo current=null;
        List<ChiTietCombo> previous=new ArrayList<>();
        String id=req.getParameter("maCombo");
        if(id!=null && !id.isBlank()){
            current=comboRepo.getOne(id);
            if(current==null)throw new IllegalArgumentException("Combo không còn tồn tại.");
            previous=comboRepo.getChiTiet(id);
            if(!comboRepo.fingerprint(current,previous).equals(req.getParameter("version")))
                throw new IllegalArgumentException("Combo đã thay đổi. Hãy tải lại trang.");
        }
        return util.DieuChinhKhoCombo.canThem(util.DieuChinhKhoCombo.chenhLech(previous,details,current==null?0:current.getSoLuongTon(),quantity));
    }
    private void giuCho(HttpServletRequest req,HttpServletResponse resp) throws IOException {
        resp.setContentType("text/plain;charset=UTF-8");resp.setHeader("Cache-Control","no-store");
        try {
            String key=khoaBanNhap(req,true);
            long revision;
            try {revision=Long.parseLong(req.getParameter("thuTu"));if(revision<1)throw new NumberFormatException();}
            catch(Exception e){throw new IllegalArgumentException("Thứ tự cập nhật không hợp lệ.");}
            if("huyGiuCho".equals(req.getParameter("action"))) util.GiuChoCombo.INSTANCE.release(key,revision);
            else {
                int quantity;
                try { quantity=Integer.parseInt(req.getParameter("soLuongTao")); }
                catch(Exception e){throw new IllegalArgumentException("Số combo không hợp lệ.");}
                Map<Integer,Integer> items=nguyenLieu(req,docDanhSachChiTiet(req,null),quantity);
                for(SanPham sp:sanPhamRepo.getAll())
                    if(items.containsKey(sp.getMaSP()) && !"Đang kinh doanh".equals(sp.getTrangThai()))
                        throw new IllegalArgumentException("Sản phẩm đã ngừng bán.");
                util.GiuChoCombo.INSTANCE.reserve(key,this::docTonKho,items,revision);
            }
            resp.getWriter().write("OK");
        } catch(IllegalArgumentException e) {
            resp.setStatus(409);resp.getWriter().write(e.getMessage());
        }
    }

    // ======================== HÀM HỖ TRỢ ========================

    // [CB-DOC-FORM] Đoạn nào kiểm tra tên, mô tả, mã, tên ảnh và trạng thái combo?
    // docThongTinCombo đọc các ô nhập và tạo đối tượng Combo. Dữ liệu sai thì trả null.
    private Combo docThongTinCombo(HttpServletRequest req, String maCombo) {
        try {
            String tenCombo = req.getParameter("tenCombo");
            String moTa = req.getParameter("moTa");
            String hinhAnh = req.getParameter("hinhAnh");
            String trangThai;
            if ("add".equals(req.getParameter("action"))) {
                trangThai = "Đang bán";
            } else {
                trangThai = req.getParameter("trangThai");
            }

            // [CB-KIEM-TRA] Mã sửa phải hợp lệ; mã thêm do SQL tự cấp.
            Integer comboId;
            if ("add".equals(req.getParameter("action"))) {
                comboId = null;
            } else {
                comboId = util.DatabaseId.parse(maCombo);
            }
            if (tenCombo == null || tenCombo.trim().isEmpty()) {
                return null;
            }
            // Trạng thái mặc định "Đang bán" nếu không truyền
            if (trangThai == null || trangThai.trim().isEmpty()) {
                trangThai = "Đang bán";
            }

            // Tên ảnh tĩnh do form cũ gửi lên vẫn được hỗ trợ. Form mới gửi file tepAnh.
            String tenAnh;
            if (hinhAnh != null) {
                tenAnh = hinhAnh.trim();
            } else {
                tenAnh = "";
            }
            if (!tenAnh.isEmpty() && !tenAnh.contains(".")) {
                tenAnh = tenAnh + ".jpg";
            }

            // Kiểm tra giới hạn cột trước khi ghi xuống cơ sở dữ liệu.
            if (tenCombo.trim().length() > 100
                    || (moTa != null && moTa.trim().length() > 255)
                    || (!tenAnh.isEmpty() && !tenAnh.toLowerCase(java.util.Locale.ROOT).matches(".+\\.(jpg|jpeg|png|webp)"))
                    || tenAnh.length() > 255 || tenAnh.contains("/") || tenAnh.contains("\\") || AnhDanhMuc.laAnhDaTai(tenAnh)
                    || !("Đang bán".equals(trangThai.trim()) || "Ngừng bán".equals(trangThai.trim()))) {
                return null;
            }
            // Giá tạm bằng 0; repository tính lại từ giá sản phẩm trong database trước khi lưu.
            return new Combo(comboId, tenCombo.trim(), BigDecimal.ZERO,
                    moTa != null ? moTa.trim() : "", tenAnh, trangThai.trim());
        } catch (IllegalArgumentException e) {
            return null; // Mã hoặc dữ liệu form không hợp lệ.
        }
    }

    // Đọc danh sách sản phẩm đã tích checkbox từ form
    // Cấu trúc form: checkbox name="ctMaSP" value="1"
    //                input name="ctSoLuong_1", input name="ctGhiChu_1"
    // [CB-DOC-MON] Đoạn nào đọc từng món đã tích và kiểm tra số lượng?
    // Vòng lặp đọc ctMaSP và các ô có hậu tố mã món. Map chỉ giữ một dòng cho mỗi mã sản phẩm.
    private List<ChiTietCombo> docDanhSachChiTiet(HttpServletRequest req, Integer maCombo) {
        String[] selectedMaSPs = req.getParameterValues("ctMaSP"); // Mảng mã SP đã tích
        Map<Integer, ChiTietCombo> map = new LinkedHashMap<>();     // Dùng Map tránh trùng

        if (selectedMaSPs != null) {
            for (String rawMa : selectedMaSPs) {
                Integer maSP = util.DatabaseId.parse(rawMa);

                // Số lượng bắt buộc là số nguyên từ 1 trở lên.
                int sl = 0;
                String slStr = req.getParameter("ctSoLuong_" + maSP);
                try {
                    if (slStr != null && !slStr.trim().isEmpty()) {
                        sl = Integer.parseInt(slStr.trim());
                    }
                } catch (NumberFormatException ignored) {
                    throw new IllegalArgumentException("Số lượng phải là số nguyên dương.");
                }

                // Đọc ghi chú
                String ghiChu = req.getParameter("ctGhiChu_" + maSP);
                if (sl < 1 || (ghiChu != null && ghiChu.trim().length() > 100)) {
                    throw new IllegalArgumentException("Số lượng phải từ 1; ghi chú tối đa 100 ký tự.");
                }
                map.put(maSP, new ChiTietCombo(maCombo, maSP, sl, ghiChu != null ? ghiChu.trim() : ""));
            }
        }
        return new ArrayList<>(map.values());
    }

    // Escape ký tự đặc biệt khi ghép chuỗi JSON thủ công
    // [CB-JSON] Đổi dấu nháy, gạch chéo và ký tự điều khiển thành chuỗi JSON hợp lệ.
    private String escapeJson(String s) {
        if (s == null) return "";
        StringBuilder result = new StringBuilder();
        // JSON yêu cầu escape toàn bộ ký tự điều khiển, kể cả tab trong ghi chú.
        for (char c : s.toCharArray()) {
            if (c == '"' || c == '\\') result.append('\\').append(c);
            else if (c < 32) result.append(String.format("\\u%04x", (int) c));
            else result.append(c);
        }
        return result.toString();
    }
}
