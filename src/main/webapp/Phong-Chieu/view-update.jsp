<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Cập nhật phòng chiếu - Rạp Chiếu Phim CINEMAX</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/cinema-theme.css?v=7">
</head>
<body>
<div class="app-shell">
    <!-- MENU BÊN TRÁI -->
    <aside class="sidebar" id="sidebar">
        <div class="sidebar-brand">
            <div class="brand-text">
                <h1>Rạp Chiếu Phim CINEMAX</h1>
                <span>Quản lý</span>
            </div>
        </div>

        <nav class="sidebar-menu">
            <div class="menu-group-label">Menu chức năng</div>

            <%-- [Ghi chú - Khánh]: Điều hướng Tổng quan về /thong-ke --%>
            <a href="${pageContext.request.contextPath}/thong-ke" class="nav-item">
                <span>Tổng quan</span>
            </a>

            <div class="nav-group">
                <button type="button" class="nav-item nav-parent" onclick="toggleSubmenu(this)">
                    <span>Quản lí phim</span>
                    <span class="nav-arrow">▾</span>
                </button>
                <div class="nav-submenu">
                    <a href="#" class="nav-subitem">Danh sách phim</a>
                    <a href="${pageContext.request.contextPath}/the-loai/view" class="nav-subitem">Quản lí thể loại</a>
                </div>
            </div>

            <a href="${pageContext.request.contextPath}/phong-chieu/view" class="nav-item active">
                <span>Phòng ghế</span>
            </a>

            <a href="#" class="nav-item">
                <span>Lịch chiếu bán vé</span>
            </a>
        </nav>

        <div class="sidebar-footer">
            <div class="user-card">
                <div class="user-avatar">QL</div>
                <div class="user-info">
                    <div class="name">Quản lý rạp</div>
                    <div class="role">Admin</div>
                </div>
            </div>
            <a href="<%= request.getContextPath() %>/logout" class="role-switch-link" style="color: #ff4757; margin-top: 8px;">Đăng xuất</a>
        </div>
    </aside>

    <!-- NỘI DUNG CẬP NHẬT -->
    <div class="main-wrapper">
        <header class="topbar">
            <div class="topbar-left">
                <button type="button" class="mobile-menu-btn" onclick="toggleSidebar()">☰</button>
                <div class="page-title-wrap">
                    <h2>Cập nhật phòng chiếu</h2>
                </div>
            </div>
            <div class="topbar-right">
                <a href="${pageContext.request.contextPath}/phong-chieu/view" class="btn btn-ghost btn-sm">Quay lại danh sách</a>
            </div>
        </header>

        <main class="content-area">
            <div class="card">
                <div class="card-header">
                    <div>
                        <div class="card-title">Chỉnh sửa thông tin phòng chiếu</div>
                        <div class="card-subtitle">Mã phòng chiếu là khóa chính nên được giữ cố định</div>
                    </div>
                </div>

                <c:if test="${not empty error}">
                    <div class="alert-error">${error}</div>
                </c:if>

                <form action="${pageContext.request.contextPath}/phong-chieu/update" method="post">
                    <div class="form-grid">
                        <div class="form-group">
                            <label for="maPhong">Mã phòng</label>
                            <input type="text" id="maPhong" name="maPhong" class="form-control"
                                   value="${pc.maPhong}" readonly>
                        </div>
                        <div class="form-group">
                            <label for="tenPhong">Tên phòng</label>
                            <input type="text" id="tenPhong" name="tenPhong" class="form-control"
                                   value="${pc.tenPhong}">
                        </div>
                        <div class="form-group">
                            <label for="loaiPhong">Loại phòng chiếu</label>
                            <select id="loaiPhong" name="loaiPhong" class="form-control">
                                <option value="">-- Chọn loại phòng chiếu --</option>
                                <option value="2D" ${pc.loaiPhong == '2D' ? 'selected' : ''}>2D (Tiêu chuẩn)</option>
                                <option value="3D" ${pc.loaiPhong == '3D' ? 'selected' : ''}>3D (Kính 3D)</option>
                                <option value="IMAX" ${pc.loaiPhong == 'IMAX' ? 'selected' : ''}>IMAX (Màn hình siêu lớn)</option>
                                <option value="4DX" ${pc.loaiPhong == '4DX' ? 'selected' : ''}>4DX (Ghế chuyển động & hiệu ứng)</option>
                                <option value="VIP" ${pc.loaiPhong == 'VIP' ? 'selected' : ''}>VIP (Ghế sofa cao cấp)</option>
                                <option value="ScreenX" ${pc.loaiPhong == 'ScreenX' ? 'selected' : ''}>ScreenX (Chiếu 3 màn hình)</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label for="sucChua">Sức chứa</label>
                            <input type="number" id="sucChua" name="sucChua" class="form-control"
                                   min="${minSeats != null && minSeats > 0 ? minSeats : 1}"
                                   value="${pc.sucChua}">
                            <c:if test="${minSeats != null && minSeats > 0}">
                                <small style="color:#e11d48; font-size:12px; margin-top:4px; display:block;">
                                    Phòng hiện đã có ${minSeats} chỗ ngồi. Sức chứa không được nhỏ hơn ${minSeats}.
                                </small>
                            </c:if>
                        </div>
                        <div class="form-group" style="grid-column: 1 / -1;">
                            <label>Định dạng trình chiếu hỗ trợ</label>
                            <div style="display:flex; flex-wrap:wrap; gap:8px; padding:6px 0;">
                                <c:forEach items="${listDinhDang}" var="dd">
                                    <c:set var="isChecked" value="false" />
                                    <c:forEach items="${selectedDinhDangIds}" var="sid">
                                        <c:if test="${sid == dd.maDinhDang}"><c:set var="isChecked" value="true" /></c:if>
                                    </c:forEach>
                                    <label style="display:inline-flex; align-items:center; gap:5px; padding:5px 10px; background:#f8fafc; border:1px solid #cbd5e1; border-radius:6px; font-size:12.5px; font-weight:600; cursor:pointer;">
                                        <input type="checkbox" name="dinhDangIds" value="${dd.maDinhDang}" ${isChecked ? 'checked' : ''}>
                                        <span>${dd.tenDinhDang}</span>
                                    </label>
                                </c:forEach>
                            </div>
                        </div>
                    </div>
                    <div class="form-actions">
                        <button type="submit" class="btn btn-pink">Lưu cập nhật</button>
                        <a href="${pageContext.request.contextPath}/phong-chieu/view" class="btn btn-outline">Hủy</a>
                    </div>
                </form>
            </div>

            <div class="card">
                <div class="card-header">
                    <div>
                        <div class="card-title">Danh sách phòng chiếu hiện có</div>
                    </div>
                </div>
                <div class="table-wrap">
                    <table>
                        <thead>
                        <tr>
                            <th>STT</th>
                            <th>Mã phòng</th>
                            <th>Tên phòng</th>
                            <th>Loại phòng</th>
                            <th>Sức chứa</th>
                            <th>Hành động</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach items="${listPhongChieu}" var="item" varStatus="st">
                            <tr>
                                <td>${(currentPage - 1) * 5 + st.index + 1}</td>
                                <td><strong>${item.maPhong}</strong></td>
                                <td>${item.tenPhong}</td>
                                <td>${item.loaiPhong}</td>
                                <td>${item.sucChua} ghế</td>
                                <td>
                                    <a href="${pageContext.request.contextPath}/phong-chieu/view-update?id=${item.maPhong}"
                                       class="btn btn-outline btn-sm">Sửa</a>
                                </td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </main>
    </div>
</div>

<script src="${pageContext.request.contextPath}/assets/js/cinema-mock.js?v=4"></script>
</body>
</html>
