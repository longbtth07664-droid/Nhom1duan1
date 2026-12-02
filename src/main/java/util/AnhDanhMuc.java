package util;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;

import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.util.UUID;

/**
 * Tiện ích hỗ trợ tải lên, xác thực và dọn dẹp ảnh danh mục (Sản phẩm & Combo).
 */
public class AnhDanhMuc {

    // Giới hạn tệp đơn: 5 MB
    public static final long GIOI_HAN_TEP = 5L * 1024 * 1024;

    // Giới hạn toàn bộ yêu cầu: 10 MB
    public static final long GIOI_HAN_YEU_CAU = 10L * 1024 * 1024;

    /**
     * Xác định thư mục lưu trữ ảnh danh mục.
     * Mặc định lưu tại ~/.cinemax/anh-danh-muc hoặc theo cấu hình JVM -Dcinemax.anh.dir=...
     */
    public static Path getDuongDanLuuTru() {
        String dirProp = System.getProperty("cinemax.anh.dir");
        if (dirProp != null && !dirProp.trim().isEmpty()) {
            return Path.of(dirProp.trim());
        }
        return Path.of(System.getProperty("user.home"), ".cinemax", "anh-danh-muc");
    }

    /**
     * Kiểm tra và đọc form multipart an toàn trước khi xử lý nghiệp vụ.
     */
    public static boolean docForm(HttpServletRequest req, HttpServletResponse resp) throws IOException, ServletException {
        String type = req.getContentType();
        if (type == null || !type.toLowerCase(java.util.Locale.ROOT).startsWith("multipart/form-data")) return true;
        try {
            req.getParts(); // Đọc trước tham số token/action để bắt lỗi vượt giới hạn multipart.
            return true;
        } catch (IllegalStateException e) {
            resp.sendError(413, "Ảnh tối đa 5 MB và tổng yêu cầu tối đa 10 MB. Hãy chọn lại ảnh.");
        } catch (IOException | ServletException e) {
            resp.sendError(400, "Không đọc được tệp tải lên. Hãy chọn lại ảnh JPG hoặc PNG.");
        }
        return false;
    }

    /**
     * Đọc tệp upload 'tepAnh' từ request, kiểm tra định dạng ảnh và lưu vào đĩa.
     * @return Tên tệp đã lưu (VD: "sp_12345678.png") hoặc null nếu người dùng không chọn tệp.
     */
    public static String luu(HttpServletRequest req) throws IOException, ServletException {
        String contentType = req.getContentType();
        if (contentType == null || !contentType.toLowerCase().startsWith("multipart/form-data")) {
            return null;
        }

        Part part;
        try {
            part = req.getPart("tepAnh");
        } catch (IOException | ServletException | IllegalStateException e) {
            throw new IllegalArgumentException("Không đọc được ảnh tải lên. Hãy chọn lại ảnh JPG hoặc PNG.", e);
        }

        if (part == null || part.getSize() <= 0) {
            return null;
        }
        if (part.getSize() > GIOI_HAN_TEP) throw new IllegalArgumentException("Ảnh tải lên tối đa 5 MB.");

        // Đọc dữ liệu nhị phân của tệp
        byte[] bytes;
        try (InputStream in = part.getInputStream(); ByteArrayOutputStream out = new ByteArrayOutputStream()) {
            byte[] buf = new byte[8192];
            int len;
            while ((len = in.read(buf)) != -1) {
                if ((long) out.size() + len > GIOI_HAN_TEP)
                    throw new IllegalArgumentException("Ảnh tải lên tối đa 5 MB.");
                out.write(buf, 0, len);
            }
            bytes = out.toByteArray();
        }

        if (bytes.length == 0) {
            return null;
        }

        // Xác thực nội dung tệp bằng ImageIO để chống tệp giả mạo
        BufferedImage img;
        try {
            img = ImageIO.read(new ByteArrayInputStream(bytes));
        } catch (Exception e) {
            throw new IllegalArgumentException("Tệp không phải ảnh. Vui lòng chọn tệp JPG hoặc PNG.");
        }

        if (img == null) {
            throw new IllegalArgumentException("Tệp không phải ảnh. Vui lòng chọn tệp JPG hoặc PNG.");
        }

        // Tên lưu theo định dạng thực, không tin phần mở rộng do trình duyệt gửi.
        String ext;
        if (bytes.length >= 8 && bytes[0] == (byte) 0x89 && bytes[1] == 'P' && bytes[2] == 'N' && bytes[3] == 'G') ext = ".png";
        else if (bytes.length >= 3 && bytes[0] == (byte) 0xff && bytes[1] == (byte) 0xd8 && bytes[2] == (byte) 0xff) ext = ".jpg";
        else throw new IllegalArgumentException("Tệp không phải ảnh JPG hoặc PNG.");

        // Tạo tên tệp ngẫu nhiên không trùng lặp
        String fileName = "catalog_" + System.currentTimeMillis() + "_" + UUID.randomUUID().toString().substring(0, 8) + ext;

        Path uploadDir = getDuongDanLuuTru();
        Files.createDirectories(uploadDir);

        Path target = uploadDir.resolve(fileName);
        try (ByteArrayInputStream in = new ByteArrayInputStream(bytes)) {
            Files.copy(in, target, StandardCopyOption.REPLACE_EXISTING);
        }

        return fileName;
    }

    /**
     * Kiểm tra xem tên tệp ảnh có dấu hiệu bất thường hoặc không an toàn hay không.
     */
    public static boolean laAnhDaTai(String tenAnh) {
        if (tenAnh == null || tenAnh.trim().isEmpty()) {
            return false;
        }
        // Chặn các ký tự đường dẫn nguy hiểm (Path Traversal)
        return tenAnh.contains("..") || tenAnh.contains("/") || tenAnh.contains("\\");
    }

    /**
     * Dọn dẹp tệp ảnh mới tải lên nếu lưu CSDL thất bại.
     */
    public static void huyTepMoi(String tenTep) {
        if (tenTep == null || tenTep.trim().isEmpty()) {
            return;
        }
        try {
            Path target = getDuongDanLuuTru().resolve(tenTep.trim());
            Files.deleteIfExists(target);
        } catch (Exception ignored) {}
    }
}
