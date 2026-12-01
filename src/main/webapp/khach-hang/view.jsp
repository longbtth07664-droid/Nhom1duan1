<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <%-- Khai báo mã UTF-8 để hiển thị đúng tiếng Việt. --%>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lí khách hàng - Rạp Chiếu Phim CINEMAX</title>
    <!-- Nhúng file CSS giao diện chung của rạp phim CINEMAX -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/cinema-theme.css?v=8">
    <%-- Khai báo kiểu hiển thị riêng của trang. --%>
    <style>
        /* Định dạng hộp thoại popup nổi ở giữa màn hình */
        .modal-backdrop {
            <%-- Xác định cơ chế định vị phần tử. --%>
            position: fixed !important;
            <%-- Căn từ cạnh trên. --%>
            top: 0 !important; left: 0 !important; right: 0 !important; bottom: 0 !important;
            <%-- Đặt chiều rộng phần tử. --%>
            width: 100vw !important; height: 100vh !important;
            <%-- Đặt nền cho phần tử. --%>
            background: rgba(15, 23, 42, 0.55) !important;
            backdrop-filter: blur(4px) !important;
            <%-- Chọn cách sắp xếp hoặc hiển thị phần tử. --%>
            display: none !important;
            <%-- Căn các phần tử theo trục phụ. --%>
            align-items: center !important; justify-content: center !important;
            <%-- Xếp thứ tự hiển thị khi các lớp chồng nhau. --%>
            z-index: 9999 !important; padding: 20px !important;
        }
        .modal-backdrop.open { display: flex !important; }
        <%-- Định dạng lớp nền và khung của hộp thoại. --%>
        .modal-backdrop .modal-box {
            <%-- Đặt chiều rộng phần tử. --%>
            width: 100%; max-width: 480px;
            <%-- Đặt nền cho phần tử. --%>
            background: #ffffff; border-radius: 14px; padding: 22px;
            <%-- Tạo bóng để phân biệt lớp giao diện. --%>
            box-shadow: 0 20px 40px rgba(0,0,0,0.25);
        }
    </style>
</head>
<body>
<div class="app-shell">
    <!-- MENU BÊN TRÁI HỆ THỐNG (ĐỒNG BỘ ĐẦY ĐỦ 100% CHỨC NĂNG) -->
    <c:choose>
        <%-- Chọn menu điều hướng theo vai trò của người dùng. --%>
        <c:when test="${sessionScope.userRole == 'NhanVien' || sessionScope.userRole == 'Nhân viên'}">
            <%-- Nạp phần giao diện dùng chung vào trang. --%>
            <jsp:include page="/menunv.jsp" />
        </c:when>
        <%-- Hiển thị nhánh mặc định khi các điều kiện trên không khớp. --%>
        <c:otherwise>
            <%-- Nạp thanh điều hướng quản lý dùng chung. --%>
            <jsp:include page="/menuadmin.jsp" />
        </c:otherwise>
    </c:choose>

    <!-- NỘI DUNG CHÍNH CỦA TRANG -->
    <div class="main-wrapper">
        <!-- Thanh tiêu đề phía trên cùng -->
        <header class="topbar">
            <div class="topbar-left">
                <%-- Đóng hoặc mở thanh điều hướng trên màn hình nhỏ. --%>
                <button type="button" class="mobile-menu-btn" onclick="toggleSidebar()">☰</button>
                <div class="page-title-wrap">
                    <h2>Quản lí khách hàng</h2>
                </div>
            </div>
            <div class="topbar-right">
                <%-- [Ghi chú - Khánh]: Menu chính trỏ về Tổng quan /thong-ke --%>
                <a href="${pageContext.request.contextPath}/thong-ke" class="btn btn-ghost btn-sm">Menu chính</a>
            </div>
        </header>

        <!-- Khu vực hiển thị bảng dữ liệu khách hàng -->
        <main class="content-area">

            <!-- Thông báo trạng thái thao tác thành công -->
            <c:if test="${not empty successMsg}">
                <div style="background:#ecfdf5; border:1px solid #a7f3d0; color:#047857; padding:10px 16px; border-radius:6px; margin-bottom:14px; font-weight:500;">
                    ✓ <c:out value="${successMsg}"/>
                </div>
            </c:if>

            <!-- Thông báo trạng thái thao tác thất bại -->
            <c:if test="${not empty errorMsg}">
                <div style="background:#fef2f2; border:1px solid #fecaca; color:#dc2626; padding:10px 16px; border-radius:6px; margin-bottom:14px; font-weight:500;">
                    ✕ <c:out value="${errorMsg}"/>
                </div>
            </c:if>

            <!-- Khung card chứa danh sách khách hàng và thanh phân trang -->
            <div class="card">
                <div class="card-header">
                    <div>
                        <div class="card-title">Danh sách khách hàng</div>
                        <div class="card-subtitle">Hiển thị 5 khách hàng trên mỗi trang</div>
                    </div>
                    <div style="display:flex; align-items:center; gap:10px;">
                        <%-- Mở biểu mẫu thêm bản ghi mới. --%>
                        <button type="button" class="btn btn-pink" onclick="openAddKhachHang()">+ Thêm</button>
                        <span class="badge-pink">${totalItems} khách hàng</span>
                    </div>
                </div>

                <!-- Bảng dữ liệu chứa đầy đủ 5 cột thuộc tính trong CSDL -->
                <div class="table-wrap">
                    <%-- Hiển thị danh sách bản ghi theo từng cột. --%>
                    <table>
                        <%-- Khai báo tiêu đề các cột để đọc bảng dễ hơn. --%>
                        <thead>
                        <tr>
                            <th>STT</th>
                            <th>Mã KH</th>
                            <th>Họ tên</th>
                            <th>Số điện thoại</th>
                            <th>Giới tính</th>
                            <th>Điểm tích lũy</th>
                            <th>Hành động</th>
                        </tr>
                        </thead>
                        <%-- Chứa các dòng dữ liệu được dựng từ kết quả truy vấn. --%>
                        <tbody>
                        <%-- Duyệt danh sách khách hàng để dựng các mục giao diện. --%>
                        <c:forEach items="${listKhachHang}" var="item" varStatus="st">
                            <tr>
                                <td>${(currentPage - 1) * 5 + st.index + 1}</td>
                                <td><strong><c:out value="${item.maKH}"/></strong></td>
                                <td><c:out value="${item.hoTen}"/></td>
                                <td><c:out value="${item.sdt}"/></td>
                                <td><c:out value="${item.gioiTinh}"/></td>
                                <td><c:out value="${item.diemTichLuy}"/> điểm</td>
                                <td>
                                    <div class="action-group">
                                        <!-- Nút mở popup xem chi tiết -->
                                        <button type="button"
                                                class="btn btn-ghost btn-sm"
                                                data-ma="<c:out value='${item.maKH}'/>"
                                                data-ten="<c:out value='${item.hoTen}'/>"
                                                data-sdt="<c:out value='${item.sdt}'/>"
                                                data-gioitinh="<c:out value='${item.gioiTinh}'/>"
                                                data-diem="<c:out value='${item.diemTichLuy}'/>"
                                                onclick="openDetailKhachHangFromBtn(this)">Chi tiết</button>

                                        <!-- Nút mở popup chỉnh sửa -->
                                        <button type="button"
                                                class="btn btn-outline btn-sm"
                                                data-ma="<c:out value='${item.maKH}'/>"
                                                data-ten="<c:out value='${item.hoTen}'/>"
                                                data-sdt="<c:out value='${item.sdt}'/>"
                                                data-gioitinh="<c:out value='${item.gioiTinh}'/>"
                                                data-diem="<c:out value='${item.diemTichLuy}'/>"
                                                onclick="openEditKhachHangFromBtn(this)">Sửa</button>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                        <%-- Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng. --%>
                        <c:if test="${empty listKhachHang}">
                            <tr>
                                <td colspan="7" style="text-align: center; color: var(--text-muted); padding: 30px;">
                                    Chưa có khách hàng nào!
                                </td>
                            </tr>
                        </c:if>
                        </tbody>
                    </table>
                </div>

                <!-- Thanh phân trang 5 khách hàng trên một trang -->
                <div style="display: flex; justify-content: space-between; align-items: center; padding: 14px 20px; border-top: 1px solid var(--border-subtle, #e2e8f0); flex-wrap: wrap; gap: 10px;">
                    <div style="color: var(--text-secondary); font-size: 13px;">
                        Trang <strong>${currentPage}</strong> / <strong>${totalPages}</strong> (Tổng cộng: <strong>${totalItems}</strong> khách hàng)
                    </div>

                    <div style="display: flex; gap: 6px; align-items: center;">
                        <!-- Nút về trang đầu và trang trước -->
                        <c:if test="${currentPage > 1}">
                            <%-- Điều hướng đến trang dữ liệu được chọn. --%>
                            <a href="${pageContext.request.contextPath}/khach-hang/view?page=1" class="btn btn-ghost btn-sm">&laquo; Đầu</a>
                            <a href="${pageContext.request.contextPath}/khach-hang/view?page=${currentPage - 1}" class="btn btn-ghost btn-sm">&lsaquo; Trước</a>
                        </c:if>

                        <!-- Các số trang 1, 2, 3... -->
                        <c:forEach begin="1" end="${totalPages}" var="p">
                            <%-- Điều hướng đến trang dữ liệu được chọn. --%>
                            <a href="${pageContext.request.contextPath}/khach-hang/view?page=${p}"
                               class="btn btn-sm ${currentPage == p ? 'btn-pink' : 'btn-ghost'}"
                               style="min-width: 32px; justify-content: center; font-weight: ${currentPage == p ? '700' : '400'};">
                                ${p}
                            </a>
                        </c:forEach>

                        <!-- Nút sang trang sau và trang cuối -->
                        <c:if test="${currentPage < totalPages}">
                            <%-- Điều hướng đến trang dữ liệu được chọn. --%>
                            <a href="${pageContext.request.contextPath}/khach-hang/view?page=${currentPage + 1}" class="btn btn-ghost btn-sm">Sau &rsaquo;</a>
                            <a href="${pageContext.request.contextPath}/khach-hang/view?page=${totalPages}" class="btn btn-ghost btn-sm">Cuối &raquo;</a>
                        </c:if>
                    </div>
                </div>

            </div>
        </main>
    </div>
</div>

<!-- ==================== POP-UP 1: THÊM KHÁCH HÀNG ==================== -->
<div class="modal-backdrop ${openModal == 'add' ? 'open' : ''}" id="addKhachHangModal">
    <div class="modal-box">
        <%-- Hiển thị tiêu đề và nút đóng hộp thoại. --%>
        <div class="modal-header">
            <h3>Thêm khách hàng</h3>
            <%-- Đóng hộp thoại hoặc hủy thao tác đang làm. --%>
            <button type="button" class="modal-close" onclick="closeModalDialog('addKhachHangModal')">&times;</button>
        </div>

        <!-- Thông báo lỗi khi nhập dữ liệu không hợp lệ -->
        <c:if test="${openModal == 'add' and not empty error}">
            <div id="addKhachHangError" style="background:#fef2f2; color:#dc2626; border:1px solid #fecaca; padding:10px 14px; border-radius:6px; margin-bottom:12px; font-size:13px; font-weight:600;">
                <%-- Xuất nội dung dưới dạng văn bản HTML đã được thoát ký tự. --%>
                <c:out value="${error}"/>
            </div>
        </c:if>

        <%-- Gửi dữ liệu để thêm một bản ghi mới. --%>
        <form action="${pageContext.request.contextPath}/khach-hang/add" method="post">
            <div class="form-stack">
                <div class="form-group">
                    <%-- Gắn nhãn mã khách hàng với ô nhập tương ứng. --%>
                    <label for="addMaKH">Mã khách hàng<span class="required-star">*</span></label>
                    <%-- Tạo ô nhập mã khách hàng trong biểu mẫu. --%>
                    <input type="text" id="addMaKH" name="maKH" class="form-control"
                           value="${openModal == 'add' ? kh.maKH : ''}"
                           placeholder="VD: KH001" required>
                </div>
                <div class="form-group">
                    <%-- Gắn nhãn họ tên với ô nhập tương ứng. --%>
                    <label for="addHoTen">Họ tên<span class="required-star">*</span></label>
                    <%-- Tạo ô nhập họ tên trong biểu mẫu. --%>
                    <input type="text" id="addHoTen" name="hoTen" class="form-control"
                           value="${openModal == 'add' ? kh.hoTen : ''}"
                           placeholder="VD: Nguyễn Văn A" required>
                </div>
                <div class="form-group">
                    <%-- Gắn nhãn số điện thoại với ô nhập tương ứng. --%>
                    <label for="addSdt">Số điện thoại<span class="required-star">*</span></label>
                    <%-- Tạo ô nhập số điện thoại trong biểu mẫu. --%>
                    <input type="text" id="addSdt" name="sdt" class="form-control"
                           value="${openModal == 'add' ? kh.sdt : ''}"
                           placeholder="VD: 0901234567" required>
                </div>
                <div class="form-group">
                    <%-- Gắn nhãn giới tính với ô nhập tương ứng. --%>
                    <label for="addGioiTinh">Giới tính</label>
                    <%-- Cho phép chọn giới tính từ danh sách. --%>
                    <select id="addGioiTinh" name="gioiTinh" class="form-control">
                        <option value="Nam">Nam</option>
                        <option value="Nữ">Nữ</option>
                        <option value="Khác">Khác</option>
                    </select>
                </div>
                <div class="form-group">
                    <%-- Gắn nhãn điểm tích lũy với ô nhập tương ứng. --%>
                    <label for="addDiem">Điểm tích lũy</label>
                    <%-- Hiển thị điểm tích lũy ở chế độ chỉ đọc. --%>
                    <input type="text" id="addDiem" class="form-control" readonly style="background:var(--bg-input);"
                           value="0">
                </div>
            </div>
            <%-- Nhóm các nút xác nhận, lưu hoặc hủy. --%>
            <div class="modal-footer" style="display:flex; justify-content:flex-end; gap:8px; margin-top:16px;">
                <%-- Đóng hộp thoại hoặc hủy thao tác đang làm. --%>
                <button type="button" class="btn btn-ghost" onclick="closeModalDialog('addKhachHangModal')">Hủy</button>
                <%-- Mở biểu mẫu thêm bản ghi mới. --%>
                <button type="submit" class="btn btn-pink">Thêm</button>
            </div>
        </form>
    </div>
</div>

<!-- ==================== POP-UP 2: SỬA KHÁCH HÀNG ==================== -->
<div class="modal-backdrop ${openModal == 'update' ? 'open' : ''}" id="editKhachHangModal">
    <div class="modal-box">
        <%-- Hiển thị tiêu đề và nút đóng hộp thoại. --%>
        <div class="modal-header">
            <h3>Sửa thông tin khách hàng</h3>
            <%-- Đóng hộp thoại hoặc hủy thao tác đang làm. --%>
            <button type="button" class="modal-close" onclick="closeModalDialog('editKhachHangModal')">&times;</button>
        </div>

        <!-- Thông báo lỗi khi cập nhật dữ liệu không hợp lệ -->
        <c:if test="${openModal == 'update' and not empty error}">
            <div id="editKhachHangError" style="background:#fef2f2; color:#dc2626; border:1px solid #fecaca; padding:10px 14px; border-radius:6px; margin-bottom:12px; font-size:13px; font-weight:600;">
                <%-- Xuất nội dung dưới dạng văn bản HTML đã được thoát ký tự. --%>
                <c:out value="${error}"/>
            </div>
        </c:if>

        <%-- Gửi dữ liệu để cập nhật bản ghi đã chọn. --%>
        <form action="${pageContext.request.contextPath}/khach-hang/update" method="post">
            <div class="form-stack">
                <div class="form-group">
                    <%-- Gắn nhãn mã khách hàng với ô nhập tương ứng. --%>
                    <label for="editMaKH">Mã khách hàng</label>
                    <%-- Tạo ô nhập mã khách hàng trong biểu mẫu. --%>
                    <input type="text" id="editMaKH" name="maKH" class="form-control"
                           value="${openModal == 'update' ? kh.maKH : ''}" readonly
                           style="background: #f1f5f9; color: var(--text-secondary);">
                </div>
                <div class="form-group">
                    <%-- Gắn nhãn họ tên với ô nhập tương ứng. --%>
                    <label for="editHoTen">Họ tên<span class="required-star">*</span></label>
                    <%-- Tạo ô nhập họ tên trong biểu mẫu. --%>
                    <input type="text" id="editHoTen" name="hoTen" class="form-control"
                           value="${openModal == 'update' ? kh.hoTen : ''}" required>
                </div>
                <div class="form-group">
                    <%-- Gắn nhãn số điện thoại với ô nhập tương ứng. --%>
                    <label for="editSdt">Số điện thoại<span class="required-star">*</span></label>
                    <%-- Tạo ô nhập số điện thoại trong biểu mẫu. --%>
                    <input type="text" id="editSdt" name="sdt" class="form-control"
                           value="${openModal == 'update' ? kh.sdt : ''}" required>
                </div>
                <div class="form-group">
                    <%-- Gắn nhãn giới tính với ô nhập tương ứng. --%>
                    <label for="editGioiTinh">Giới tính</label>
                    <%-- Cho phép chọn giới tính từ danh sách. --%>
                    <select id="editGioiTinh" name="gioiTinh" class="form-control">
                        <option value="Nam">Nam</option>
                        <option value="Nữ">Nữ</option>
                        <option value="Khác">Khác</option>
                    </select>
                </div>
                <div class="form-group">
                    <%-- Gắn nhãn điểm tích lũy với ô nhập tương ứng. --%>
                    <label for="editDiem">Điểm tích lũy</label>
                    <%-- Hiển thị điểm tích lũy ở chế độ chỉ đọc. --%>
                    <input type="text" id="editDiem" class="form-control" readonly style="background:var(--bg-input);"
                           value="${openModal == 'update' ? kh.diemTichLuy : '0'}">
                </div>
            </div>
            <%-- Nhóm các nút xác nhận, lưu hoặc hủy. --%>
            <div class="modal-footer" style="display:flex; justify-content:flex-end; gap:8px; margin-top:16px;">
                <%-- Đóng hộp thoại hoặc hủy thao tác đang làm. --%>
                <button type="button" class="btn btn-ghost" onclick="closeModalDialog('editKhachHangModal')">Hủy</button>
                <%-- Gửi dữ liệu từ biểu mẫu này. --%>
                <button type="submit" class="btn btn-pink">Lưu cập nhật</button>
            </div>
        </form>
    </div>
</div>

<!-- ==================== POP-UP 3: CHI TIẾT KHÁCH HÀNG ==================== -->
<div class="modal-backdrop" id="detailKhachHangModal">
    <div class="modal-box">
        <%-- Hiển thị tiêu đề và nút đóng hộp thoại. --%>
        <div class="modal-header">
            <h3>Chi tiết khách hàng</h3>
            <%-- Mở thông tin chi tiết của bản ghi. --%>
            <button type="button" class="modal-close" onclick="closeModalDialog('detailKhachHangModal')">&times;</button>
        </div>
        <div class="form-stack">
            <div class="form-group">
                <label>Mã khách hàng</label>
                <div class="form-control" style="background:#f8fafc;" id="detailMaKH"></div>
            </div>
            <div class="form-group">
                <label>Họ tên</label>
                <div class="form-control" style="background:#f8fafc;" id="detailHoTen"></div>
            </div>
            <div class="form-group">
                <label>Số điện thoại</label>
                <div class="form-control" style="background:#f8fafc;" id="detailSdt"></div>
            </div>
            <div class="form-group">
                <label>Giới tính</label>
                <div class="form-control" style="background:#f8fafc;" id="detailGioiTinh"></div>
            </div>
            <div class="form-group">
                <label>Điểm tích lũy</label>
                <div class="form-control" style="background:#f8fafc;" id="detailDiem"></div>
            </div>
        </div>
        <%-- Nhóm các nút xác nhận, lưu hoặc hủy. --%>
        <div class="modal-footer" style="display:flex; justify-content:flex-end; margin-top:16px;">
            <%-- Mở thông tin chi tiết của bản ghi. --%>
            <button type="button" class="btn btn-pink" onclick="closeModalDialog('detailKhachHangModal')">Đóng</button>
        </div>
    </div>
</div>

<!-- Nhúng file JavaScript tương tác dùng chung của hệ thống -->
<script src="${pageContext.request.contextPath}/assets/js/cinema-mock.js?v=8"></script>
<%-- Khai báo các thao tác trên biểu mẫu và hộp thoại. --%>
<script>
    // Mở popup modal bằng cách thêm class open
    function openModalDialog(id) {
        <%-- Lấy tham chiếu đến phần tử cần cập nhật. --%>
        const m = document.getElementById(id);
        if (m) m.classList.add('open');
    }

    // Đóng popup modal bằng cách gỡ bỏ class open
    function closeModalDialog(id) {
        <%-- Lấy tham chiếu đến phần tử cần cập nhật. --%>
        const m = document.getElementById(id);
        if (m) m.classList.remove('open');
    }

    // Mở modal Thêm mới khách hàng và đặt lại các trường nhập về rỗng
    function openAddKhachHang() {
        <%-- Tìm phần tử hiển thị khối thông báo lỗi. --%>
        const err = document.getElementById('addKhachHangError');
        <%-- Kiểm tra điều kiện về khối thông báo lỗi. --%>
        if (err) err.style.display = 'none';
        <%-- Xóa mã khách hàng trong hộp thoại. --%>
        document.getElementById('addMaKH').value = '';
        <%-- Xóa họ tên trong hộp thoại. --%>
        document.getElementById('addHoTen').value = '';
        <%-- Xóa số điện thoại trong hộp thoại. --%>
        document.getElementById('addSdt').value = '';
        <%-- Điền giới tính trong hộp thoại. --%>
        document.getElementById('addGioiTinh').value = 'Nam';
        <%-- Điền điểm tích lũy trong hộp thoại. --%>
        document.getElementById('addDiem').value = '0';
        <%-- Gọi hàm để đổi trạng thái của hộp thoại. --%>
        openModalDialog('addKhachHangModal');
    }

    // Mở modal Sửa và điền thông tin khách hàng từ nút bấm
    function openEditKhachHangFromBtn(btn) {
        <%-- Tìm phần tử hiển thị khối thông báo lỗi. --%>
        const err = document.getElementById('editKhachHangError');
        <%-- Kiểm tra điều kiện về khối thông báo lỗi. --%>
        if (err) err.style.display = 'none';

        <%-- Điền mã khách hàng trong hộp thoại. --%>
        document.getElementById('editMaKH').value = btn.getAttribute('data-ma') || '';
        <%-- Điền họ tên trong hộp thoại. --%>
        document.getElementById('editHoTen').value = btn.getAttribute('data-ten') || '';
        <%-- Điền số điện thoại trong hộp thoại. --%>
        document.getElementById('editSdt').value = btn.getAttribute('data-sdt') || '';
        <%-- Điền giới tính trong hộp thoại. --%>
        document.getElementById('editGioiTinh').value = btn.getAttribute('data-gioitinh') || 'Nam';
        <%-- Điền điểm tích lũy trong hộp thoại. --%>
        document.getElementById('editDiem').value = btn.getAttribute('data-diem') || '0';

        <%-- Gọi hàm để đổi trạng thái của hộp thoại. --%>
        openModalDialog('editKhachHangModal');
    }

    // Mở modal Chi tiết và hiển thị thông tin khách hàng
    function openDetailKhachHangFromBtn(btn) {
        <%-- Điền mã khách hàng trong hộp thoại. --%>
        document.getElementById('detailMaKH').innerText = btn.getAttribute('data-ma') || '';
        <%-- Điền họ tên trong hộp thoại. --%>
        document.getElementById('detailHoTen').innerText = btn.getAttribute('data-ten') || '';
        <%-- Điền số điện thoại trong hộp thoại. --%>
        document.getElementById('detailSdt').innerText = btn.getAttribute('data-sdt') || '';
        <%-- Điền giới tính trong hộp thoại. --%>
        document.getElementById('detailGioiTinh').innerText = btn.getAttribute('data-gioitinh') || '';
        <%-- Điền điểm tích lũy trong hộp thoại. --%>
        document.getElementById('detailDiem').innerText = (btn.getAttribute('data-diem') || '0') + ' điểm';

        <%-- Gọi hàm để đổi trạng thái của hộp thoại. --%>
        openModalDialog('detailKhachHangModal');
    }

    // Tự động đóng popup khi click ra ngoài vùng nền mờ
    window.addEventListener('click', function(e) {
        if (e.target.classList.contains('modal-backdrop') && e.target.classList.contains('open')) {
            e.target.classList.remove('open');
        }
    });

    // Tự động đóng popup khi người dùng nhấn phím Esc
    window.addEventListener('keydown', function(e) {
        if (e.key === 'Escape') {
            document.querySelectorAll('.modal-backdrop.open').forEach(function(m) {
                m.classList.remove('open');
            });
        }
    });
</script>
</body>
</html>
