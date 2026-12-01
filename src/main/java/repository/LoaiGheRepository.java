// Khai báo gói chứa phần xử lý loại ghế.
package repository;

import entity.LoaiGhe;
import org.hibernate.Session;
import org.hibernate.Transaction;
import org.hibernate.query.Query;
import util.HibernateConfig;

import java.util.Collections;
import java.util.List;

public class LoaiGheRepository {

    // Lấy toàn bộ danh sách các loại ghế từ cơ sở dữ liệu sắp xếp theo mã
    public List<LoaiGhe> getAll() {
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            // Tạo truy vấn để đọc hoặc ghi dữ liệu.
            return session.createQuery("FROM LoaiGhe ORDER BY maLoaiGhe ASC", LoaiGhe.class).getResultList();
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
            // Trả danh sách rỗng khi không có dữ liệu phù hợp.
            return Collections.emptyList();
        }
    }

    // Tìm kiếm 1 loại ghế theo mã loại ghế
    public LoaiGhe getOne(Integer maLoaiGhe) {
        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (maLoaiGhe == null) return null;
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            return session.get(LoaiGhe.class, maLoaiGhe);
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
            // Trả null để báo không có kết quả hợp lệ.
            return null;
        }
    }

    // Kiểm tra tên loại ghế đã tồn tại chưa để tránh trùng lặp tên loại ghế
    public boolean existsByTen(String tenLoaiGhe, Integer excludeMa) {
        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (tenLoaiGhe == null || tenLoaiGhe.trim().isEmpty()) return false;
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            // Khai báo truy vấn đếm các bản ghi khớp điều kiện.
            String hql = "SELECT COUNT(lg.maLoaiGhe) FROM LoaiGhe lg WHERE LOWER(lg.tenLoaiGhe) = LOWER(:ten)";
            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (excludeMa != null) {
                hql += " AND lg.maLoaiGhe <> :exId";
            }
            // Tạo truy vấn để đọc hoặc ghi dữ liệu.
            Query<Long> query = session.createQuery(hql, Long.class);
            // Gắn tên vào tham số truy vấn.
            query.setParameter("ten", tenLoaiGhe.trim());
            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (excludeMa != null) {
                // Gắn giá trị vào tham số SQL tương ứng.
                query.setParameter("exId", excludeMa);
            }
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

    // Kiểm tra loại ghế có đang được ghế nào trong rạp sử dụng hay không
    public boolean isLoaiGheUsed(Integer maLoaiGhe) {
        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (maLoaiGhe == null) return false;
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            // Khai báo truy vấn đếm các bản ghi khớp điều kiện.
            String hql = "SELECT COUNT(g.maGhe) FROM Ghe g WHERE g.loaiGhe.maLoaiGhe = :ma";
            // Tạo truy vấn để đọc hoặc ghi dữ liệu.
            Long count = session.createQuery(hql, Long.class)
                    .setParameter("ma", maLoaiGhe)
                    .uniqueResult();
            return count != null && count > 0;
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
            // Báo thao tác không thành công.
            return false;
        }
    }

    // Thêm mới một loại ghế vào cơ sở dữ liệu
    public boolean add(LoaiGhe lg) {
        // Lưu giao dịch để dùng ở các bước sau.
        Transaction tx = null;
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            // Bắt đầu giao dịch ghi dữ liệu.
            tx = session.beginTransaction();
            // Đánh dấu bản ghi mới để thêm vào cơ sở dữ liệu.
            session.persist(lg);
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

    // Cập nhật thông tin loại ghế (tên loại ghế và tiền phụ thu)
    public boolean update(LoaiGhe lg) {
        // Lưu giao dịch để dùng ở các bước sau.
        Transaction tx = null;
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            // Bắt đầu giao dịch ghi dữ liệu.
            tx = session.beginTransaction();
            // Đưa thay đổi của đối tượng vào phiên Hibernate.
            session.merge(lg);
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

    // Xóa một loại ghế theo mã loại ghế sau khi đã kiểm tra an toàn
    public boolean delete(Integer maLoaiGhe) {
        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (maLoaiGhe == null) return false;
        // Lưu giao dịch để dùng ở các bước sau.
        Transaction tx = null;
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            // Bắt đầu giao dịch ghi dữ liệu.
            tx = session.beginTransaction();
            // Tra cứu loại ghế từ cơ sở dữ liệu.
            LoaiGhe lg = session.get(LoaiGhe.class, maLoaiGhe);
            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (lg != null) {
                // Đánh dấu bản ghi để xóa khi lưu giao dịch.
                session.remove(lg);
            }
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
