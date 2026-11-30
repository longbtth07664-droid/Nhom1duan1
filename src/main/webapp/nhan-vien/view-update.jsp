<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix = "c" uri = "http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sửa thông tin nhân viên - Rạp Chiếu Phim CINEMAX</title>
    <!-- Giữ lại Bootstrap hoặc đổi sang link cinema-theme.css tùy bạn chọn -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
</head>
<body class="bg-secondary bg-opacity-25">
<div class="container d-flex justify-content-center align-items-center min-vh-100 py-4">
    <div class="card shadow p-4 bg-white rounded" style="width: 550px;">
        <div class="d-flex justify-content-between align-items-center mb-3">
            <h5 class="fw-bold mb-0">Sửa thông tin nhân viên</h5>
            <!-- Thêm contextPath cho nút đóng (x) -->
            <a href="${pageContext.request.contextPath}/nhan-vien/view" class="btn-close" aria-label="Close"></a>
        </div>

        <c:if test="${not empty errorMessage}">
            <div class="alert alert-danger py-2" role="alert">
                <c:out value="${errorMessage}" />
            </div>
        </c:if>

        <!-- Thêm contextPath vào action của form -->
        <form action="${pageContext.request.contextPath}/nhan-vien/update?id=${nv.id}" method="post">
            <div class="mb-3">
                <label class="form-label fw-bold">Mã tài khoản</label>
                <input type="text" class="form-control bg-light" value="${nv.id}" readonly>
            </div>
            <div class="mb-3">
                <label class="form-label fw-bold">Họ Tên <span class="text-danger">*</span></label>
                <input type="text" name="hoTen" class="form-control" value="${nv.hoTen}" required>
            </div>
            <!-- Đã bổ sung trường CCCD -->
            <div class="mb-3">
                <label class="form-label fw-bold">CCCD <span class="text-danger">*</span></label>
                <input type="text" name="cccd" class="form-control"
                       placeholder="0xxxxxxxxxxx"
                       value="${nv.cccd}"
                       pattern="0\d{11}"
                       title="CCCD gồm 12 chữ số và bắt đầu bằng 0" required>
            </div>
            <div class="mb-3">
                <label class="form-label fw-bold">Email <span class="text-danger">*</span></label>
                <input type="email" name="email" class="form-control" value="${nv.email}" required>
            </div>
            <div class="mb-3">
                <label class="form-label fw-bold">Số Điện Thoại <span class="text-danger">*</span></label>
                <input type="text" name="soDienThoai" class="form-control"
                       value="${nv.soDienThoai}"
                       pattern="0\d{9,10}"
                       title="SĐT gồm 10-11 chữ số, bắt đầu bằng 0" required>
            </div>
            <div class="mb-3">
                <label class="form-label fw-bold">Địa Chỉ <span class="text-danger">*</span></label>
                <input type="text" name="diaChi" class="form-control" value="${nv.diaChi}" required>
            </div>
            <div class="mb-3">
                <label class="form-label fw-bold">Username <span class="text-danger">*</span></label>
                <input type="text" name="username" class="form-control" value="${nv.username}" required>
            </div>
            <div class="mb-3">
                <label class="form-label fw-bold">Password <span class="text-danger">*</span></label>
                <input type="password" name="matKhau" class="form-control" value="${nv.matKhau}" required>
            </div>
            <div class="mb-3">
                <label class="form-label fw-bold">Vai Trò</label>
                <c:choose>
                    <c:when test="${nv.vaiTro == 'QuanLy' || nv.vaiTro == 'Quản lý'}">
                        <input type="text" class="form-control bg-light" value="Quản Lý" readonly>
                    </c:when>
                    <c:when test="${nv.vaiTro == 'NhanVien' || nv.vaiTro == 'Nhân viên'}">
                        <input type="text" class="form-control bg-light" value="Nhân Viên" readonly>
                    </c:when>
                    <c:otherwise>
                        <input type="text" class="form-control bg-light" value="${nv.vaiTro}" readonly>
                    </c:otherwise>
                </c:choose>
                <input type="hidden" name="vaiTro" value="${nv.vaiTro}">
            </div>
            <div class="mb-3">
                <label class="form-label fw-bold">Trạng Thái</label>
                <c:choose>
                    <c:when test="${nv.vaiTro == 'QuanLy' || nv.vaiTro == 'Quản lý'}">
                        <input type="text" class="form-control bg-light" value="Đang làm việc" readonly>
                        <input type="hidden" name="trangThai" value="Đang làm việc">
                        <div class="form-text text-muted">Tài khoản Quản lý không áp dụng trạng thái Nghỉ việc.</div>
                    </c:when>
                    <c:otherwise>
                        <select name="trangThai" class="form-select">
                            <option value="Đang làm việc" ${nv.trangThai == 'Đang làm việc' ? 'selected' : ''}>Đang làm việc</option>
                            <option value="Nghỉ việc" ${nv.trangThai == 'Nghỉ việc' ? 'selected' : ''}>Nghỉ việc</option>
                        </select>
                    </c:otherwise>
                </c:choose>
            </div>

            <div class="d-flex justify-content-end gap-2 mt-4">
                <!-- Thêm contextPath cho nút Hủy -->
                <a href="${pageContext.request.contextPath}/nhan-vien/view" class="btn btn-light px-4">Hủy</a>
                <button type="submit" class="btn btn-danger px-4">Lưu cập nhật</button>
            </div>
        </form>
    </div>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>