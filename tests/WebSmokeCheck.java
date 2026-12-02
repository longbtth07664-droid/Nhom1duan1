import org.apache.catalina.startup.Tomcat;
import java.net.*;
import java.net.http.*;
import java.nio.file.*;
import java.time.Duration;
import java.awt.image.BufferedImage;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.lang.reflect.Proxy;
import java.util.regex.Pattern;
import javax.imageio.ImageIO;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.Part;
import util.AnhDanhMuc;

/** Tomcat riêng, cổng ngẫu nhiên, chỉ đọc dữ liệu nghiệp vụ qua các trang. */
public class WebSmokeCheck {
    static void check(boolean ok, String reason) {
        if (!ok) throw new AssertionError(reason);
    }

    static String createUploadFixture() throws Exception {
        ByteArrayOutputStream bytes = new ByteArrayOutputStream();
        ImageIO.write(new BufferedImage(8, 8, BufferedImage.TYPE_INT_RGB), "png", bytes);
        Part file = (Part) Proxy.newProxyInstance(Part.class.getClassLoader(), new Class<?>[]{Part.class},
                (proxy, method, args) -> {
                    if (method.getName().equals("getSize")) return (long) bytes.size();
                    if (method.getName().equals("getInputStream")) return new ByteArrayInputStream(bytes.toByteArray());
                    throw new UnsupportedOperationException(method.getName());
                });
        HttpServletRequest request = (HttpServletRequest) Proxy.newProxyInstance(
                HttpServletRequest.class.getClassLoader(), new Class<?>[]{HttpServletRequest.class}, (proxy, method, args) -> {
                    if (method.getName().equals("getContentType")) return "multipart/form-data";
                    if (method.getName().equals("getPart")) return file;
                    throw new UnsupportedOperationException(method.getName());
                });
        return AnhDanhMuc.luu(request);
    }

    static void rejectFakeUpload(HttpClient client, String base, String path, String html) throws Exception {
        var token = Pattern.compile("name=\"token\" value=\"([^\"]+)\"").matcher(html);
        check(token.find(), "Photo upload form has a token");
        String boundary = "CatalogImageCheck";
        String[] fields = path.contains("san-pham")
                ? new String[]{"tenSP", "Ảnh thử", "loaiSP", "Bắp", "donViTinh", "Hộp", "giaBan", "25000", "soLuongTon", "10"}
                : new String[]{"tenCombo", "Ảnh thử", "ctMaSP", "1", "ctSoLuong_1", "1", "ctGia_1", "45000", "giamGia", "0", "soLuongTao", "1"};
        StringBuilder body = new StringBuilder();
        multipartField(body, boundary, "action", "add");
        multipartField(body, boundary, "token", token.group(1));
        for (int i = 0; i < fields.length; i += 2) multipartField(body, boundary, fields[i], fields[i + 1]);
        body.append("--").append(boundary).append("\r\nContent-Disposition: form-data; name=\"tepAnh\"; filename=\"fake.png\"\r\n")
                .append("Content-Type: image/png\r\n\r\nFile khong phai anh\r\n--").append(boundary).append("--\r\n");
        HttpResponse<String> response = client.send(HttpRequest.newBuilder(URI.create(base + path))
                .header("Content-Type", "multipart/form-data; boundary=" + boundary)
                .POST(HttpRequest.BodyPublishers.ofString(body.toString())).build(), HttpResponse.BodyHandlers.ofString());
        String error = URLDecoder.decode(response.headers().firstValue("location").orElse(""), "UTF-8");
        check(response.statusCode() == 302 && error.contains("Tệp không phải ảnh"), "Multipart accepts valid fields but rejects fake PNG before SQL save");
    }

    static void multipartField(StringBuilder body, String boundary, String name, String value) {
        body.append("--").append(boundary).append("\r\nContent-Disposition: form-data; name=\"").append(name)
                .append("\"\r\n\r\n").append(value).append("\r\n");
    }
    static void rejectOversizedUpload(HttpClient client, String base, String path) throws Exception {
        String boundary="OversizedImageCheck";
        ByteArrayOutputStream body=new ByteArrayOutputStream();
        body.write(("--"+boundary+"\r\nContent-Disposition: form-data; name=\"tepAnh\"; filename=\"large.png\"\r\nContent-Type: image/png\r\n\r\n").getBytes(java.nio.charset.StandardCharsets.UTF_8));
        body.write(new byte[6*1024*1024]);
        body.write(("\r\n--"+boundary+"--\r\n").getBytes(java.nio.charset.StandardCharsets.UTF_8));
        HttpResponse<String> response=client.send(HttpRequest.newBuilder(URI.create(base+path))
                .header("Content-Type","multipart/form-data; boundary="+boundary)
                .POST(HttpRequest.BodyPublishers.ofByteArray(body.toByteArray())).timeout(Duration.ofSeconds(30)).build(),HttpResponse.BodyHandlers.ofString());
        check(response.statusCode()==413,"Oversized file must return 413, not save silently or fail with 500: "+path);
    }
    static String firstCatalogId(HttpClient client,String base,String route) throws Exception {
        HttpResponse<String> page=client.send(HttpRequest.newBuilder(URI.create(base+route)).GET().build(),HttpResponse.BodyHandlers.ofString());
        check(page.statusCode()==200,"Read catalog IDs without changing business data");
        var link=Pattern.compile(Pattern.quote(route)+"\\?action=edit(?:&amp;|&)id=(\\d+)").matcher(page.body());
        return link.find()?link.group(1):null;
    }
    static long holdRevision;
    static HttpResponse<String> postHold(HttpClient client,String base,String token,String draft,String action,String fields) throws Exception {
        return client.send(HttpRequest.newBuilder(URI.create(base+"/quan-ly-combo"))
            .header("Content-Type","application/x-www-form-urlencoded")
            .POST(HttpRequest.BodyPublishers.ofString("action="+action+"&token="+token+"&banNhap="+draft+"&thuTu="+(++holdRevision)+"&"+fields)).build(),HttpResponse.BodyHandlers.ofString());
    }
    static void checkDraftStock(HttpClient client,String base) throws Exception {
        String page=client.send(HttpRequest.newBuilder(URI.create(base+"/quan-ly-combo")).GET().build(),HttpResponse.BodyHandlers.ofString()).body();
        var tokenMatch=Pattern.compile("name=\"token\" value=\"([^\"]+)\"").matcher(page);
        check(tokenMatch.find(),"Combo token");
        String token=tokenMatch.group(1),draft=java.util.UUID.randomUUID().toString();
        var boxes=Pattern.compile("name=\"ctMaSP\" value=\"(\\d+)\"\\s+data-gia=\"[^\"]+\" data-stock=\"(\\d+)\" data-active=\"true\"").matcher(page);
        java.util.Map<String,Integer> chosen=new java.util.LinkedHashMap<>();
        while(boxes.find()&&chosen.size()<2){int stock=Integer.parseInt(boxes.group(2));if(stock>0)chosen.put(boxes.group(1),stock);}
        check(chosen.size()==2,"Need two in-stock products for HTTP draft check");
        String fields="soLuongTao=1";
        for(String id:chosen.keySet())fields+="&ctMaSP="+id+"&ctSoLuong_"+id+"=1";
        try {
            check(postHold(client,base,"wrong",draft,"giuCho",fields).statusCode()==403,"Reject invalid CSRF token");
            check(postHold(client,base,token,draft,"giuCho",fields).statusCode()==200,"Reserve before saving");
            check(postHold(client,base,token,draft,"giuCho",fields).statusCode()==200,"Repeat does not double reserve");
            String snapshot=client.send(HttpRequest.newBuilder(URI.create(base+"/quan-ly-combo?action=tonKho")).GET().build(),HttpResponse.BodyHandlers.ofString()).body();
            String productPage=client.send(HttpRequest.newBuilder(URI.create(base+"/quan-ly-san-pham")).GET().build(),HttpResponse.BodyHandlers.ofString()).body();
            for(var item:chosen.entrySet()) {
                check(snapshot.contains("\""+item.getKey()+"\":"+(item.getValue()-1)),"Reload snapshot decreases before save");
                check(productPage.contains("data-sp-stock=\""+item.getKey()+"\">"+(item.getValue()-1)+"</td>"),"Server-rendered product page shows reserved stock");
            }
            String first=chosen.keySet().iterator().next();
            check(postHold(client,base,token,java.util.UUID.randomUUID().toString(),"giuCho","soLuongTao=1&ctMaSP="+first+"&ctSoLuong_"+first+"="+chosen.get(first)).statusCode()==409,"Another draft cannot take reserved quantity");
        } finally {check(postHold(client,base,token,draft,"huyGiuCho","").statusCode()==200,"Cancel reservation");}
        String restored=client.send(HttpRequest.newBuilder(URI.create(base+"/quan-ly-combo?action=tonKho")).GET().build(),HttpResponse.BodyHandlers.ofString()).body();
        for(var item:chosen.entrySet())check(restored.contains("\""+item.getKey()+"\":"+item.getValue()),"Cancel restores available stock");
        System.out.println("PASS: HTTP select before save -> reload product tab reduced; duplicate request, CSRF, shortage and cancel.");
    }

    public static void main(String[] args) throws Exception {
        Tomcat tomcat = new Tomcat();
        tomcat.setBaseDir(Path.of("target/tomcat-sql-check").toAbsolutePath().toString());
        tomcat.setPort(0);
        tomcat.getConnector().setProperty("address", "127.0.0.1");
        tomcat.getConnector().setProperty("maxSwallowSize", "-1"); // Đọc hết ảnh lỗi trong bài thử, giữ kết nối HTTP cho lượt kế tiếp.
        org.apache.catalina.Context webapp = tomcat.addWebapp("/check", Path.of("target/DuAnNhom1-1.0-SNAPSHOT").toAbsolutePath().toString());
        boolean catalogOnly = args.length > 0 && "--catalog-only".equals(args[0]);
        if (catalogOnly) {
            // Chỉ trong Tomcat thử: tạo phiên quản lý để không phụ thuộc tài khoản/mật khẩu của module khác.
            org.apache.tomcat.util.descriptor.web.FilterDef session = new org.apache.tomcat.util.descriptor.web.FilterDef();
            session.setFilterName("CatalogTestSession");
            session.setFilter((request,response,chain) -> {
                HttpServletRequest req=(HttpServletRequest)request;
                if(req.getSession().getAttribute("currentUser")==null) {
                    try {
                        Class<?> account=req.getServletContext().getClassLoader().loadClass("entity.TaiKhoan");
                        Object manager=account.getConstructor().newInstance();
                        account.getMethod("setVaiTro",String.class).invoke(manager,"QuanLy");
                        account.getMethod("setHoTen",String.class).invoke(manager,"Catalog test");
                        req.getSession().setAttribute("currentUser",manager);
                    } catch(ReflectiveOperationException e) { throw new jakarta.servlet.ServletException(e); }
                }
                chain.doFilter(request,response);
            });
            webapp.addFilterDef(session);
            org.apache.tomcat.util.descriptor.web.FilterMap mapping=new org.apache.tomcat.util.descriptor.web.FilterMap();
            mapping.setFilterName("CatalogTestSession");mapping.addURLPattern("/*");
            webapp.addFilterMapBefore(mapping);
        }
        Path imageDir = Files.createTempDirectory(Path.of("target"), "anh-danh-muc-test-");
        System.setProperty("cinemax.anh.dir", imageDir.toAbsolutePath().toString());
        String imageName = null;
        try {
            imageName = createUploadFixture();
            tomcat.start();
            String base = "http://127.0.0.1:" + tomcat.getConnector().getLocalPort() + "/check";
            CookieManager cookies = new CookieManager(null, CookiePolicy.ACCEPT_ALL);
            HttpClient client = HttpClient.newBuilder().cookieHandler(cookies)
                .connectTimeout(Duration.ofSeconds(10)).build();
            if (!catalogOnly) {
                HttpResponse<String> login = client.send(HttpRequest.newBuilder(URI.create(base + "/login"))
                .header("Content-Type", "application/x-www-form-urlencoded")
                .POST(HttpRequest.BodyPublishers.ofString("username=admin_quan&password=123456"))
                .timeout(Duration.ofSeconds(30)).build(), HttpResponse.BodyHandlers.ofString());
                check(login.statusCode() == 302 && login.headers().firstValue("location").orElse("").endsWith("/thong-ke"), "Login with SQL sample manager");
            }
            HttpResponse<byte[]> photo = client.send(HttpRequest.newBuilder(URI.create(base + "/anh-danh-muc?ten=" + imageName))
                    .GET().build(), HttpResponse.BodyHandlers.ofByteArray());
            check(photo.statusCode() == 200 && photo.headers().firstValue("content-type").orElse("").equals("image/png")
                    && ImageIO.read(new ByteArrayInputStream(photo.body())).getWidth() == 8, "Return uploaded PNG from persistent directory");
            checkDraftStock(client,base);
            String productId=firstCatalogId(client,base,"/quan-ly-san-pham");
            String comboId=firstCatalogId(client,base,"/quan-ly-combo");
            String[] paths = {
                // Tài nguyên vừa tách khỏi JSP phải được phục vụ trong đúng context path.
                "/assets/js/quan-ly-combo.js", "/assets/js/quan-ly-san-pham.js", "/assets/js/thong-ke.js",
                "/assets/css/quan-ly-combo.css", "/assets/css/quan-ly-san-pham.css",
                // Hồi quy các trang của nhóm: chỉ GET, không tạo giao dịch bán hàng.
                "/phim/view", "/phong-chieu/view", "/ghe/view", "/khach-hang/view",
                "/suat-chieu/view", "/ban-ve", "/hoa-don", "/check-in",
                "/quan-ly-san-pham", "/quan-ly-san-pham?action=search&keyword=1",
                "/quan-ly-san-pham?action=edit&id=1", "/quan-ly-combo",
                "/quan-ly-combo?action=search&keyword=1", "/quan-ly-combo?action=edit&id=1",
                "/quan-ly-combo?action=chiTiet&id=1", "/quan-ly-combo?action=tonKho", "/thong-ke?from=2026-03-20&to=2026-03-20",
                "/thong-ke?mode=month&year=2026", "/thong-ke?mode=year&startYear=2025&endYear=2026"
            };
            for (String path : paths) {
                if(path.startsWith("/quan-ly-san-pham?action=edit")) {
                    if(productId==null) {System.out.println("SKIP: no live products; edit covered by temporary SQL tables");continue;}
                    path="/quan-ly-san-pham?action=edit&id="+productId;
                }
                if(path.startsWith("/quan-ly-combo?action=edit") || path.startsWith("/quan-ly-combo?action=chiTiet")) {
                    if(comboId==null) {System.out.println("SKIP: no live combos; edit/detail covered by temporary SQL tables");continue;}
                    path=path.substring(0,path.indexOf("id="))+"id="+comboId;
                }
                // Có thể kiểm tra riêng ba chức năng khi module khác đang lỗi từ remote.
                if (args.length > 0 && "--catalog-only".equals(args[0])
                        && !path.startsWith("/quan-ly-") && !path.startsWith("/thong-ke")
                        && !path.startsWith("/assets/")) continue;
                HttpResponse<String> page = client.send(HttpRequest.newBuilder(URI.create(base + path))
                    .timeout(Duration.ofSeconds(30)).GET().build(), HttpResponse.BodyHandlers.ofString());
                check(page.statusCode() == 200, path + " returned " + page.statusCode());
                if (path.equals("/quan-ly-san-pham") || path.equals("/quan-ly-combo")) {
                    check(page.body().contains("name=\"token\"") && page.body().contains("name=\"action\" value=\"add\""), "Catalog add form and token rendered");
                    check(page.body().contains("enctype=\"multipart/form-data\"") && page.body().contains("name=\"tepAnh\""), "Image upload form rendered");
                    rejectFakeUpload(client, base, path, page.body());
                    rejectOversizedUpload(client, base, path);
                }
                if (path.startsWith("/quan-ly-combo?action=edit&id=")) {
                    String html = page.body();
                    int editBody = html.indexOf("id=\"editPickerBody\"");
                    check(editBody > 0, "Edit modal rendered");
                    check(html.substring(editBody).matches("(?s).*name=\"ctMaSP\" value=\"\\d+\"[^>]*checked.*"), "Integer-key map preserves selected combo products");
                    check(html.contains("id=\"editComboModal\"") && html.contains("name=\"giamGia\""), "Combo edit and discount controls rendered");
                }
                if (path.startsWith("/quan-ly-san-pham?action=edit&id=")) {
                    check(page.body().matches("(?s).*name=\"version\" value=\"[^\"]+\".*"), "Product edit carries the original version");
                    check(page.body().contains("id=\"editSPAnh\"") && page.body().contains("data-sp-chon-anh"), "Product edit has image picker");
                }
                if (path.startsWith("/thong-ke?")) {
                    Files.writeString(Path.of("target/thong-ke-smoke.html"), page.body());
                    check(page.body().contains("Doanh thu") && page.body().contains("Tổng cộng"), "Revenue report and totals rendered for actual database");
                    check(page.body().contains("Năm nay"), "Year filter rendered");
                    if (path.contains("mode=month"))
                        check(page.body().contains("03/2026") && page.body().contains("12/2026") && page.body().contains("Chi tiết từng tháng"), "Monthly table and chart rendered");
                    if (path.contains("mode=year"))
                        check(page.body().contains("Chi tiết từng năm"), "Yearly table rendered");
                }
                if(path.contains("action=tonKho")) {
                    check(page.body().startsWith("{\"sanPham\":{") && page.body().contains("\"combo\":{") && page.headers().firstValue("cache-control").orElse("").contains("no-store"),"Live stock JSON for cross-tab updates");
                }
                if (path.contains("action=chiTiet")) {
                    check(page.body().matches("(?s)\\[.*\\]") && (page.body().equals("[]") || page.body().matches("(?s).*\"maSP\":\"\\d+\".*\"soLuong\":\\d+.*")), "Detail JSON with integer identities");
                }
                System.out.println("PASS: HTTP 200 " + path);
            }
            URI productDelete = URI.create(base + "/quan-ly-san-pham?action=delete&id=1");
            HttpResponse<String> deleteGet = client.send(HttpRequest.newBuilder(productDelete).GET().build(), HttpResponse.BodyHandlers.ofString());
            check(deleteGet.statusCode() == 405, "Product delete must reject GET");
            HttpResponse<String> deleteNoToken = client.send(HttpRequest.newBuilder(productDelete).POST(HttpRequest.BodyPublishers.noBody()).build(), HttpResponse.BodyHandlers.ofString());
            check(deleteNoToken.statusCode() == 403, "Product delete must reject a POST without its session token");
            for (String action : new String[]{"edit", "chiTiet"}) {
                URI invalidCombo = URI.create(base + "/quan-ly-combo?action=" + action + "&id=abc");
                HttpResponse<String> result = client.send(HttpRequest.newBuilder(invalidCombo).GET().build(), HttpResponse.BodyHandlers.ofString());
                check(result.statusCode() == 400, "Invalid combo ID should return HTTP 400 for " + action);
            }
            URI invalidProduct = URI.create(base + "/quan-ly-san-pham?action=edit&id=abc");
            HttpResponse<String> invalidEdit = client.send(HttpRequest.newBuilder(invalidProduct).GET().build(), HttpResponse.BodyHandlers.ofString());
            check(invalidEdit.statusCode() == 302 && invalidEdit.headers().firstValue("location").orElse("").contains("msg=invalid_data"),
                    "Invalid product ID should return to the list with an invalid-data message");
            for (String bad : new String[]{"mode=year&startYear=2026&endYear=2025", "mode=year&startYear=2000&endYear=2026", "mode=month&year=abc", "mode=unknown"}) {
                HttpResponse<String> page = client.send(HttpRequest.newBuilder(URI.create(base + "/thong-ke?" + bad)).GET().build(), HttpResponse.BodyHandlers.ofString());
                check(page.statusCode() == 400 && page.body().contains("Chưa thể hiển thị báo cáo"), "Invalid filter returns helpful HTTP 400");
            }
        } finally {
            if (webapp.getLoader() != null && webapp.getLoader().getClassLoader() != null) {
                Class<?> config = webapp.getLoader().getClassLoader().loadClass("util.HibernateConfig");
                Object factory = config.getMethod("getFACTORY").invoke(null);
                factory.getClass().getMethod("close").invoke(factory);
            }
            tomcat.stop();
            tomcat.destroy();
            if (imageName != null) Files.deleteIfExists(imageDir.resolve(imageName));
            Files.deleteIfExists(imageDir);
        }
        System.out.println("PASS: product/combo pages, searches, edit selection, detail JSON, image errors and day/month/year statistics on isolated Tomcat.");
    }
}
