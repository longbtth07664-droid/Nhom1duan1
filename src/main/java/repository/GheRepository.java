// Khai báo gói chứa phần xử lý ghế.
package repository;

import entity.Ghe;
import entity.LoaiGhe;
import entity.PhongChieu;
import jakarta.persistence.LockModeType;
import org.hibernate.Session;
import org.hibernate.Transaction;
import util.HibernateConfig;

import java.util.Collections;
import java.util.List;

public class GheRepository {

    // Chuyển đổi an toàn từ Object/String sang Integer, trả null nếu không hợp lệ.
    private Integer parseId(Object val) {
        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (val == null) return null;
        if (val instanceof Number) return ((Number) val).intValue();
        try {
            String s = val.toString().trim();
            // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
            if (s.isEmpty()) return null;
            return Integer.parseInt(s);
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            // Trả null để báo không có kết quả hợp lệ.
            return null;
        }
    }

    // Lấy tất cả ghế của một phòng, sắp xếp theo hàng và số ghế tăng dần.
    public List<Ghe> getAllByPhong(Object maPhong) {
        // Tính hoặc chuyển đổi mã bản ghi từ dữ liệu đầu vào.
        Integer id = parseId(maPhong);
        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (id == null) return Collections.emptyList();
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            return getAllByPhong(session, id);
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
            // Trả danh sách rỗng khi không có dữ liệu phù hợp.
            return Collections.emptyList();
        }
    }

    // Tái sử dụng truy vấn khi đọc sơ đồ và khi thay đổi ghế trong giao dịch.
    private List<Ghe> getAllByPhong(Session session, int maPhong) {
        return session.createQuery("SELECT g FROM Ghe g JOIN FETCH g.loaiGhe JOIN FETCH g.phongChieu "
                        + "WHERE g.phongChieu.maPhong = :maPhong ORDER BY g.hangGhe, g.soGhe", Ghe.class)
                .setParameter("maPhong", maPhong)
                .getResultList();
    }

    // Overload nhận String maPhong, ủy quyền sang getAllByPhong(Object).
    public List<Ghe> getAllByPhong(String maPhong) {
        return getAllByPhong((Object) maPhong);
    }

    // Lấy thông tin chi tiết một ghế theo mã ghế, kèm loại ghế và phòng chiếu.
    public Ghe getOne(Integer maGhe) {
        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (maGhe == null) return null;
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            // Khai báo truy vấn lấy dữ liệu từ cơ sở dữ liệu.
            String hql = "SELECT g FROM Ghe g JOIN FETCH g.loaiGhe JOIN FETCH g.phongChieu WHERE g.maGhe = :id";
            // Tạo truy vấn để đọc hoặc ghi dữ liệu.
            return session.createQuery(hql, Ghe.class)
                    .setParameter("id", maGhe)
                    .uniqueResult();
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
            // Trả null để báo không có kết quả hợp lệ.
            return null;
        }
    }

    // Đếm tổng số chỗ ngồi thực tế hiện có trong phòng (ghế đôi tính là 2 chỗ)
    public int countTotalChoNgoiByPhong(Object maPhong) {
        // Lưu danh sách kết quả để dùng ở các bước sau.
        List<Ghe> list = getAllByPhong(maPhong);
        int total = 0;
        // Duyệt danh sách kết quả để xử lý từng mục.
        for (Ghe g : list) {
            total += g.isGheDoi() ? 2 : 1;
        }
        return total;
    }

    // Kiểm tra ghế đã được đặt vé chưa để ngăn xóa khi còn dữ liệu liên quan.
    public boolean isGheBooked(Integer maGhe) {
        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (maGhe == null) return false;
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            // Khai báo truy vấn đếm các bản ghi khớp điều kiện.
            String sql = "SELECT COUNT(*) FROM Ve WHERE MaGhe = :ma";
            // Tạo truy vấn để đọc hoặc ghi dữ liệu.
            Object res = session.createNativeQuery(sql)
                    .setParameter("ma", maGhe)
                    .uniqueResult();
            return res != null && ((Number) res).intValue() > 0;
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
            // Báo thao tác không thành công.
            return false;
        }
    }

    public enum SaveResult {
        ADD_OK, BULK_OK, UPDATE_OK, DUPLICATE_SEAT, FULL_CAPACITY, EXCEED_CAPACITY, ROW_FULL, NOT_FOUND, ERROR
    }

    // Lưu ghế lẻ, ghế sửa hoặc cả nhóm ghế trong cùng một giao dịch.
    public SaveResult saveSeats(int maPhong, int maLoaiGhe, String hangGhe, Integer soGhe,
                                int soLuong, Integer maGheSua, String trangThai) {
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            Transaction tx = session.beginTransaction();
            try {
                SaveResult result = saveSeats(session, maPhong, maLoaiGhe, hangGhe, soGhe, soLuong, maGheSua, trangThai);
                tx.commit();
                return result;
            } catch (RuntimeException e) {
                if (tx.isActive()) tx.rollback();
                e.printStackTrace();
                return SaveResult.ERROR;
            }
        }
    }

    // Khóa phòng trước khi kiểm tra vị trí và sức chứa để hai lượt lưu cùng phòng chạy lần lượt.
    private SaveResult saveSeats(Session session, int maPhong, int maLoaiGhe, String hangGhe,
                                 Integer soGhe, int soLuong, Integer maGheSua, String trangThai) {
        PhongChieu phong = session.find(PhongChieu.class, maPhong, LockModeType.PESSIMISTIC_WRITE);
        LoaiGhe loai = session.get(LoaiGhe.class, maLoaiGhe);
        if (phong == null || loai == null) return SaveResult.NOT_FOUND;

        List<Ghe> danhSach = getAllByPhong(session, maPhong);
        Ghe gheSua = null;
        int soCuoiHang = 0;
        int tongCho = 0;
        for (Ghe ghe : danhSach) {
            tongCho += ghe.isGheDoi() ? 2 : 1;
            if (ghe.getMaGhe().equals(maGheSua)) {
                gheSua = ghe;
            } else if (hangGhe.equalsIgnoreCase(ghe.getHangGhe())) {
                soCuoiHang = Math.max(soCuoiHang, ghe.getSoGhe());
                if (ghe.getSoGhe().equals(soGhe)) return SaveResult.DUPLICATE_SEAT;
            }
        }
        if (maGheSua != null && gheSua == null) return SaveResult.NOT_FOUND;

        // Ghế đôi chiếm hai chỗ theo đúng quy tắc của sơ đồ ghế hiện tại.
        Ghe gheMoi = new Ghe();
        gheMoi.setLoaiGhe(loai);
        int choMoi = gheMoi.isGheDoi() ? 2 : 1;
        int choCu = gheSua == null ? 0 : (gheSua.isGheDoi() ? 2 : 1);
        int sucChua = phong.getSucChua() == null ? 0 : phong.getSucChua();
        int choThem = soLuong * choMoi - choCu;
        if (choThem > 0 && tongCho + choThem > sucChua) {
            return gheSua == null ? SaveResult.FULL_CAPACITY : SaveResult.EXCEED_CAPACITY;
        }

        if (gheSua != null) {
            gheSua.setLoaiGhe(loai);
            gheSua.setHangGhe(hangGhe);
            gheSua.setSoGhe(soGhe);
            gheSua.setTrangThai(trangThai);
            return SaveResult.UPDATE_OK;
        }

        // Với thêm nhiều ghế, đánh số nối tiếp sau ghế cuối cùng trong hàng.
        if (soGhe == null && soCuoiHang > 50 - soLuong) return SaveResult.ROW_FULL;
        int soBatDau = soGhe == null ? soCuoiHang + 1 : soGhe;
        for (int offset = 0; offset < soLuong; offset++) {
            Ghe ghe = new Ghe();
            ghe.setPhongChieu(phong);
            ghe.setLoaiGhe(loai);
            ghe.setHangGhe(hangGhe);
            ghe.setSoGhe(soBatDau + offset);
            ghe.setTrangThai(trangThai);
            session.persist(ghe);
        }
        return soGhe == null ? SaveResult.BULK_OK : SaveResult.ADD_OK;
    }

    // Xóa ghế theo mã khỏi CSDL, rollback nếu có lỗi.
    public boolean delete(Integer maGhe) {
        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (maGhe == null) return false;
        // Lưu giao dịch để dùng ở các bước sau.
        Transaction tx = null;
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            // Bắt đầu giao dịch ghi dữ liệu.
            tx = session.beginTransaction();
            // Tra cứu ghế từ cơ sở dữ liệu.
            Ghe ghe = session.get(Ghe.class, maGhe);
            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (ghe != null) session.remove(ghe);
            // Xác nhận thay đổi của giao dịch.
            tx.commit();
            // Báo xử lý thành công.
            return true;
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            // Chỉ hoàn tác khi giao dịch vẫn đang mở.
            if (tx != null && tx.isActive()) tx.rollback();
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
            // Báo thao tác không thành công.
            return false;
        }
    }
}
