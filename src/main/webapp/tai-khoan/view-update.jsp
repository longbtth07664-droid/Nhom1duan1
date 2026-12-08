<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Cập nhật tài khoản - Rạp Chiếu Phim CINEMAX</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/cinema-theme.css?v=7">
</head>
<body>
<div class="app-shell">
    <div class="main-wrapper" style="width: 100%;">
        <header class="topbar">
            <div class="topbar-left">
                <div class="page-title-wrap">
                    <h2>Quản lý tài khoản</h2>
                </div>
            </div>
            <div class="topbar-right">
                <a href="${pageContext.request.contextPath}/tai-khoan/view" class="btn btn-ghost btn-sm">← Quay lại danh sách</a>
            </div>
        </header>

        <main class="content-area">
            <div class="card" style="max-width: 600px; margin: 0 auto;">
                <div class="card-header">
                    <div>
                        <div class="card-title">Cập nhật thông tin tài khoản</div>
                        <div class="card-subtitle">Mã tài khoản hệ thống: #${tk.maTK}</div>
                    </div>
                </div>

                <c:if test="${not empty errorMessage}">
                    <div style="margin: 16px 20px 0; padding: 10px 14px; border-radius: 6px; background: #ffe3e3; color: #c92a2a; font-weight: 500;">
                        <c:out value="${errorMessage}"/>
                    </div>
                </c:if>

                <form action="${pageContext.request.contextPath}/tai-khoan/update" method="post" style="padding: 20px;">
                    <input type="hidden" name="maTK" value="${tk.maTK}">

                    <div class="form-stack">
                        <div class="form-group">
                            <label>Họ Tên (Nhân sự sở hữu)</label>
                            <input type="text" class="form-control" value="<c:out value='${tk.hoTen}'/>" readonly style="background: #f1f3f5; color: #495057; cursor: not-allowed;">
                        </div>

                        <div class="form-group">
                            <label>Username <span class="required-star">*</span></label>
                            <input type="text" name="username" class="form-control" value="<c:out value='${tk.username}'/>" required>
                        </div>

                        <div class="form-group">
                            <label>Password <span class="required-star">*</span></label>
                            <input type="text" name="password" class="form-control" value="<c:out value='${tk.password}'/>" required>
                        </div>

                        <!-- Khóa vai trò: không cho QuanLy xuống NhanVien hoặc NhanVien lên QuanLy -->
                        <div class="form-group">
                            <label>Vai Trò</label>
                            <c:choose>
                                <c:when test="${tk.vaiTro == 'QuanLy' || tk.vaiTro == 'Quản lý'}">
                                    <input type="text" class="form-control" value="Quản Lý" readonly style="background: #f1f3f5; color: #495057; cursor: not-allowed;">
                                    <input type="hidden" name="vaiTro" value="QuanLy">
                                </c:when>
                                <c:when test="${tk.vaiTro == 'ThuNgan' || tk.vaiTro == 'Thu ngân'}">
                                    <input type="text" class="form-control" value="Thu Ngân" readonly style="background: #f1f3f5; color: #495057; cursor: not-allowed;">
                                    <input type="hidden" name="vaiTro" value="ThuNgan">
                                </c:when>
                                <c:otherwise>
                                    <input type="text" class="form-control" value="Nhân Viên" readonly style="background: #f1f3f5; color: #495057; cursor: not-allowed;">
                                    <input type="hidden" name="vaiTro" value="NhanVien">
                                </c:otherwise>
                            </c:choose>
                            <small style="color: #6c757d;">Không hỗ trợ thay đổi vai trò giữa Quản lý và Nhân viên.</small>
                        </div>

                        <!-- Trạng thái chỉ có Đang làm việc hoặc Nghỉ việc; QuanLy luôn Đang làm việc -->
                        <div class="form-group">
                            <label>Trạng Thái</label>
                            <c:choose>
                                <c:when test="${tk.vaiTro == 'QuanLy' || tk.vaiTro == 'Quản lý'}">
                                    <input type="text" class="form-control" value="Đang làm việc" readonly style="background: #f1f3f5; color: #495057; cursor: not-allowed;">
                                    <input type="hidden" name="trangThai" value="Đang làm việc">
                                    <small style="color: #6c757d;">Tài khoản Quản lý không được chuyển sang Nghỉ việc.</small>
                                </c:when>
                                <c:otherwise>
                                    <select name="trangThai" class="form-control" style="background:var(--bg-card, #fff);">
                                        <option value="Đang làm việc" ${tk.trangThai == 'Đang làm việc' ? 'selected' : ''}>Đang làm việc</option>
                                        <option value="Nghỉ việc" ${tk.trangThai == 'Nghỉ việc' ? 'selected' : ''}>Nghỉ việc</option>
                                    </select>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>

                    <div class="modal-footer" style="margin-top: 25px;">
                        <a href="${pageContext.request.contextPath}/tai-khoan/view" class="btn btn-ghost">Hủy</a>
                        <button type="submit" class="btn btn-pink">Lưu thay đổi</button>
                    </div>
                </form>
            </div>
        </main>
    </div>
</div>
</body>
</html>