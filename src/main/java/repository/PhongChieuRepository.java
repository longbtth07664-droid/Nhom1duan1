// Khai báo gói chứa phần xử lý phòng chiếu.
package repository;

import entity.PhongChieu;
import org.hibernate.Session;
import org.hibernate.Transaction;
import org.hibernate.query.Query;
import util.HibernateConfig;

import java.util.Collections;
import java.util.List;

public class PhongChieuRepository {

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

    // Lấy toàn bộ danh sách phòng chiếu, sắp xếp tăng dần theo mã phòng.
    public List<PhongChieu> getAll() {
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            // Tạo truy vấn để đọc hoặc ghi dữ liệu.
            return session.createQuery("FROM PhongChieu ORDER BY maPhong ASC", PhongChieu.class)
                    .getResultList();
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
            // Trả danh sách rỗng khi không có dữ liệu phù hợp.
            return Collections.emptyList();
        }
    }

    // Tìm phòng chiếu theo mã phòng; trả null nếu không tìm thấy.
    public PhongChieu getById(Object maPhong) {
        // Tính hoặc chuyển đổi mã bản ghi từ dữ liệu đầu vào.
        Integer id = parseId(maPhong);
        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (id == null) return null;
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            return session.get(PhongChieu.class, id);
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
            // Trả null để báo không có kết quả hợp lệ.
            return null;
        }
    }

    // Overload nhận String maPhong, ủy quyền sang getById(Object).
    public PhongChieu getById(String maPhong) {
        return getById((Object) maPhong);
    }

    // Kiểm tra tên phòng đã tồn tại chưa; excludeMaPhong để bỏ qua phòng đang sửa.
    public boolean existsByTenPhong(String tenPhong, Object excludeMaPhong) {
        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (tenPhong == null || tenPhong.trim().isEmpty()) return false;
        Integer exId = parseId(excludeMaPhong);
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            // Khai báo truy vấn đếm các bản ghi khớp điều kiện.
            String hql = "SELECT COUNT(p.maPhong) FROM PhongChieu p WHERE LOWER(p.tenPhong) = LOWER(:ten)";
            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (exId != null) hql += " AND p.maPhong <> :ma";

            // Tạo truy vấn để đọc hoặc ghi dữ liệu.
            Query<Long> query = session.createQuery(hql, Long.class);
            // Gắn tên vào tham số truy vấn.
            query.setParameter("ten", tenPhong.trim());
            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (exId != null) query.setParameter("ma", exId);

            // Lấy kết quả từ truy vấn vừa thực hiện.
            Long count = query.uniqueResult();
            return count != null && count > 0;
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
            // Báo thao tác không thành công.
            return false;
        }
    }

    // Overload nhận String excludeMaPhong, ủy quyền sang existsByTenPhong(String, Object).
    public boolean existsByTenPhong(String tenPhong, String excludeMaPhong) {
        return existsByTenPhong(tenPhong, (Object) excludeMaPhong);
    }

    // Lưu phòng chiếu mới vào CSDL (maPhong tự tăng, đặt null trước khi insert).
    public boolean add(PhongChieu pc, List<Integer> dinhDangIds) {
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            // Bắt đầu giao dịch ghi dữ liệu.
            Transaction transaction = session.beginTransaction();
            try {
                // Gán mã phòng cho bản ghi đang xử lý.
                pc.setMaPhong(null); // đảm bảo IDENTITY tự tăng
                // Đánh dấu bản ghi mới để thêm vào cơ sở dữ liệu.
                session.persist(pc);
                luuDinhDang(session, pc.getMaPhong(), dinhDangIds);
                // Xác nhận thay đổi của giao dịch.
                transaction.commit();
                // Báo xử lý thành công.
                return true;
            // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
            } catch (RuntimeException e) {
                // Chỉ hoàn tác khi giao dịch vẫn đang mở.
                if (transaction.isActive()) transaction.rollback();
                // Chuyển lỗi cho lớp gọi xử lý.
                throw e;
            }
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
            // Báo thao tác không thành công.
            return false;
        }
    }

    // Cập nhật thông tin phòng chiếu đã có vào CSDL, rollback nếu có lỗi.
    public boolean update(PhongChieu pc, List<Integer> dinhDangIds) {
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            // Bắt đầu giao dịch ghi dữ liệu.
            Transaction transaction = session.beginTransaction();
            try {
                // Đưa thay đổi của đối tượng vào phiên Hibernate.
                session.merge(pc);
                // Gửi các thay đổi đang chờ xuống SQL trước bước kế tiếp.
                session.flush();
                luuDinhDang(session, pc.getMaPhong(), dinhDangIds);
                // Xác nhận thay đổi của giao dịch.
                transaction.commit();
                // Báo xử lý thành công.
                return true;
            // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
            } catch (RuntimeException e) {
                // Chỉ hoàn tác khi giao dịch vẫn đang mở.
                if (transaction.isActive()) transaction.rollback();
                // Chuyển lỗi cho lớp gọi xử lý.
                throw e;
            }
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
            // Báo thao tác không thành công.
            return false;
        }
    }

    // Thay danh sách định dạng của phòng trong giao dịch đang mở.
    private void luuDinhDang(Session session, Integer maPhong, List<Integer> dinhDangIds) {
        // Tạo truy vấn để đọc hoặc ghi dữ liệu.
        session.createNativeQuery("DELETE FROM Phong_DinhDang WHERE MaPhong = :maPhong")
                .setParameter("maPhong", maPhong)
                .executeUpdate();
        // Duyệt danh sách mã định dạng để xử lý từng mục.
        for (Integer maDinhDang : dinhDangIds) {
            // Tạo truy vấn để đọc hoặc ghi dữ liệu.
            session.createNativeQuery("INSERT INTO Phong_DinhDang (MaPhong, MaDinhDang) VALUES (:mp, :mdd)")
                    .setParameter("mp", maPhong)
                    .setParameter("mdd", maDinhDang)
                    .executeUpdate();
        }
    }
}
