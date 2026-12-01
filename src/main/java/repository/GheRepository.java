// Khai báo gói chứa phần xử lý ghế.
package repository;

import entity.Ghe;
import org.hibernate.Session;
import org.hibernate.Transaction;
import org.hibernate.query.Query;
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
            // Khai báo truy vấn lấy dữ liệu từ cơ sở dữ liệu.
            String hql = "SELECT g FROM Ghe g JOIN FETCH g.loaiGhe JOIN FETCH g.phongChieu " +
                         "WHERE g.phongChieu.maPhong = :maPhong " +
                         "ORDER BY g.hangGhe ASC, g.soGhe ASC";
            // Tạo truy vấn để đọc hoặc ghi dữ liệu.
            return session.createQuery(hql, Ghe.class)
                    .setParameter("maPhong", id)
                    .getResultList();
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
            // Trả danh sách rỗng khi không có dữ liệu phù hợp.
            return Collections.emptyList();
        }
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

    // Kiểm tra vị trí (hàng + số) đã tồn tại trong phòng chưa; excludeMaGhe để bỏ qua ghế đang sửa.
    public boolean existsSeat(Object maPhong, String hangGhe, Integer soGhe, Integer excludeMaGhe) {
        // Tính hoặc chuyển đổi mã bản ghi từ dữ liệu đầu vào.
        Integer id = parseId(maPhong);
        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (id == null || hangGhe == null || soGhe == null) return false;
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            // Khai báo truy vấn đếm các bản ghi khớp điều kiện.
            String hql = "SELECT COUNT(g.maGhe) FROM Ghe g " +
                         "WHERE g.phongChieu.maPhong = :maPhong " +
                         "AND UPPER(g.hangGhe) = UPPER(:hang) " +
                         "AND g.soGhe = :so";
            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (excludeMaGhe != null) hql += " AND g.maGhe <> :exId";

            // Tạo truy vấn để đọc hoặc ghi dữ liệu.
            Query<Long> query = session.createQuery(hql, Long.class);
            // Gắn mã bản ghi vào tham số truy vấn.
            query.setParameter("maPhong", id);
            // Gắn hạng vào tham số truy vấn.
            query.setParameter("hang", hangGhe.trim().toUpperCase());
            // Gắn số ghế vào tham số truy vấn.
            query.setParameter("so", soGhe);
            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (excludeMaGhe != null) query.setParameter("exId", excludeMaGhe);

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

    // Overload nhận String maPhong, ủy quyền sang existsSeat(Object,...).
    public boolean existsSeat(String maPhong, String hangGhe, Integer soGhe, Integer excludeMaGhe) {
        return existsSeat((Object) maPhong, hangGhe, soGhe, excludeMaGhe);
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

    // Lưu một ghế mới vào CSDL trong transaction, rollback nếu có lỗi.
    public boolean add(Ghe ghe) {
        // Lưu giao dịch để dùng ở các bước sau.
        Transaction tx = null;
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            // Bắt đầu giao dịch ghi dữ liệu.
            tx = session.beginTransaction();
            // Đánh dấu bản ghi mới để thêm vào cơ sở dữ liệu.
            session.persist(ghe);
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

    // Cập nhật thông tin ghế (loại ghế, trạng thái) vào CSDL, rollback nếu có lỗi.
    public boolean update(Ghe ghe) {
        // Lưu giao dịch để dùng ở các bước sau.
        Transaction tx = null;
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            // Bắt đầu giao dịch ghi dữ liệu.
            tx = session.beginTransaction();
            // Đưa thay đổi của đối tượng vào phiên Hibernate.
            session.merge(ghe);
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
