// Khai báo gói chứa phần xử lý khách hàng.
package repository;

import entity.KhachHang;
import org.hibernate.Session;
import org.hibernate.Transaction;
import org.hibernate.query.Query;
import util.HibernateConfig;

import java.util.Collections;
import java.util.List;

public class KhachHangRepository {

    // Lấy toàn bộ danh sách khách hàng, sắp xếp tăng dần theo mã khách hàng.
    public List<KhachHang> getAll() {
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            // Tạo truy vấn để đọc hoặc ghi dữ liệu.
            return session.createQuery("FROM KhachHang ORDER BY maKH ASC", KhachHang.class)
                    .getResultList();
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
            // Trả danh sách rỗng khi không có dữ liệu phù hợp.
            return Collections.emptyList();
        }
    }

    // Tìm kiếm khách hàng theo họ tên, SĐT hoặc mã; hỗ trợ phân trang.
    public List<KhachHang> search(String keyword, int page, int pageSize) {
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            // Khai báo truy vấn lấy dữ liệu từ cơ sở dữ liệu.
            String hql = "FROM KhachHang k ";
            // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
            if (keyword != null && !keyword.trim().isEmpty()) {
                hql += "WHERE LOWER(k.hoTen) LIKE :kw OR k.sdt LIKE :kw OR LOWER(k.maKH) LIKE :kw ";
            }
            hql += "ORDER BY k.maKH ASC";

            // Tạo truy vấn để đọc hoặc ghi dữ liệu.
            Query<KhachHang> query = session.createQuery(hql, KhachHang.class);
            // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
            if (keyword != null && !keyword.trim().isEmpty()) {
                // Gắn giá trị vào tham số SQL tương ứng.
                query.setParameter("kw", "%" + keyword.trim().toLowerCase() + "%");
            }
            query.setFirstResult((page - 1) * pageSize);
            query.setMaxResults(pageSize);
            // Lấy kết quả từ truy vấn vừa thực hiện.
            return query.getResultList();
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
            // Trả danh sách rỗng khi không có dữ liệu phù hợp.
            return Collections.emptyList();
        }
    }

    // Đếm số khách hàng thỏa điều kiện keyword để tính tổng trang phân trang.
    public int countSearch(String keyword) {
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            // Khai báo truy vấn đếm các bản ghi khớp điều kiện.
            String hql = "SELECT COUNT(k) FROM KhachHang k ";
            // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
            if (keyword != null && !keyword.trim().isEmpty()) {
                hql += "WHERE LOWER(k.hoTen) LIKE :kw OR k.sdt LIKE :kw OR LOWER(k.maKH) LIKE :kw";
            }
            // Tạo truy vấn để đọc hoặc ghi dữ liệu.
            Query<Long> query = session.createQuery(hql, Long.class);
            // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
            if (keyword != null && !keyword.trim().isEmpty()) {
                // Gắn giá trị vào tham số SQL tương ứng.
                query.setParameter("kw", "%" + keyword.trim().toLowerCase() + "%");
            }
            // Lấy kết quả từ truy vấn vừa thực hiện.
            Long count = query.uniqueResult();
            return count != null ? count.intValue() : 0;
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
            return 0;
        }
    }

    // Đếm tổng số khách hàng hiện có trong hệ thống (không lọc keyword).
    public int count() {
        return countSearch(null);
    }

    // Tìm thông tin chi tiết một khách hàng theo mã; trả null nếu không tìm thấy.
    public KhachHang getById(String maKH) {
        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (maKH == null || maKH.trim().isEmpty()) return null;
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            return session.get(KhachHang.class, maKH.trim());
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
            // Trả null để báo không có kết quả hợp lệ.
            return null;
        }
    }

    // Kiểm tra SĐT đã tồn tại chưa; excludeMaKH để bỏ qua khách hàng đang sửa.
    public boolean existsBySdt(String sdt, String excludeMaKH) {
        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (sdt == null || sdt.trim().isEmpty()) return false;
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            // Khai báo truy vấn đếm các bản ghi khớp điều kiện.
            String hql = "SELECT COUNT(k) FROM KhachHang k WHERE k.sdt = :sdt";
            // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
            if (excludeMaKH != null && !excludeMaKH.trim().isEmpty()) hql += " AND k.maKH <> :ma";

            // Tạo truy vấn để đọc hoặc ghi dữ liệu.
            Query<Long> query = session.createQuery(hql, Long.class);
            // Gắn số điện thoại vào tham số truy vấn.
            query.setParameter("sdt", sdt.trim());
            // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
            if (excludeMaKH != null && !excludeMaKH.trim().isEmpty()) {
                // Gắn mã vào tham số truy vấn.
                query.setParameter("ma", excludeMaKH.trim());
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

    // Lưu khách hàng mới vào CSDL trong transaction, rollback nếu có lỗi.
    public boolean add(KhachHang kh) {
        // Lưu giao dịch để dùng ở các bước sau.
        Transaction tx = null;
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            // Bắt đầu giao dịch ghi dữ liệu.
            tx = session.beginTransaction();
            // Đánh dấu bản ghi mới để thêm vào cơ sở dữ liệu.
            session.persist(kh);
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

    // Chỉ sửa thông tin trên form. Điểm tích lũy được cập nhật từ giao dịch hóa đơn.
    public boolean update(KhachHang kh) {
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            // Bắt đầu giao dịch ghi dữ liệu.
            Transaction tx = session.beginTransaction();
            try {
                // Tạo truy vấn để đọc hoặc ghi dữ liệu.
                int updated = session.createQuery(
                                "UPDATE KhachHang SET hoTen = :hoTen, sdt = :sdt, gioiTinh = :gioiTinh WHERE maKH = :maKH")
                        .setParameter("hoTen", kh.getHoTen())
                        .setParameter("sdt", kh.getSdt())
                        .setParameter("gioiTinh", kh.getGioiTinh())
                        .setParameter("maKH", kh.getMaKH())
                        .executeUpdate();
                // Xác nhận thay đổi của giao dịch.
                tx.commit();
                return updated == 1;
            // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
            } catch (RuntimeException e) {
                // Chỉ hoàn tác khi giao dịch vẫn đang mở.
                if (tx.isActive()) tx.rollback();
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

    // Xóa khách hàng theo mã khỏi CSDL, rollback nếu có lỗi.
    public boolean delete(String maKH) {
        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (maKH == null || maKH.trim().isEmpty()) return false;
        // Lưu giao dịch để dùng ở các bước sau.
        Transaction tx = null;
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            // Bắt đầu giao dịch ghi dữ liệu.
            tx = session.beginTransaction();
            // Tra cứu khách hàng từ cơ sở dữ liệu.
            KhachHang kh = session.get(KhachHang.class, maKH.trim());
            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (kh != null) session.remove(kh);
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
