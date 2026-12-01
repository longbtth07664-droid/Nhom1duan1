// Khai báo gói chứa phần xử lý loại phòng.
package repository;

import entity.LoaiPhong;
import org.hibernate.Session;
import org.hibernate.Transaction;
import util.HibernateConfig;

import java.util.Collections;
import java.util.List;

public class LoaiPhongRepository {

    // Lấy toàn bộ danh sách loại phòng từ cơ sở dữ liệu
    public List<LoaiPhong> getAll() {
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            // Tạo truy vấn để đọc hoặc ghi dữ liệu.
            return session.createQuery("FROM LoaiPhong ORDER BY maLoaiPhong", LoaiPhong.class).list();
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
            // Trả danh sách rỗng khi không có dữ liệu phù hợp.
            return Collections.emptyList();
        }
    }

    // Tìm kiếm 1 loại phòng theo mã loại phòng
    public LoaiPhong getOne(String maLoaiPhong) {
        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (maLoaiPhong == null || maLoaiPhong.trim().isEmpty()) {
            // Trả null để báo không có kết quả hợp lệ.
            return null;
        }
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            return session.find(LoaiPhong.class, maLoaiPhong.trim());
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
            // Trả null để báo không có kết quả hợp lệ.
            return null;
        }
    }

    // Ghi loại phòng mới vào cơ sở dữ liệu.
    public boolean add(LoaiPhong lp, List<Integer> dinhDangIds) {
        return luu(lp, dinhDangIds, true);
    }

    // Lưu các thay đổi của loại phòng vào cơ sở dữ liệu.
    public boolean update(LoaiPhong lp, List<Integer> dinhDangIds) {
        return luu(lp, dinhDangIds, false);
    }

    // Lưu loại phòng và các định dạng đã chọn trong cùng giao dịch.
    private boolean luu(LoaiPhong lp, List<Integer> dinhDangIds, boolean themMoi) {
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            // Bắt đầu giao dịch ghi dữ liệu.
            Transaction tx = session.beginTransaction();
            try {
                if (themMoi) {
                    // Đánh dấu bản ghi mới để thêm vào cơ sở dữ liệu.
                    session.persist(lp);
                } else {
                    // Tra cứu bản ghi hiện tại từ cơ sở dữ liệu.
                    LoaiPhong hienTai = session.get(LoaiPhong.class, lp.getMaLoaiPhong(), org.hibernate.LockMode.PESSIMISTIC_WRITE);
                    // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
                    if (hienTai == null) {
                        // Hoàn tác các thay đổi trong giao dịch.
                        tx.rollback();
                        // Báo thao tác không thành công.
                        return false;
                    }
                    // Gán tên loại phòng cho bản ghi đang xử lý.
                    hienTai.setTenLoaiPhong(lp.getTenLoaiPhong());
                }
                // Gửi các thay đổi đang chờ xuống SQL trước bước kế tiếp.
                session.flush();
                // Tạo truy vấn để đọc hoặc ghi dữ liệu.
                session.createNativeQuery("DELETE FROM LoaiPhong_DinhDang WHERE MaLoaiPhong = :ma")
                        .setParameter("ma", lp.getMaLoaiPhong())
                        .executeUpdate();
                // Duyệt danh sách mã định dạng để xử lý từng mục.
                for (Integer id : dinhDangIds) {
                    // Tạo truy vấn để đọc hoặc ghi dữ liệu.
                    session.createNativeQuery("INSERT INTO LoaiPhong_DinhDang (MaLoaiPhong, MaDinhDang) VALUES (:ma, :id)")
                            .setParameter("ma", lp.getMaLoaiPhong())
                            .setParameter("id", id)
                            .executeUpdate();
                }
                // Xác nhận thay đổi của giao dịch.
                tx.commit();
                // Báo xử lý thành công.
                return true;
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

    // Xóa một loại phòng theo mã loại phòng
    public boolean delete(String maLoaiPhong) {
        // Lưu giao dịch để dùng ở các bước sau.
        Transaction tx = null;
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            // Bắt đầu giao dịch ghi dữ liệu.
            tx = session.beginTransaction();
            // Tra cứu loại phòng từ cơ sở dữ liệu.
            LoaiPhong lp = session.find(LoaiPhong.class, maLoaiPhong.trim());
            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (lp != null) {
                // Đánh dấu bản ghi để xóa khi lưu giao dịch.
                session.remove(lp);
            }
            // Xác nhận thay đổi của giao dịch.
            tx.commit();
            // Báo xử lý thành công.
            return true;
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            // Chỉ hoàn tác khi giao dịch vẫn đang mở.
            if (tx != null && tx.isActive()) {
                // Hoàn tác các thay đổi trong giao dịch.
                tx.rollback();
            }
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
            // Báo thao tác không thành công.
            return false;
        }
    }

    // Kiểm tra xem loại phòng có đang được phòng chiếu nào sử dụng không
    public boolean isLoaiPhongUsed(String maLoaiPhong) {
        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (maLoaiPhong == null || maLoaiPhong.trim().isEmpty()) {
            // Báo thao tác không thành công.
            return false;
        }
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            // Tra cứu loại phòng từ cơ sở dữ liệu.
            LoaiPhong lp = session.find(LoaiPhong.class, maLoaiPhong.trim());
            // Lưu tên để dùng ở các bước sau.
            String ten = lp != null ? lp.getTenLoaiPhong() : "";

            // Tạo truy vấn để đọc hoặc ghi dữ liệu.
            Long count = session.createQuery(
                    "SELECT COUNT(p) FROM PhongChieu p WHERE p.maLoaiPhong = :ma " +
                    "OR (p.maLoaiPhong IS NULL AND (p.loaiPhong = :ma OR p.loaiPhong = :ten OR p.loaiPhong = :maCu))",
                    Long.class
            ).setParameter("ma", maLoaiPhong.trim())
             .setParameter("ten", ten)
             .setParameter("maCu", "STANDARD".equals(maLoaiPhong) ? "2D" : "3D_ROOM".equals(maLoaiPhong) ? "3D" : maLoaiPhong.trim())
             .getSingleResult();

            return count != null && count > 0;
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
            // Báo thao tác không thành công.
            return false;
        }
    }
}
