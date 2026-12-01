// Khai báo gói chứa phần xử lý định dạng phòng chiếu.
package util;

import entity.DinhDang;
import entity.PhongChieu;

import java.util.Collections;
import java.util.List;
import java.util.Map;
import java.util.Locale;

public final class DinhDangPhongChieu {
    // Ngăn tạo đối tượng vì lớp chỉ chứa hàm tiện ích.
    private DinhDangPhongChieu() {
    }

    // Tra định dạng theo loại phòng, có hỗ trợ dữ liệu cũ.
    public static List<DinhDang> choPhong(PhongChieu phong, Map<String, List<DinhDang>> theoLoai) {
        // Lưu mã để dùng ở các bước sau.
        String ma = phong.getMaLoaiPhongHienThi();
        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (phong.getMaLoaiPhong() != null || (ma != null && theoLoai.containsKey(ma))) {
            // Trả danh sách rỗng khi không có dữ liệu phù hợp.
            return theoLoai.getOrDefault(ma, Collections.emptyList());
        }
        // Kiểm tra điều kiện về mã.
        if ("3D".equalsIgnoreCase(ma)) ma = "3D_ROOM";
        else if (!"IMAX".equalsIgnoreCase(ma)) ma = "STANDARD";
        // Trả danh sách rỗng khi không có dữ liệu phù hợp.
        return theoLoai.getOrDefault(ma, Collections.emptyList());
    }

    // Kiểm tra định dạng có phù hợp với công nghệ của loại phòng.
    public static boolean hoTro(String maLoaiPhong, String tenDinhDang) {
        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (tenDinhDang == null) return false;
        // Lưu loại đang xét để dùng ở các bước sau.
        String loai = maLoaiPhong == null ? "" : maLoaiPhong.trim().toUpperCase(Locale.ROOT);
        // Tính hoặc chuyển đổi định dạng đang xét từ dữ liệu đầu vào.
        String dinhDang = tenDinhDang.trim().replaceAll("\\s+", " ").toUpperCase(Locale.ROOT);
        // Kiểm tra điều kiện về loại đang xét.
        switch (loai) {
            // Áp dụng quy tắc cho mã đang xét.
            case "3D_ROOM":
            case "3D":
                return "2D".equals(dinhDang) || "3D".equals(dinhDang);
            // Áp dụng quy tắc cho mã đang xét.
            case "IMAX":
                return "IMAX".equals(dinhDang) || "IMAX 2D".equals(dinhDang) || "IMAX 3D".equals(dinhDang);
            case "4DX":
                return "4DX".equals(dinhDang) || "4DX 2D".equals(dinhDang) || "4DX 3D".equals(dinhDang);
            // Áp dụng quy tắc cho mã đang xét.
            case "SCREENX":
                return "SCREENX".equals(dinhDang) || "SCREENX 2D".equals(dinhDang);
            case "STANDARD":
            // Áp dụng quy tắc cho mã đang xét.
            case "2D":
                return "2D".equals(dinhDang);
            default:
                // Báo xử lý thành công.
                return true;
        }
    }
}
