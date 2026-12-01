<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <%-- Khai báo mã UTF-8 để hiển thị đúng tiếng Việt. --%>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lí loại phòng - Rạp Chiếu Phim CINEMAX</title>
    <%-- Nạp bộ kiểu giao diện chung của CINEMAX. --%>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/cinema-theme.css?v=8">
    <%-- Khai báo kiểu hiển thị riêng của trang. --%>
    <style>
        .alert-success {
            <%-- Đặt khoảng trống phía trong phần tử. --%>
            padding: 12px 16px;
            <%-- Bo góc của phần tử. --%>
            border-radius: var(--radius-sm);
            <%-- Đặt màu nền. --%>
            background-color: #ecfdf5;
            <%-- Đặt màu chữ hoặc biểu tượng. --%>
            color: #065f46;
            <%-- Vẽ đường viền của khối. --%>
            border: 1px solid #a7f3d0;
            <%-- Căn khoảng cách ở cạnh được chỉ định. --%>
            margin-bottom: 16px;
            <%-- Điều chỉnh cỡ chữ. --%>
            font-size: 13px;
            <%-- Điều chỉnh độ đậm của chữ. --%>
            font-weight: 500;
        }
        .btn-danger-outline {
            <%-- Đặt nền cho phần tử. --%>
            background: #fff1f2;
            <%-- Đặt màu chữ hoặc biểu tượng. --%>
            color: #e11d48;
            <%-- Vẽ đường viền của khối. --%>
            border: 1px solid #fda4af;
        }
        <%-- Đổi giao diện khi người dùng tương tác với phần tử. --%>
        .btn-danger-outline:hover {
            <%-- Đặt nền cho phần tử. --%>
            background: #ffe4e6;
            <%-- Đặt màu chữ hoặc biểu tượng. --%>
            color: #be123c;
            <%-- Điều chỉnh viền tại cạnh hoặc trạng thái tương ứng. --%>
            border-color: #f43f5e;
        }
    </style>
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
                    <a href="${pageContext.request.contextPath}/phim/view" class="nav-subitem">Danh sách phim</a>
                    <a href="${pageContext.request.contextPath}/the-loai/view" class="nav-subitem">Quản lí thể loại</a>
                </div>
            </div>

            <div class="nav-group open">
                <button type="button" class="nav-item nav-parent active" onclick="toggleSubmenu(this)">
                    <span>Phòng ghế</span>
                    <span class="nav-arrow">▾</span>
                </button>
                <div class="nav-submenu">
                    <a href="${pageContext.request.contextPath}/phong-chieu/view" class="nav-subitem">Danh sách phòng chiếu</a>
                    <a href="${pageContext.request.contextPath}/loai-phong/view" class="nav-subitem active">Quản lí loại phòng</a>
                </div>
            </div>

            <a href="#" class="nav-item">
                <span>Lịch chiếu bán vé</span>
            </a>

            <a href="${pageContext.request.contextPath}/quan-ly-san-pham" class="nav-item">
                <span>Quản lí sản phẩm</span>
            </a>

            <a href="${pageContext.request.contextPath}/quan-ly-combo" class="nav-item">
                <span>Quản lí combo</span>
            </a>

            <a href="${pageContext.request.contextPath}/khach-hang/view" class="nav-item">
                <span>Quản lí khách hàng</span>
            </a>

            <a href="${pageContext.request.contextPath}/hoa-don" class="nav-item">
                <span>Quản lí hóa đơn</span>
            </a>

            <a href="${pageContext.request.contextPath}/hoa-don" class="nav-item">
                <span>Quản lí hóa đơn</span>
            </a>

            <a href="${pageContext.request.contextPath}/nhan-vien/view" class="nav-item">
                <span>Quản lý nhân viên</span>
            </a>

            <a href="${pageContext.request.contextPath}/tai-khoan/view" class="nav-item">
                <span>Quản lý tài khoản</span>
            </a>
        </nav>

        <div class="sidebar-footer">
            <div class="user-card">
                <div class="user-avatar">QL</div>
                <div class="user-info">
                    <div class="name"><%= session.getAttribute("userName") != null ? session.getAttribute("userName") : "Quản lý rạp" %></div>
                    <div class="role"><%= session.getAttribute("userRole") != null ? session.getAttribute("userRole") : "Admin" %></div>
                </div>
            </div>

            <%-- Chuyển đến luồng đăng xuất khỏi hệ thống. --%>
            <a href="<%= request.getContextPath() %>/logout" class="role-switch-link" style="color: #ff4757; margin-top: 8px;">Đăng xuất</a>
        </div>
    </aside>

    <!-- NỘI DUNG QUẢN LÍ LOẠI PHÒNG -->
    <div class="main-wrapper">
        <%-- Nhóm tiêu đề và các thao tác chính của màn hình. --%>
        <header class="topbar">
            <div class="topbar-left">
                <%-- Đóng hoặc mở thanh điều hướng trên màn hình nhỏ. --%>
                <button type="button" class="mobile-menu-btn" onclick="toggleSidebar()">☰</button>
                <div class="page-title-wrap">
                    <h2>Quản lí loại phòng chiếu</h2>
                </div>
            </div>
            <div class="topbar-right">
                <a href="${pageContext.request.contextPath}/phong-chieu/view" class="btn btn-outline btn-sm" style="margin-right: 8px;">
                    &lsaquo; Danh sách phòng chiếu
                </a>
                <%-- [Ghi chú - Khánh]: Menu chính trỏ về Tổng quan /thong-ke --%>
                <a href="${pageContext.request.contextPath}/thong-ke" class="btn btn-ghost btn-sm">Menu chính</a>
            </div>
        </header>

        <%-- Đánh dấu vùng nội dung chính của trang. --%>
        <main class="content-area">
            <!-- THÔNG BÁO TRẠNG THÁI -->
            <c:if test="${param.msg == 'add_ok'}">
                <div class="alert-success">✓ Thêm loại phòng mới thành công!</div>
            </c:if>
            <%-- Kiểm tra điều kiện về mã thông báo. --%>
            <c:if test="${param.msg == 'update_ok'}">
                <div class="alert-success">✓ Cập nhật thông tin loại phòng thành công!</div>
            </c:if>
            <%-- Kiểm tra điều kiện về mã thông báo. --%>
            <c:if test="${param.msg == 'delete_ok'}">
                <div class="alert-success">✓ Đã xóa loại phòng thành công!</div>
            </c:if>
            <%-- Kiểm tra điều kiện về mã thông báo. --%>
            <c:if test="${param.msg == 'in_use'}">
                <%-- Hiển thị phản hồi kiểm tra hoặc lưu dữ liệu. --%>
                <div class="alert-error">✕ Không thể xóa loại phòng này vì đang được sử dụng bởi một hoặc nhiều phòng chiếu!</div>
            </c:if>
            <%-- Kiểm tra điều kiện về mã thông báo và thông báo lỗi. --%>
            <c:if test="${param.msg == 'error'}">
                <%-- Hiển thị phản hồi kiểm tra hoặc lưu dữ liệu. --%>
                <div class="alert-error">✕ Đã có lỗi xảy ra! Vui lòng thử lại sau.</div>
            </c:if>

            <div class="card">
                <div class="card-header">
                    <div>
                        <div class="card-title">Danh sách loại phòng chiếu</div>
                        <div class="card-subtitle">Quản lý các định dạng, công nghệ trình chiếu và phân loại phòng của rạp</div>
                    </div>
                    <div style="display:flex; align-items:center; gap:10px;">
                        <%-- Mở biểu mẫu thêm bản ghi mới. --%>
                        <button type="button" class="btn btn-pink" onclick="openAddLoaiPhong()">+ Thêm loại phòng</button>
                        <span class="badge-pink">${listLoaiPhong.size()} loại phòng</span>
                    </div>
                </div>

                <%-- Cho bảng cuộn khi chiều rộng vùng chứa bị giới hạn. --%>
                <div class="table-wrap">
                    <%-- Hiển thị danh sách bản ghi theo từng cột. --%>
                    <table>
                        <%-- Khai báo tiêu đề các cột để đọc bảng dễ hơn. --%>
                        <thead>
                        <tr>
                            <th style="width: 50px;">STT</th>
                            <th style="width: 140px;">Mã loại phòng</th>
                            <th style="width: 220px;">Tên loại phòng</th>
                            <th>Mô tả / Đặc điểm kỹ thuật</th>
                            <th style="width: 200px; text-align: center;">Hành động</th>
                        </tr>
                        </thead>
                        <%-- Chứa các dòng dữ liệu được dựng từ kết quả truy vấn. --%>
                        <tbody>
                        <%-- Duyệt danh mục loại phòng để dựng các mục giao diện. --%>
                        <c:forEach items="${listLoaiPhong}" var="item" varStatus="st">
                            <tr>
                                <td>${st.index + 1}</td>
                                <td><strong><c:out value="${item.maLoaiPhong}"/></strong></td>
                                <td><c:out value="${item.tenLoaiPhong}"/></td>
                                <td style="color: var(--text-secondary);"><c:out value="${not empty item.moTa ? item.moTa : 'Chưa có mô tả'}"/></td>
                                <td style="text-align: center;">
                                    <div class="action-group" style="justify-content: center;">
                                        <button type="button"
                                                class="btn btn-ghost btn-sm"
                                                data-ma="<c:out value='${item.maLoaiPhong}'/>"
                                                data-ten="<c:out value='${item.tenLoaiPhong}'/>"
                                                data-mota="<c:out value='${item.moTa}'/>"
                                                onclick="openDetailLoaiPhongFromBtn(this)">Chi tiết</button>
                                        <button type="button"
                                                class="btn btn-outline btn-sm"
                                                data-ma="<c:out value='${item.maLoaiPhong}'/>"
                                                data-ten="<c:out value='${item.tenLoaiPhong}'/>"
                                                data-mota="<c:out value='${item.moTa}'/>"
                                                onclick="openEditLoaiPhongFromBtn(this)">Sửa</button>
                                        <a href="${pageContext.request.contextPath}/loai-phong/delete?id=${item.maLoaiPhong}"
                                           class="btn btn-sm btn-danger-outline"
                                           onclick="return confirm('Bạn có chắc chắn muốn xóa loại phòng [${item.maLoaiPhong} - ${item.tenLoaiPhong}] không?');">Xóa</a>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                        <%-- Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng. --%>
                        <c:if test="${empty listLoaiPhong}">
                            <tr>
                                <td colspan="5" style="text-align: center; color: var(--text-muted); padding: 30px;">
                                    Chưa có loại phòng chiếu nào!
                                </td>
                            </tr>
                        </c:if>
                        </tbody>
                    </table>
                </div>
            </div>
        </main>
    </div>
</div>

<!-- POP-UP THÊM LOẠI PHÒNG -->
<div class="modal-backdrop ${openModal == 'add' ? 'open' : ''}" id="addLoaiPhongModal">
    <div class="modal-box">
        <%-- Hiển thị tiêu đề và nút đóng hộp thoại. --%>
        <div class="modal-header">
            <h3>Thêm loại phòng chiếu</h3>
            <%-- Đóng hộp thoại hoặc hủy thao tác đang làm. --%>
            <button type="button" class="modal-close" onclick="closeModal('addLoaiPhongModal')">&times;</button>
        </div>

        <%-- Mở đúng hộp thoại khi máy chủ trả dữ liệu hoặc lỗi. --%>
        <c:if test="${openModal == 'add' and not empty error}">
            <%-- Hiển thị phản hồi kiểm tra hoặc lưu dữ liệu. --%>
            <div class="alert-error" id="addLoaiPhongError"><c:out value="${error}"/></div>
        </c:if>

        <%-- Gửi dữ liệu để thêm một bản ghi mới. --%>
        <form action="${pageContext.request.contextPath}/loai-phong/add" method="post">
            <div class="form-stack">
                <div class="form-group">
                    <%-- Gắn nhãn mã loại phòng với ô nhập tương ứng. --%>
                    <label for="addMaLoaiPhong">Mã loại phòng<span class="required-star">*</span></label>
                    <%-- Tạo ô nhập mã loại phòng trong biểu mẫu. --%>
                    <input type="text" id="addMaLoaiPhong" name="maLoaiPhong" class="form-control"
                           value="${openModal == 'add' ? lp.maLoaiPhong : ''}"
                           placeholder="VD: 2D, 3D, IMAX, 4DX, VIP">
                </div>
                <div class="form-group">
                    <%-- Gắn nhãn tên loại phòng với ô nhập tương ứng. --%>
                    <label for="addTenLoaiPhong">Tên loại phòng<span class="required-star">*</span></label>
                    <%-- Tạo ô nhập tên loại phòng trong biểu mẫu. --%>
                    <input type="text" id="addTenLoaiPhong" name="tenLoaiPhong" class="form-control"
                           value="${openModal == 'add' ? lp.tenLoaiPhong : ''}"
                           placeholder="VD: Phòng chiếu IMAX Laser">
                </div>
                <div class="form-group">
                    <label for="addMoTa">Mô tả / Đặc điểm kỹ thuật</label>
                    <textarea id="addMoTa" name="moTa" class="form-control" rows="3"
                              placeholder="VD: Màn hình cong siêu lớn, máy chiếu đôi Laser sắc nét">${openModal == 'add' ? lp.moTa : ''}</textarea>
                </div>
                <div style="font-size:12px; color:var(--text-secondary);">
                    (<span class="required-star">*</span>) Trường bắt buộc nhập
                </div>
            </div>
            <%-- Nhóm các nút xác nhận, lưu hoặc hủy. --%>
            <div class="modal-footer">
                <%-- Đóng hộp thoại hoặc hủy thao tác đang làm. --%>
                <button type="button" class="btn btn-ghost" onclick="closeModal('addLoaiPhongModal')">Hủy</button>
                <%-- Mở biểu mẫu thêm bản ghi mới. --%>
                <button type="submit" class="btn btn-pink">Thêm</button>
            </div>
        </form>
    </div>
</div>

<!-- POP-UP SỬA LOẠI PHÒNG -->
<div class="modal-backdrop ${openModal == 'update' ? 'open' : ''}" id="editLoaiPhongModal">
    <div class="modal-box">
        <%-- Hiển thị tiêu đề và nút đóng hộp thoại. --%>
        <div class="modal-header">
            <h3>Sửa loại phòng chiếu</h3>
            <%-- Đóng hộp thoại hoặc hủy thao tác đang làm. --%>
            <button type="button" class="modal-close" onclick="closeModal('editLoaiPhongModal')">&times;</button>
        </div>

        <%-- Mở đúng hộp thoại khi máy chủ trả dữ liệu hoặc lỗi. --%>
        <c:if test="${openModal == 'update' and not empty error}">
            <%-- Hiển thị phản hồi kiểm tra hoặc lưu dữ liệu. --%>
            <div class="alert-error" id="editLoaiPhongError"><c:out value="${error}"/></div>
        </c:if>

        <%-- Gửi dữ liệu để cập nhật bản ghi đã chọn. --%>
        <form action="${pageContext.request.contextPath}/loai-phong/update" method="post">
            <div class="form-stack">
                <div class="form-group">
                    <%-- Gắn nhãn mã loại phòng với ô nhập tương ứng. --%>
                    <label for="editMaLoaiPhong">Mã loại phòng<span class="required-star">*</span></label>
                    <%-- Tạo ô nhập mã loại phòng trong biểu mẫu. --%>
                    <input type="text" id="editMaLoaiPhong" name="maLoaiPhong" class="form-control"
                           value="${openModal == 'update' ? lp.maLoaiPhong : ''}" readonly>
                </div>
                <div class="form-group">
                    <%-- Gắn nhãn tên loại phòng với ô nhập tương ứng. --%>
                    <label for="editTenLoaiPhong">Tên loại phòng<span class="required-star">*</span></label>
                    <%-- Tạo ô nhập tên loại phòng trong biểu mẫu. --%>
                    <input type="text" id="editTenLoaiPhong" name="tenLoaiPhong" class="form-control"
                           value="${openModal == 'update' ? lp.tenLoaiPhong : ''}" required>
                </div>
                <div class="form-group">
                    <label for="editMoTa">Mô tả / Đặc điểm kỹ thuật</label>
                    <textarea id="editMoTa" name="moTa" class="form-control" rows="3">${openModal == 'update' ? lp.moTa : ''}</textarea>
                </div>
                <div style="font-size:12px; color:var(--text-secondary);">
                    (<span class="required-star">*</span>) Trường bắt buộc nhập
                </div>
            </div>
            <%-- Nhóm các nút xác nhận, lưu hoặc hủy. --%>
            <div class="modal-footer">
                <%-- Đóng hộp thoại hoặc hủy thao tác đang làm. --%>
                <button type="button" class="btn btn-ghost" onclick="closeModal('editLoaiPhongModal')">Hủy</button>
                <%-- Gửi dữ liệu từ biểu mẫu này. --%>
                <button type="submit" class="btn btn-pink">Lưu cập nhật</button>
            </div>
        </form>
    </div>
</div>

<!-- POP-UP CHI TIẾT LOẠI PHÒNG -->
<div class="modal-backdrop ${openModal == 'detail' ? 'open' : ''}" id="detailLoaiPhongModal">
    <div class="modal-box">
        <%-- Hiển thị tiêu đề và nút đóng hộp thoại. --%>
        <div class="modal-header">
            <h3>Chi tiết loại phòng chiếu</h3>
            <%-- Mở thông tin chi tiết của bản ghi. --%>
            <button type="button" class="modal-close" onclick="closeModal('detailLoaiPhongModal')">&times;</button>
        </div>
        <div class="form-stack">
            <div class="form-group">
                <label>Mã loại phòng</label>
                <div class="form-control" style="background:var(--bg-input);" id="detailMaLoaiPhong"><c:out value="${lp.maLoaiPhong}"/></div>
            </div>
            <div class="form-group">
                <label>Tên loại phòng</label>
                <div class="form-control" style="background:var(--bg-input);" id="detailTenLoaiPhong"><c:out value="${lp.tenLoaiPhong}"/></div>
            </div>
            <div class="form-group">
                <label>Mô tả / Đặc điểm</label>
                <div class="form-control" style="background:var(--bg-input); min-height: 70px; white-space: pre-wrap;" id="detailMoTa"><c:out value="${lp.moTa}"/></div>
            </div>
        </div>
        <%-- Nhóm các nút xác nhận, lưu hoặc hủy. --%>
        <div class="modal-footer">
            <%-- Mở thông tin chi tiết của bản ghi. --%>
            <button type="button" class="btn btn-pink" onclick="closeModal('detailLoaiPhongModal')">Đóng</button>
        </div>
    </div>
</div>

<%-- Nạp mã xử lý tương tác cho màn hình. --%>
<script src="${pageContext.request.contextPath}/assets/js/cinema-mock.js?v=8"></script>
<%-- Khai báo các thao tác trên biểu mẫu và hộp thoại. --%>
<script>
    <%-- Chuẩn bị dữ liệu ban đầu và mở form tạo loại phòng. --%>
    function openAddLoaiPhong() {
        <%-- Tìm phần tử hiển thị khối thông báo lỗi. --%>
        const err = document.getElementById('addLoaiPhongError');
        <%-- Kiểm tra điều kiện về khối thông báo lỗi. --%>
        if (err) err.style.display = 'none';
        <%-- Xóa mã loại phòng trong hộp thoại. --%>
        document.getElementById('addMaLoaiPhong').value = '';
        <%-- Xóa tên loại phòng trong hộp thoại. --%>
        document.getElementById('addTenLoaiPhong').value = '';
        <%-- Xóa nội dung cho phần tử giao diện. --%>
        document.getElementById('addMoTa').value = '';
        <%-- Hiển thị hộp thoại bằng lớp trạng thái mở. --%>
        document.getElementById('addLoaiPhongModal').classList.add('open');
    }

    <%-- Điền thông tin loại phòng vào biểu mẫu sửa. --%>
    function openEditLoaiPhongFromBtn(btn) {
        <%-- Tìm phần tử hiển thị khối thông báo lỗi. --%>
        const err = document.getElementById('editLoaiPhongError');
        <%-- Kiểm tra điều kiện về khối thông báo lỗi. --%>
        if (err) err.style.display = 'none';
        <%-- Điền mã loại phòng trong hộp thoại. --%>
        document.getElementById('editMaLoaiPhong').value = btn.getAttribute('data-ma') || '';
        <%-- Điền tên loại phòng trong hộp thoại. --%>
        document.getElementById('editTenLoaiPhong').value = btn.getAttribute('data-ten') || '';
        <%-- Điền nội dung cho phần tử giao diện. --%>
        document.getElementById('editMoTa').value = btn.getAttribute('data-mota') || '';
        <%-- Hiển thị hộp thoại bằng lớp trạng thái mở. --%>
        document.getElementById('editLoaiPhongModal').classList.add('open');
    }

    <%-- Hiển thị thông tin của loại phòng đã chọn. --%>
    function openDetailLoaiPhongFromBtn(btn) {
        <%-- Điền mã loại phòng trong hộp thoại. --%>
        document.getElementById('detailMaLoaiPhong').textContent = btn.getAttribute('data-ma') || '';
        <%-- Điền tên loại phòng trong hộp thoại. --%>
        document.getElementById('detailTenLoaiPhong').textContent = btn.getAttribute('data-ten') || '';
        <%-- Điền nội dung cho phần tử giao diện. --%>
        document.getElementById('detailMoTa').textContent = btn.getAttribute('data-mota') || 'Chưa có mô tả';
        <%-- Hiển thị hộp thoại bằng lớp trạng thái mở. --%>
        document.getElementById('detailLoaiPhongModal').classList.add('open');
    }
</script>
</body>
</html>
