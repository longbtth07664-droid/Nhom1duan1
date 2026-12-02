import entity.*;
import repository.*;
import org.hibernate.*;
import org.hibernate.cfg.Configuration;
import java.math.BigDecimal;
import java.nio.file.*;
import java.sql.*;
import java.util.*;
import java.util.regex.*;

/** Chạy repository thật trên bảng tạm SQL Server; không sửa bảng nghiệp vụ. */
public class CatalogIntegrationCheck {
    static void check(boolean condition, String message) {
        if (!condition) throw new AssertionError(message);
    }
    static void sql(Connection c, String sql) throws SQLException {
        try (Statement statement = c.createStatement()) { statement.execute(sql); }
    }
    static String temporaryTables(String sql) {
        for (String table : new String[]{"ChiTietHoaDon", "ChiTietCombo", "Combo", "SanPham"}) {
            sql = sql.replaceAll("(?i)\\b" + table + "\\b", "#catalog_" + table);
        }
        return sql;
    }
    static List<ChiTietCombo> details(Integer comboId, Integer productId, int qty) {
        return new ArrayList<>(Collections.singletonList(new ChiTietCombo(comboId, productId, qty, "")));
    }
    /** Nối thử servlet -> lưu tệp -> repository SQL thật trên bảng tạm. */
    static void checkProductUpload(SanPhamRepository products) throws Exception {
        Path folder = Files.createTempDirectory(Path.of("target"), "product-image-check-");
        String oldFolder = System.getProperty("cinemax.anh.dir");
        System.setProperty("cinemax.anh.dir", folder.toAbsolutePath().toString());
        try {
            java.io.ByteArrayOutputStream bytes = new java.io.ByteArrayOutputStream();
            javax.imageio.ImageIO.write(new java.awt.image.BufferedImage(8, 8, 1), "png", bytes);
            jakarta.servlet.http.Part part = (jakarta.servlet.http.Part) java.lang.reflect.Proxy.newProxyInstance(
                    CatalogIntegrationCheck.class.getClassLoader(), new Class[]{jakarta.servlet.http.Part.class}, (proxy, method, args) -> {
                        if (method.getName().equals("getSize")) return (long) bytes.size();
                        if (method.getName().equals("getInputStream")) return new java.io.ByteArrayInputStream(bytes.toByteArray());
                        if (method.getName().equals("getSubmittedFileName")) return "product.png";
                        throw new UnsupportedOperationException(method.getName());
                    });
            String[] version = {null};
            boolean[] withFile = {true};
            jakarta.servlet.http.HttpServletRequest request = (jakarta.servlet.http.HttpServletRequest) java.lang.reflect.Proxy.newProxyInstance(
                    CatalogIntegrationCheck.class.getClassLoader(), new Class[]{jakarta.servlet.http.HttpServletRequest.class}, (proxy, method, args) -> {
                        if (method.getName().equals("getContentType")) return "multipart/form-data";
                        if (method.getName().equals("getPart")) return withFile[0] ? part : null;
                        if (method.getName().equals("getParameter")) return version[0];
                        throw new UnsupportedOperationException(method.getName());
                    });
            controller.SanPhamServlet servlet = new controller.SanPhamServlet();
            java.lang.reflect.Field repo = controller.SanPhamServlet.class.getDeclaredField("sanPhamRepo");
            repo.setAccessible(true); repo.set(servlet, products);
            java.lang.reflect.Method save = controller.SanPhamServlet.class.getDeclaredMethod("luuSanPhamCoAnh",
                    jakarta.servlet.http.HttpServletRequest.class, SanPham.class, boolean.class);
            save.setAccessible(true);
            SanPham product = new SanPham(null, "Ảnh tải lên", "Bắp", "Hộp", new BigDecimal("25000"), 5, "Đang kinh doanh");
            check((Boolean) save.invoke(servlet, request, product, true), "Upload and create product");
            String id = product.getMaSP().toString();
            String original = products.getOne(id).getHinhAnh();
            check(Files.exists(folder.resolve(original)), "Uploaded file and database name agree");
            product = products.getOne(id); version[0] = products.fingerprint(product); withFile[0] = false;
            check((Boolean) save.invoke(servlet, request, product, false), "Edit without file");
            check(original.equals(products.getOne(id).getHinhAnh()), "No file preserves image");
            product = products.getOne(id); version[0] = products.fingerprint(product); withFile[0] = true;
            check((Boolean) save.invoke(servlet, request, product, false), "Replace uploaded image");
            check(!original.equals(products.getOne(id).getHinhAnh()), "New image replaces database filename");
            long count;
            try (var files = Files.list(folder)) { count = files.count(); }
            version[0] = "stale-version";
            try { save.invoke(servlet, request, product, false); throw new AssertionError("Stale form accepted"); }
            catch (java.lang.reflect.InvocationTargetException e) {
                check(e.getCause() instanceof ConcurrentModificationException, "Stale form rejected");
            }
            try (var files = Files.list(folder)) { check(files.count() == count, "Failed SQL save cleans new file"); }
            check(products.delete(id), "Remove temporary product");
            System.out.println("PASS: product servlet upload, SQL filename, keep/replace image and failure cleanup.");
        } finally {
            if (oldFolder == null) System.clearProperty("cinemax.anh.dir");
            else System.setProperty("cinemax.anh.dir", oldFolder);
            try (var files = Files.list(folder)) {
                for (Path file : (Iterable<Path>) files::iterator) Files.delete(file);
            }
            Files.delete(folder);
        }
    }
    public static void main(String[] args) throws Exception {
        String config = Files.readString(Path.of("src/main/java/util/HibernateConfig.java"));
        String[] keys = {"URL", "USER", "PASS"}, values = new String[3];
        for (int i = 0; i < keys.length; i++) {
            Matcher match = Pattern.compile("Environment\\." + keys[i] + ",\\s*\"([^\"]+)\"").matcher(config);
            if (!match.find()) throw new IllegalStateException("Missing database configuration");
            values[i] = match.group(1);
        }
        try (Connection connection = DriverManager.getConnection(values[0] + "loginTimeout=5;", values[1], values[2])) {
            sql(connection, "CREATE TABLE #catalog_SanPham (MaSP INT IDENTITY(1,1) PRIMARY KEY,"
                + "TenSP NVARCHAR(100) NOT NULL,LoaiSP NVARCHAR(50) NOT NULL,DonViTinh NVARCHAR(20) NOT NULL,"
                + "GiaBan DECIMAL(18,2) NOT NULL,SoLuongTon INT NOT NULL,TrangThai NVARCHAR(30),HinhAnh NVARCHAR(255));"
                + "CREATE TABLE #catalog_Combo (MaCombo INT IDENTITY(1,1) PRIMARY KEY,TenCombo NVARCHAR(100) NOT NULL,"
                + "SoLuongTon INT NOT NULL DEFAULT 0,GiaCombo DECIMAL(18,2) NOT NULL,MoTa NVARCHAR(255),HinhAnh VARCHAR(255),TrangThai NVARCHAR(30));"
                + "CREATE TABLE #catalog_ChiTietCombo (MaCombo INT NOT NULL,MaSP INT NOT NULL,SoLuong INT NOT NULL,"
                + "GhiChu NVARCHAR(100),PRIMARY KEY(MaCombo,MaSP));"
                + "CREATE TABLE #catalog_ChiTietHoaDon (MaSP INT NULL,MaCombo INT NULL);");
            Configuration mapping = new Configuration();
            mapping.addAnnotatedClass(Combo.class).addAnnotatedClass(SanPham.class).addAnnotatedClass(ChiTietCombo.class);
            mapping.setProperty("hibernate.dialect", "org.hibernate.dialect.SQLServer2016Dialect");
            mapping.setProperty("hibernate.temp.use_jdbc_metadata_defaults", "false");
            try (SessionFactory factory = mapping.buildSessionFactory()) {
                SanPhamRepository products = new SanPhamRepository() {
                    @Override protected Session openSession() {
                        return factory.withOptions().connection(connection)
                            .statementInspector(CatalogIntegrationCheck::temporaryTables).openSession();
                    }
                };
                ComboRepository combos = new ComboRepository() {
                    @Override protected Session openSession() {
                        return factory.withOptions().connection(connection)
                            .statementInspector(CatalogIntegrationCheck::temporaryTables).openSession();
                    }
                };
                SanPham product = new SanPham(null, "Bắp thử", "Bắp", "Hộp", new BigDecimal("45000"), 20, "Đang kinh doanh");
                product.setHinhAnh("upload-00000000000000000000000000000001.png");
                check(products.add(product) && product.getMaSP() == 1, "Product IDENTITY insert");
                String productId = product.getMaSP().toString();
                check(product.getHinhAnh().equals(products.getOne(productId).getHinhAnh()), "Product image saved in SQL");
                check(products.getOne(productId).getGiaBan().intValueExact() == 45000, "Read product by integer key");
                check(products.search(productId, "Tất cả").size() == 1, "Search integer product key");
                check(products.search("Bắp", "Đang kinh doanh").size() == 1, "Search Unicode product name");

                Combo combo = new Combo(null, "Combo thử", BigDecimal.ONE, "", "combo_solo.png", "Đang bán");
                check(combos.save(combo, details(null, product.getMaSP(), 2), 10, true, null,
                        Map.of(product.getMaSP(),new BigDecimal("45000.00"))), "Create combo with displayed prices");
                check(combo.getMaCombo() == 1 && combo.getGiaCombo().intValueExact() == 81000, "Combo IDENTITY and server price");
                String comboId = combo.getMaCombo().toString();
                check(products.getOne(productId).getSoLuongTon() == 20, "Creating combo does not consume stock");
                List<ChiTietCombo> oldDetails = combos.getChiTiet(comboId);
                check(oldDetails.size() == 1 && oldDetails.get(0).getSanPham().getTenSP().equals("Bắp thử"), "Integer composite key and eager detail lookup");
                check(combos.search(comboId, "Đang bán").size() == 1, "Search integer combo key");
                Combo edited = combos.getOne(comboId);
                String version = combos.fingerprint(edited, oldDetails);
                sql(connection,"UPDATE #catalog_SanPham SET GiaBan=55000 WHERE MaSP="+productId);
                for (boolean adding : new boolean[]{true,false}) {
                    Combo stale = adding ? new Combo(null,"Giá cũ",BigDecimal.ONE,"","","Đang bán") : combos.getOne(comboId);
                    try {
                        combos.save(stale,details(stale.getMaCombo(),product.getMaSP(),2),10,adding,version,
                                Map.of(product.getMaSP(),new BigDecimal("45000")));
                        throw new AssertionError("Stale ingredient price accepted");
                    } catch(IllegalArgumentException expected) { check(expected.getMessage().contains("Giá thành phần"),"Explain changed ingredient price"); }
                }
                check(combos.getAll().size()==1 && combos.getOne(comboId).getGiaCombo().intValueExact()==81000
                        && combos.getChiTiet(comboId).get(0).getSoLuong()==2,"Stale prices never change combo/recipe");
                Combo fresh=new Combo(null,"Giá mới",BigDecimal.ONE,"","","Đang bán");
                combos.save(fresh,details(null,product.getMaSP(),2),10,true,null,Map.of(product.getMaSP(),new BigDecimal("55000")));
                check(fresh.getGiaCombo().intValueExact()==99000 && combos.delete(fresh.getMaCombo().toString()),"Reloaded price can be confirmed and saved");
                sql(connection,"UPDATE #catalog_SanPham SET GiaBan=45000 WHERE MaSP="+productId);
                edited.setTenCombo("Combo đã sửa");
                combos.save(edited, details(edited.getMaCombo(), product.getMaSP(), 3), -1, false, version);
                check(combos.getOne(comboId).getGiaCombo().intValueExact() == 81000, "Preserve saved price on edit");
                check(combos.getChiTiet(comboId).get(0).getSoLuong() == 3, "Replace composite-key details");
                try {
                    combos.save(edited, details(edited.getMaCombo(), product.getMaSP(), 4), 0, false, version);
                    throw new AssertionError("Stale version accepted");
                } catch (IllegalArgumentException expected) { }
                Combo bad = new Combo(null, "Sai tồn kho", BigDecimal.ONE, "", "", "Đang bán");
                try {
                    combos.save(bad, details(null, product.getMaSP(), 21), 0, true, null);
                    throw new AssertionError("Insufficient stock accepted");
                } catch (IllegalArgumentException expected) { }
                check(combos.getAll().size() == 1, "Failed save rolled back");
                SanPham expensive = new SanPham(null, "Giá lớn", "Bắp", "Hộp", new BigDecimal("9999999999999999"), 10, "Đang kinh doanh");
                check(products.add(expensive), "Maximum integer price fits actual SQL column");
                try {
                    combos.save(new Combo(null,"Vượt giá",BigDecimal.ONE,"","","Đang bán"),details(null,expensive.getMaSP(),2),0,true,null);
                    throw new AssertionError("Oversized combo total accepted");
                } catch (IllegalArgumentException expected) {}
                check(combos.getAll().size() == 1 && products.delete(expensive.getMaSP().toString()), "Overflow rejected before SQL, no partial combo");
                SanPham oldForm = products.getOne(productId);
                String oldProductVersion = products.fingerprint(oldForm);
                sql(connection, "UPDATE #catalog_SanPham SET SoLuongTon = 12 WHERE MaSP = " + productId);
                oldForm.setTenSP("Tên từ form cũ");
                try {
                    products.update(oldForm, oldProductVersion);
                    throw new AssertionError("Stale product edit accepted");
                } catch (ConcurrentModificationException expected) { }
                check(products.getOne(productId).getSoLuongTon() == 12, "Stale form did not restore stock");
                Combo first = combos.getOne(comboId);

                SanPham noStock = products.getOne(productId);
                String productVersion = products.fingerprint(noStock);
                noStock.setSoLuongTon(0);
                noStock.setTrangThai("Ngừng kinh doanh");
                noStock.setHinhAnh(null); // Form sửa không gửi ảnh mới.
                check(products.update(noStock, productVersion), "Stop selling ingredient");
                check(product.getHinhAnh().equals(products.getOne(productId).getHinhAnh()), "Editing without a file preserves product image");
                List<ChiTietCombo> recipe = combos.getChiTiet(comboId);
                String stopVersion = combos.fingerprint(first, recipe);
                first.setTrangThai("Ngừng bán");
                first.setHinhAnh(null);
                check(combos.save(first, details(first.getMaCombo(), product.getMaSP(), 3), -1, false, stopVersion),
                        "Can stop selling a combo even when ingredients are unavailable");
                Combo stopped = combos.getOne(comboId);
                check("combo_solo.png".equals(stopped.getHinhAnh()), "Editing without a file preserves legacy combo image");
                String changeImageVersion = combos.fingerprint(stopped, combos.getChiTiet(comboId));
                stopped.setHinhAnh("upload-00000000000000000000000000000002.jpg");
                check(combos.save(stopped, details(stopped.getMaCombo(), product.getMaSP(), 3), -1, false, changeImageVersion), "Replace combo image");
                check(stopped.getHinhAnh().equals(combos.getOne(comboId).getHinhAnh()), "Combo image replacement stored in SQL");
                String reopenVersion = combos.fingerprint(stopped, combos.getChiTiet(comboId));
                stopped.setTrangThai("Đang bán");
                try {
                    combos.save(stopped, details(stopped.getMaCombo(), product.getMaSP(), 3), -1, false, reopenVersion);
                    throw new AssertionError("Unavailable combo reopened");
                } catch (IllegalArgumentException expected) { }
                check(products.isSanPhamUsed(productId), "Product used by combo");
                check(!products.delete(productId) && products.getOne(productId) != null, "Protect referenced product");
                sql(connection, "INSERT INTO #catalog_ChiTietHoaDon (MaCombo) VALUES (" + combo.getMaCombo() + ")");
                try {
                    combos.delete(comboId);
                    throw new AssertionError("Sold combo deleted");
                } catch (IllegalArgumentException expected) { }
                sql(connection, "DELETE FROM #catalog_ChiTietHoaDon");
                check(combos.delete(comboId) && combos.getChiTiet(comboId).isEmpty(), "Delete unused combo and details");
                product = products.getOne(productId);
                String beforeUpdate = products.fingerprint(product);
                product.setSoLuongTon(12);
                product.setHinhAnh("upload-00000000000000000000000000000003.jpg");
                check(products.update(product, beforeUpdate) && products.getOne(productId).getSoLuongTon() == 12, "Update product");
                check(product.getHinhAnh().equals(products.getOne(productId).getHinhAnh()), "Product image replacement stored in SQL");
                check(products.delete(productId) && products.getOne(productId) == null, "Delete unused product");
                try {
                    products.update(product, products.fingerprint(product));
                    throw new AssertionError("Updating deleted product accepted");
                } catch (ConcurrentModificationException expected) { }
                Combo defaultImage = new Combo(null, "Ảnh mặc định", BigDecimal.ONE, "", "", "Đang bán");
                SanPham next = new SanPham(null, "Nước thử", "Nước có gas", "Ly", new BigDecimal("35000"), 5, "Đang kinh doanh");
                check(products.add(next) && next.getMaSP() > 1, "SQL Server keeps assigning identities after delete");
                combos.save(defaultImage, details(null, next.getMaSP(), 1), 0, true, null);
                check(combos.getOne(defaultImage.getMaCombo().toString()).getHinhAnh().equals(defaultImage.getMaCombo() + ".jpg"), "Default image uses generated identity");

                SanPham a=new SanPham(null,"Món A","Bắp","Hộp",new BigDecimal("10000"),10,"Đang kinh doanh");
                SanPham b=new SanPham(null,"Món B","Bắp","Hộp",new BigDecimal("20000"),10,"Đang kinh doanh");
                check(products.add(a)&&products.add(b),"Create ingredient fixtures");
                Combo batch=new Combo(null,"Lô combo",BigDecimal.ONE,"","","Đang bán");
                List<ChiTietCombo> stockRecipe=new ArrayList<>(Arrays.asList(new ChiTietCombo(null,a.getMaSP(),1,""),new ChiTietCombo(null,b.getMaSP(),1,"")));
                combos.save(batch,stockRecipe,0,true,null,Map.of(a.getMaSP(),a.getGiaBan(),b.getMaSP(),b.getGiaBan()),1);
                String batchId=batch.getMaCombo().toString();
                check(products.getOne(a.getMaSP().toString()).getSoLuongTon()==9&&products.getOne(b.getMaSP().toString()).getSoLuongTon()==9&&combos.getOne(batchId).getSoLuongTon()==1,"Two products 10 -> 9; combo stock 1");
                for(int amount:new int[]{2,0}){
                    Combo current=combos.getOne(batchId);
                    List<ChiTietCombo> currentRecipe=combos.getChiTiet(batchId);
                    combos.save(current,currentRecipe,-1,false,combos.fingerprint(current,currentRecipe),Map.of(),amount);
                }
                check(products.getOne(a.getMaSP().toString()).getSoLuongTon()==7&&combos.getOne(batchId).getSoLuongTon()==3,"Replenish only added amount; metadata edit consumes nothing");
                for(int amount:new int[]{8,1}){
                    Combo current=combos.getOne(batchId);
                    List<ChiTietCombo> currentRecipe=combos.getChiTiet(batchId);
                    try{
                        combos.save(current,currentRecipe,amount==1?17:0,false,combos.fingerprint(current,currentRecipe),Map.of(a.getMaSP(),a.getGiaBan(),b.getMaSP(),b.getGiaBan()),amount);
                        throw new AssertionError("Invalid production accepted");
                    }catch(IllegalArgumentException expected){}
                    check(products.getOne(a.getMaSP().toString()).getSoLuongTon()==7&&products.getOne(b.getMaSP().toString()).getSoLuongTon()==7&&combos.getOne(batchId).getSoLuongTon()==3,"Shortage or later pricing error rolls back ALL stock");
                }
                Combo current=combos.getOne(batchId);
                combos.save(current,details(current.getMaCombo(),a.getMaSP(),2),-1,false,
                    combos.fingerprint(current,combos.getChiTiet(batchId)),Map.of(),0);
                check(products.getOne(a.getMaSP().toString()).getSoLuongTon()==4
                    &&products.getOne(b.getMaSP().toString()).getSoLuongTon()==10,"Increase recipe consumes delta; removed ingredient returned");
                current=combos.getOne(batchId);
                combos.save(current,details(current.getMaCombo(),a.getMaSP(),1),-1,false,
                    combos.fingerprint(current,combos.getChiTiet(batchId)),Map.of(),0);
                check(products.getOne(a.getMaSP().toString()).getSoLuongTon()==7
                    &&combos.getOne(batchId).getSoLuongTon()==3,"Reduce recipe returns only difference for three stocked combos");
                current=combos.getOne(batchId);
                String before=combos.fingerprint(current,combos.getChiTiet(batchId));
                try {
                    combos.save(current,details(current.getMaCombo(),a.getMaSP(),50),-1,false,before,Map.of(),0);
                    throw new AssertionError("Excess recipe accepted");
                }catch(IllegalArgumentException expected){}
                check(products.getOne(a.getMaSP().toString()).getSoLuongTon()==7
                    &&combos.getChiTiet(batchId).get(0).getSoLuong()==1,"Shortage leaves recipe and stock unchanged");
                SanPham fifty=new SanPham(null,"Món 50","Bắp","Hộp",new BigDecimal("1000"),50,"Đang kinh doanh");
                products.add(fifty);
                Combo large=new Combo(null,"Combo 50",BigDecimal.ONE,"","","Đang bán");
                combos.save(large,details(null,fifty.getMaSP(),50),0,true,null,Map.of(fifty.getMaSP(),fifty.getGiaBan()),1);
                String largeId=large.getMaCombo().toString();
                Combo loaded=combos.getOne(largeId);
                combos.save(loaded,details(loaded.getMaCombo(),fifty.getMaSP(),40),0,false,
                    combos.fingerprint(loaded,combos.getChiTiet(largeId)),Map.of(fifty.getMaSP(),fifty.getGiaBan()),0);
                check(products.getOne(fifty.getMaSP().toString()).getSoLuongTon()==10
                    &&combos.getChiTiet(largeId).get(0).getSoLuong()==40
                    &&combos.getOne(largeId).getGiaCombo().compareTo(new BigDecimal("40000"))==0,
                    "Reported case: 50 -> 40 saves, returns 10 units, reprices correctly");
                loaded=combos.getOne(largeId);
                combos.save(loaded,details(loaded.getMaCombo(),fifty.getMaSP(),20),0,false,
                    combos.fingerprint(loaded,combos.getChiTiet(largeId)),Map.of(fifty.getMaSP(),fifty.getGiaBan()),1);
                check(products.getOne(fifty.getMaSP().toString()).getSoLuongTon()==10
                    &&combos.getOne(largeId).getSoLuongTon()==2,"Recipe decrease plus production uses net difference");
                try{combos.delete(batchId);throw new AssertionError("Stocked combo deleted");}catch(IllegalArgumentException expected){}
                System.out.println("PASS: combo assembly stock, 10 -> 9 for both products, replenishment, no duplicate consumption, rollback and stocked recipe/deletion protection.");

                checkProductUpload(products);
            }
        }
        System.out.println("PASS: INT IDENTITY catalog CRUD, searches, composite keys, pricing, images, stock checks, stale edits, deletion guards and rollback; temporary tables only.");
    }
}
