// Khai báo gói chứa phần xử lý phòng chiếu.
package entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

// Thực thể ánh xạ bảng Phòng chiếu phim trong CSDL
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@Entity
@Table(name = "PhongChieu")
public class PhongChieu {

    // Mã phòng chiếu định danh duy nhất (khóa chính tự tăng trong CSDL)
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "MaPhong", nullable = false)
    private Integer maPhong;

    // Tên phòng chiếu hiển thị trong hệ thống rạp (VD: Phòng 01 - Tiêu Chuẩn)
    @Column(name = "TenPhong", length = 100, nullable = false)
    private String tenPhong;

    // Tên hoặc mã loại phòng chiếu tương ứng (2D, 3D, IMAX, Gold Class)
    @Column(name = "LoaiPhong", length = 50)
    private String loaiPhong;

    // Ánh xạ mã loại phòng với cột MaLoaiPhong.
    @Column(name = "MaLoaiPhong", length = 50)
    private String maLoaiPhong;

    // Sức chứa số lượng chỗ ngồi tối đa cho phép của phòng chiếu
    @Column(name = "SucChua", nullable = false)
    private Integer sucChua;

    // Khởi tạo đối tượng phòng chiếu từ các giá trị truyền vào.
    public PhongChieu(String tenPhong, String loaiPhong, Integer sucChua) {
        // Lưu tên phòng vào đối tượng.
        this.tenPhong = tenPhong;
        // Lưu loại phòng vào đối tượng.
        this.loaiPhong = loaiPhong;
        // Lưu sức chứa vào đối tượng.
        this.sucChua = sucChua;
    }

    // Khởi tạo đối tượng phòng chiếu từ các giá trị truyền vào.
    public PhongChieu(Integer maPhong, String tenPhong, String loaiPhong, Integer sucChua) {
        this(tenPhong, loaiPhong, sucChua);
        // Lưu mã phòng vào đối tượng.
        this.maPhong = maPhong;
    }

    // Khởi tạo đối tượng phòng chiếu từ các giá trị truyền vào.
    public PhongChieu(String maPhong, String tenPhong, String loaiPhong, Integer sucChua) {
        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (maPhong != null && !maPhong.trim().isEmpty()) {
            try {
                // Lưu mã phòng vào đối tượng.
                this.maPhong = Integer.parseInt(maPhong.trim());
            // Xử lý giá trị nhập không thể chuyển sang số.
            } catch (NumberFormatException ignored) {}
        }
        // Lưu tên phòng vào đối tượng.
        this.tenPhong = tenPhong;
        // Lưu loại phòng vào đối tượng.
        this.loaiPhong = loaiPhong;
        // Lưu sức chứa vào đối tượng.
        this.sucChua = sucChua;
    }

    // Ưu tiên mã loại phòng chuẩn khi đọc dữ liệu hiển thị.
    public String getMaLoaiPhongHienThi() {
        return maLoaiPhong != null ? maLoaiPhong : loaiPhong;
    }

    // Trả mã phòng dưới dạng chuỗi để dùng trong giao diện.
    public String getMaPhongStr() {
        return maPhong != null ? String.valueOf(maPhong) : "";
    }
}
