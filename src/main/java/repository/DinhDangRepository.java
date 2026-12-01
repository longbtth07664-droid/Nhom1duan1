package repository;

import entity.DinhDang;
import entity.PhongChieu;
import util.DinhDangPhongChieu;
import org.hibernate.Session;
import org.hibernate.Transaction;
import util.HibernateConfig;

import java.util.ArrayList;
import java.util.List;
import java.util.HashMap;
import java.util.Map;

public class DinhDangRepository {

    public List<DinhDang> getAll() {
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            return session.createQuery("FROM DinhDang ORDER BY maDinhDang", DinhDang.class).list();
        } catch (Exception e) {
            e.printStackTrace();
            return java.util.Collections.emptyList();
        }
    }

    public DinhDang getOne(Integer id) {
        if (id == null) return null;
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            return session.get(DinhDang.class, id);
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    public DinhDang getOne(String idStr) {
        if (idStr == null || idStr.trim().isEmpty()) return null;
        try {
            return getOne(Integer.parseInt(idStr.trim()));
        } catch (NumberFormatException e) {
            return null;
        }
    }

    public boolean add(DinhDang dd) {
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            session.getTransaction().begin();
            session.save(dd);
            session.getTransaction().commit();
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean update(DinhDang dd) {
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            session.getTransaction().begin();
            session.merge(dd);
            session.getTransaction().commit();
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean delete(Integer id) {
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            DinhDang dd = session.get(DinhDang.class, id);
            if (dd == null) return false;
            session.getTransaction().begin();
            session.delete(dd);
            session.getTransaction().commit();
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean isTenTrung(String ten, Integer excludeId) {
        for (DinhDang dd : getAll()) {
            boolean khacId = (excludeId == null || !dd.getMaDinhDang().equals(excludeId));
            if (khacId && dd.getTenDinhDang().equalsIgnoreCase(ten.trim())) {
                return true;
            }
        }
        return false;
    }

    /**
     * Lấy danh sách định dạng hỗ trợ theo loại phòng chiếu.
     */
    public List<DinhDang> getByPhong(Integer maPhong) {
        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (maPhong == null) return java.util.Collections.emptyList();
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            PhongChieu phong = session.get(PhongChieu.class, maPhong);
            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (phong == null) return java.util.Collections.emptyList();
            return DinhDangPhongChieu.choPhong(phong, getTheoLoaiPhong(session));
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
            // Trả danh sách rỗng khi không có dữ liệu phù hợp.
            return java.util.Collections.emptyList();
        }
    }

    public Map<String, List<DinhDang>> getTheoLoaiPhong() {
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            return getTheoLoaiPhong(session);
        }
    }

    private Map<String, List<DinhDang>> getTheoLoaiPhong(Session session) {
        Map<Integer, DinhDang> danhMuc = new HashMap<>();
        // Duyệt các mục để xây dựng kết quả.
        for (DinhDang dd : session.createQuery("FROM DinhDang", DinhDang.class).list()) {
            // Bổ sung mục vào tập kết quả đang xây dựng.
            danhMuc.put(dd.getMaDinhDang(), dd);
        }

        Map<String, List<DinhDang>> theoLoai = new HashMap<>();
        // Tạo truy vấn để đọc hoặc ghi dữ liệu.
        List<?> lienKet = session.createNativeQuery(
                "SELECT MaLoaiPhong, MaDinhDang FROM LoaiPhong_DinhDang ORDER BY MaDinhDang").list();
        // Duyệt các mục để xây dựng kết quả.
        for (Object ketQua : lienKet) {
            Object[] row = (Object[]) ketQua;
            // Lưu mã loại phòng để dùng ở các bước sau.
            String maLoaiPhong = (String) row[0];
            // Lưu định dạng để dùng ở các bước sau.
            DinhDang dd = danhMuc.get(((Number) row[1]).intValue());
            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (dd != null && DinhDangPhongChieu.hoTro(maLoaiPhong, dd.getTenDinhDang())) {
                // Bổ sung mục vào tập kết quả đang xây dựng.
                theoLoai.computeIfAbsent(maLoaiPhong, ma -> new ArrayList<>()).add(dd);
            }
        }
        return theoLoai;
    }

    /**
     * Lấy danh sách định dạng mà một Phim phát hành (từ bảng Phim_DinhDang)
     */
    public List<DinhDang> getByPhim(Integer maPhim) {
        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (maPhim == null) return java.util.Collections.emptyList();
        // Mở phiên Hibernate và đóng tự động sau khi xử lý.
        try (Session session = HibernateConfig.getFACTORY().openSession()) {
            // Khai báo truy vấn lấy dữ liệu từ cơ sở dữ liệu.
            String sql = "SELECT dd.* FROM DinhDang dd " +
                    "INNER JOIN Phim_DinhDang fdd ON dd.MaDinhDang = fdd.MaDinhDang " +
                    "WHERE fdd.MaPhim = :maPhim ORDER BY dd.MaDinhDang";
            // Tạo truy vấn để đọc hoặc ghi dữ liệu.
            return session.createNativeQuery(sql, DinhDang.class)
                    .setParameter("maPhim", maPhim)
                    .getResultList();
        // Bắt lỗi để trả kết quả phù hợp hoặc hoàn tác thao tác ghi.
        } catch (Exception e) {
            // Ghi chi tiết lỗi để hỗ trợ chẩn đoán.
            e.printStackTrace();
            // Trả danh sách rỗng khi không có dữ liệu phù hợp.
            return java.util.Collections.emptyList();
        }
    }

    /**
     * Lấy phần GIAO (trùng nhau) giữa định dạng Phim có và định dạng Phòng hỗ trợ.
     */
    public List<DinhDang> getCommonFormats(Integer maPhim, Integer maPhong) {
        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (maPhim == null && maPhong == null) return getAll();
        if (maPhim != null && maPhong == null) {
            List<DinhDang> byPhim = getByPhim(maPhim);
            return byPhim.isEmpty() ? getAll() : byPhim;
        }
        // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
        if (maPhim == null) {
            List<DinhDang> byPhong = getByPhong(maPhong);
            return byPhong;
        }

        List<DinhDang> byPhim = getByPhim(maPhim);
        List<DinhDang> byPhong = getByPhong(maPhong);
        // Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng.
        if (byPhim.isEmpty()) return byPhong;

        List<DinhDang> common = new ArrayList<>();
        // Duyệt các mục để xây dựng kết quả.
        for (DinhDang df : byPhim) {
            for (DinhDang dp : byPhong) {
                // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
                if (df.getMaDinhDang() != null && df.getMaDinhDang().equals(dp.getMaDinhDang())) {
                    // Bổ sung mục vào tập kết quả đang xây dựng.
                    common.add(df);
                    break;
                }
            }
        }
        return common;
    }
}
