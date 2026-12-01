<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <%-- Khai báo mã UTF-8 để hiển thị đúng tiếng Việt. --%>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Cập nhật phòng chiếu - Rạp Chiếu Phim CINEMAX</title>
    <%-- Nạp bộ kiểu giao diện chung của CINEMAX. --%>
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
            <%-- Chuyển đến luồng đăng xuất khỏi hệ thống. --%>
            <a href="<%= request.getContextPath() %>/logout" class="role-switch-link" style="color: #ff4757; margin-top: 8px;">Đăng xuất</a>
        </div>
    </aside>

    <!-- NỘI DUNG CẬP NHẬT -->
    <div class="main-wrapper">
        <%-- Nhóm tiêu đề và các thao tác chính của màn hình. --%>
        <header class="topbar">
            <div class="topbar-left">
                <%-- Đóng hoặc mở thanh điều hướng trên màn hình nhỏ. --%>
                <button type="button" class="mobile-menu-btn" onclick="toggleSidebar()">☰</button>
                <div class="page-title-wrap">
                    <h2>Cập nhật phòng chiếu</h2>
                </div>
            </div>
            <div class="topbar-right">
                <a href="${pageContext.request.contextPath}/phong-chieu/view" class="btn btn-ghost btn-sm">Quay lại danh sách</a>
            </div>
        </header>

        <%-- Đánh dấu vùng nội dung chính của trang. --%>
        <main class="content-area">
            <div class="card">
                <div class="card-header">
                    <div>
                        <div class="card-title">Chỉnh sửa thông tin phòng chiếu</div>
                        <div class="card-subtitle">Mã phòng chiếu là khóa chính nên được giữ cố định</div>
                    </div>
                </div>

                <%-- Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng. --%>
                <c:if test="${not empty error}">
                    <%-- Hiển thị phản hồi kiểm tra hoặc lưu dữ liệu. --%>
                    <div class="alert-error">${error}</div>
                </c:if>

                <%-- Gửi dữ liệu để cập nhật bản ghi đã chọn. --%>
                <form action="${pageContext.request.contextPath}/phong-chieu/update" method="post">
                    <%-- Chia các trường nhập theo lưới để dễ đọc. --%>
                    <div class="form-grid">
                        <div class="form-group">
                            <%-- Gắn nhãn mã phòng với ô nhập tương ứng. --%>
                            <label for="maPhong">Mã phòng</label>
                            <%-- Tạo ô nhập mã phòng trong biểu mẫu. --%>
                            <input type="text" id="maPhong" name="maPhong" class="form-control"
                                   value="${pc.maPhong}" readonly>
                        </div>
                        <div class="form-group">
                            <%-- Gắn nhãn tên phòng với ô nhập tương ứng. --%>
                            <label for="tenPhong">Tên phòng</label>
                            <%-- Tạo ô nhập tên phòng trong biểu mẫu. --%>
                            <input type="text" id="tenPhong" name="tenPhong" class="form-control"
                                   value="${pc.tenPhong}">
                        </div>
                        <div class="form-group">
                            <%-- Gắn nhãn loại phòng với ô nhập tương ứng. --%>
                            <label for="loaiPhong">Loại phòng chiếu</label>
                            <%-- Cho phép chọn loại phòng từ danh sách. --%>
                            <select id="loaiPhong" name="loaiPhong" class="form-control" required>
                                <option value="">-- Chọn loại phòng chiếu --</option>
                                <%-- Duyệt danh mục loại phòng để dựng các mục giao diện. --%>
                                <c:forEach items="${listLoaiPhong}" var="lp">
                                    <option value="<c:out value='${lp.maLoaiPhong}'/>" ${loaiPhongTheoMa[pc.maLoaiPhongHienThi].maLoaiPhong == lp.maLoaiPhong ? 'selected' : ''}>
                                        <%-- Xuất nội dung dưới dạng văn bản HTML đã được thoát ký tự. --%>
                                        <c:out value="${lp.tenLoaiPhong}"/>
                                    </option>
                                </c:forEach>
                            </select>
                        </div>
                        <div class="form-group">
                            <%-- Gắn nhãn sức chứa với ô nhập tương ứng. --%>
                            <label for="sucChua">Sức chứa</label>
                            <%-- Tạo ô nhập sức chứa trong biểu mẫu. --%>
                            <input type="number" id="sucChua" name="sucChua" class="form-control"
                                   min="${minSeats != null && minSeats > 0 ? minSeats : 1}"
                                   value="${pc.sucChua}">
                            <%-- Kiểm tra dữ liệu có tồn tại trước khi tiếp tục. --%>
                            <c:if test="${minSeats != null && minSeats > 0}">
                                <small style="color:#e11d48; font-size:12px; margin-top:4px; display:block;">
                                    Phòng hiện đã có ${minSeats} chỗ ngồi. Sức chứa không được nhỏ hơn ${minSeats}.
                                </small>
                            </c:if>
                        </div>
                    </div>
                    <%-- Nhóm các nút xác nhận, lưu hoặc hủy. --%>
                    <div class="form-actions">
                        <%-- Gửi dữ liệu từ biểu mẫu này. --%>
                        <button type="submit" class="btn btn-pink">Lưu cập nhật</button>
                        <%-- Đóng hộp thoại hoặc hủy thao tác đang làm. --%>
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
                <%-- Cho bảng cuộn khi chiều rộng vùng chứa bị giới hạn. --%>
                <div class="table-wrap">
                    <%-- Hiển thị danh sách bản ghi theo từng cột. --%>
                    <table>
                        <%-- Khai báo tiêu đề các cột để đọc bảng dễ hơn. --%>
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
                        <%-- Chứa các dòng dữ liệu được dựng từ kết quả truy vấn. --%>
                        <tbody>
                        <%-- Duyệt danh sách phòng chiếu để dựng các mục giao diện. --%>
                        <c:forEach items="${listPhongChieu}" var="item" varStatus="st">
                            <tr>
                                <td>${(currentPage - 1) * 5 + st.index + 1}</td>
                                <td><strong>${item.maPhong}</strong></td>
                                <td>${item.tenPhong}</td>
                                <td><c:out value="${loaiPhongTheoMa[item.maLoaiPhongHienThi].tenLoaiPhong}" default="${item.maLoaiPhongHienThi}"/></td>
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

<%-- Nạp mã xử lý tương tác cho màn hình. --%>
<script src="${pageContext.request.contextPath}/assets/js/cinema-mock.js?v=4"></script>
</body>
</html>
