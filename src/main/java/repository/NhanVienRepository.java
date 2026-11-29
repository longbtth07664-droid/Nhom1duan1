package repository;

import entity.NhanVien;
import org.hibernate.Session;
import org.hibernate.Transaction;
import util.HibernateConfig;

import java.util.List;

public class NhanVienRepository {

    // Lấy toàn bộ danh sách nhân viên
    public List<NhanVien> getAll() {
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            return session.createQuery("FROM NhanVien", NhanVien.class).list();
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    // Lấy thông tin 1 nhân viên theo ID (Dùng cho chức năng Sửa / Chi tiết)
    public NhanVien getOne(Integer id) {
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            return session.find(NhanVien.class, id);
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    // Thêm mới nhân viên
    public void add(NhanVien nhanVien) {
        Transaction transaction = null;
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            transaction = session.beginTransaction();
            session.persist(nhanVien); // Hoặc session.save(nhanVien);
            transaction.commit();
        } catch (Exception e) {
            if (transaction != null && transaction.getStatus().canRollback()) {
                try {
                    transaction.rollback();
                } catch (Exception rbEx) {
                    rbEx.printStackTrace();
                }
            }
            e.printStackTrace();
        }
    }

    // Cập nhật thông tin nhân viên
    public void update(NhanVien nhanVien) {
        Transaction transaction = null;
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            transaction = session.beginTransaction();
            session.merge(nhanVien);
            transaction.commit();
        } catch (Exception e) {
            if (transaction != null) transaction.rollback();
            e.printStackTrace();
        }
    }

    // Xóa mềm: Chuyển trạng thái thành "Nghỉ việc"
    public void updateTrangThaiNghiViec(Integer id) {
        Transaction transaction = null;
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            transaction = session.beginTransaction();
            NhanVien nv = session.find(NhanVien.class, id);
            if (nv != null) {
                nv.setTrangThai("Nghỉ việc");
                session.merge(nv);
            }
            transaction.commit();
        } catch (Exception e) {
            if (transaction != null) transaction.rollback();
            e.printStackTrace();
        }
    }


    public String validateFormat(String cccd, String email, String soDienThoai, String diaChi) {
        String c = cccd != null ? cccd.trim() : "";
        String e = email != null ? email.trim() : "";
        String s = soDienThoai != null ? soDienThoai.trim() : "";
        String d = diaChi != null ? diaChi.trim() : "";

        // 1. Bắt buộc nhập CCCD và kiểm tra định dạng
        if (c.isEmpty()) {
            return "Vui lòng nhập CCCD!";
        }
        if (!c.matches("0\\d{11}")) {
            return "CCCD chỉ được chứa chữ số, gồm 12 số và bắt đầu bằng 0!";
        }

        // 2. Bắt buộc nhập Email và kiểm tra định dạng
        if (e.isEmpty()) {
            return "Vui lòng nhập Email!";
        }
        if (!e.matches("^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$")) {
            return "Email không đúng định dạng (ví dụ: ten@gmail.com)!";
        }

        // 3. Bắt buộc nhập Số điện thoại và kiểm tra định dạng
        if (s.isEmpty()) {
            return "Vui lòng nhập Số điện thoại!";
        }
        if (!s.matches("0\\d{9,10}")) {
            return "Số điện thoại chỉ được chứa chữ số (10 - 11 số, bắt đầu bằng 0)!";
        }

        // 4. Bắt buộc nhập Địa chỉ
        if (d.isEmpty()) {
            return "Vui lòng nhập Địa chỉ!";
        }

        return null;
    }

    // Tìm kiếm theo từ khóa (Mã TK, Họ tên, Username, SĐT) và lọc theo Vai trò, Trạng thái
    public List<NhanVien> search(String keyword, String vaiTro, String trangThai) {
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            StringBuilder hql = new StringBuilder("FROM NhanVien nv WHERE 1=1");

            String kw = (keyword != null) ? keyword.trim() : "";
            String vt = (vaiTro != null) ? vaiTro.trim() : "";
            String tt = (trangThai != null) ? trangThai.trim() : "";

            if (!kw.isEmpty()) {
                hql.append(" AND (LOWER(nv.hoTen) LIKE :kw OR LOWER(nv.username) LIKE :kw OR nv.soDienThoai LIKE :kw");
                if (kw.matches("\\d+")) {
                    hql.append(" OR nv.id = :idExact");
                }
                hql.append(")");
            }

            if (!vt.isEmpty()) {
                hql.append(" AND nv.vaiTro = :vaiTro");
            }

            if (!tt.isEmpty()) {
                hql.append(" AND nv.trangThai = :trangThai");
            }

            hql.append(" ORDER BY nv.id DESC");

            var query = session.createQuery(hql.toString(), NhanVien.class);

            if (!kw.isEmpty()) {
                query.setParameter("kw", "%" + kw.toLowerCase() + "%");
                if (kw.matches("\\d+")) {
                    query.setParameter("idExact", Integer.valueOf(kw));
                }
            }

            if (!vt.isEmpty()) {
                query.setParameter("vaiTro", vt);
            }

            if (!tt.isEmpty()) {
                query.setParameter("trangThai", tt);
            }

            return query.list();
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    public static void main(String[] args) {
        System.out.println(new NhanVienRepository().getAll());
    }
}