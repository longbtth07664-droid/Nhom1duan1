<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <%-- Khai báo mã UTF-8 để hiển thị đúng tiếng Việt. --%>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lí phòng chiếu - Rạp Chiếu Phim CINEMAX</title>
    <%-- Nạp bộ kiểu giao diện chung của CINEMAX. --%>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/cinema-theme.css?v=7">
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

    <!-- NỘI DUNG QUẢN LÍ PHÒNG CHIẾU -->
    <div class="main-wrapper">
        <%-- Nhóm tiêu đề và các thao tác chính của màn hình. --%>
        <header class="topbar">
            <div class="topbar-left">
                <%-- Đóng hoặc mở thanh điều hướng trên màn hình nhỏ. --%>
                <button type="button" class="mobile-menu-btn" onclick="toggleSidebar()">☰</button>
                <div class="page-title-wrap">
                    <h2>Quản lí phòng chiếu</h2>
                </div>
            </div>
            <div class="topbar-right">
                <%-- [Ghi chú - Khánh]: Menu chính trỏ về Tổng quan /thong-ke --%>
                <a href="${pageContext.request.contextPath}/thong-ke" class="btn btn-ghost btn-sm">Menu chính</a>
            </div>
        </header>

        <%-- Đánh dấu vùng nội dung chính của trang. --%>
        <main class="content-area">
            <div class="card">
                <div class="card-header">
                    <div>
                        <div class="card-title">Danh sách phòng chiếu</div>
                        <div class="card-subtitle">Hiển thị 5 phòng chiếu trên mỗi trang</div>
                    </div>
                    <div style="display:flex; align-items:center; gap:10px;">
                        <button type="button" class="btn btn-outline" onclick="openModal('loaiPhongModal')">Quản lý loại phòng</button>
                        <%-- Mở biểu mẫu thêm bản ghi mới. --%>
                        <button type="button" class="btn btn-pink" onclick="openAddPhongChieu()">+ Thêm</button>
                        <span class="badge-pink">${totalItems} phòng chiếu</span>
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
                            <th>Định dạng hỗ trợ</th>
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
                                <td><strong><c:out value="${item.maPhong}"/></strong></td>
                                <td><c:out value="${item.tenPhong}"/></td>
                                <td><c:out value="${loaiPhongTheoMa[item.maLoaiPhongHienThi].tenLoaiPhong}" default="${item.maLoaiPhongHienThi}"/></td>
                                <td>
                                    <%-- Chọn một nhánh giao diện dựa trên dữ liệu. --%>
                                    <c:choose>
                                        <%-- Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng. --%>
                                        <c:when test="${not empty mapDinhDang[item.maPhong]}">
                                            <%-- Duyệt định dạng hỗ trợ theo từng phòng để dựng các mục giao diện. --%>
                                            <c:forEach items="${mapDinhDang[item.maPhong]}" var="dd">
                                                <span style="display:inline-block; background:#FCE7F3; color:#DB2777; font-size:11px; font-weight:700; padding:2px 8px; border-radius:99px; margin:2px 2px 2px 0;">
                                                    <%-- Xuất nội dung dưới dạng văn bản HTML đã được thoát ký tự. --%>
                                                    <c:out value="${dd.tenDinhDang}"/>
                                                </span>
                                            </c:forEach>
                                        </c:when>
                                        <%-- Hiển thị nhánh mặc định khi các điều kiện trên không khớp. --%>
                                        <c:otherwise>
                                            <span style="color:var(--text-muted); font-size:12px;">Chưa gán</span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td><c:out value="${item.sucChua}"/> ghế</td>
                                <td>
                                    <div class="action-group">
                                        <a href="${pageContext.request.contextPath}/ghe?maPhong=<c:out value='${item.maPhong}'/>"
                                           class="btn btn-pink btn-sm"
                                           style="text-decoration:none;"
                                           title="Xem và quản lý sơ đồ ghế phòng này">Ghế</a>
                                        <button type="button"
                                                class="btn btn-ghost btn-sm"
                                                data-ma="<c:out value='${item.maPhong}'/>"
                                                data-ten="<c:out value='${item.tenPhong}'/>"
                                                data-loai="<c:out value='${loaiPhongTheoMa[item.maLoaiPhongHienThi].tenLoaiPhong}' default='${item.maLoaiPhongHienThi}'/>"
                                                data-succhua="<c:out value='${item.sucChua}'/>"
                                                onclick="openDetailPhongChieuFromBtn(this)">Chi tiết</button>
                                        <button type="button"
                                                class="btn btn-outline btn-sm"
                                                data-ma="<c:out value='${item.maPhong}'/>"
                                                data-ten="<c:out value='${item.tenPhong}'/>"
                                                data-loai="<c:out value='${loaiPhongTheoMa[item.maLoaiPhongHienThi].maLoaiPhong}' default='${item.maLoaiPhongHienThi}'/>"
                                                data-succhua="<c:out value='${item.sucChua}'/>"
                                                data-minseats="${mapSeatCount[item.maPhong] != null ? mapSeatCount[item.maPhong] : 0}"
                                                onclick="openEditPhongChieuFromBtn(this)">Sửa</button>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                        <%-- Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng. --%>
                        <c:if test="${empty listPhongChieu}">
                            <tr>
                                <td colspan="7" style="text-align: center; color: var(--text-muted); padding: 30px;">
                                    Chưa có phòng chiếu nào!
                                </td>
                            </tr>
                        </c:if>
                        </tbody>
                    </table>
                </div>

                <!-- THANH PHÂN TRANG (5 PHÒNG / 1 TRANG) -->
                <div style="display: flex; justify-content: space-between; align-items: center; padding: 14px 20px; border-top: 1px solid var(--border-subtle); flex-wrap: wrap; gap: 10px;">
                    <div style="color: var(--text-secondary); font-size: 13px;">
                        Trang <strong>${currentPage}</strong> / <strong>${totalPages}</strong> (Tổng cộng: <strong>${totalItems}</strong> phòng chiếu)
                    </div>

                    <div style="display: flex; gap: 6px; align-items: center;">
                        <%-- Nút về trang đầu và trang trước --%>
                        <c:if test="${currentPage > 1}">
                            <%-- Điều hướng đến trang dữ liệu được chọn. --%>
                            <a href="${pageContext.request.contextPath}/phong-chieu/view?page=1" class="btn btn-ghost btn-sm">&laquo; Đầu</a>
                            <a href="${pageContext.request.contextPath}/phong-chieu/view?page=${currentPage - 1}" class="btn btn-ghost btn-sm">&lsaquo; Trước</a>
                        </c:if>

                        <%-- Các số trang 1, 2, 3... --%>
                        <c:forEach begin="1" end="${totalPages}" var="p">
                            <%-- Điều hướng đến trang dữ liệu được chọn. --%>
                            <a href="${pageContext.request.contextPath}/phong-chieu/view?page=${p}"
                               class="btn btn-sm ${currentPage == p ? 'btn-pink' : 'btn-ghost'}"
                               style="min-width: 32px; justify-content: center; font-weight: ${currentPage == p ? '700' : '400'};">
                                ${p}
                            </a>
                        </c:forEach>

                        <%-- Nút sang trang sau và trang cuối --%>
                        <c:if test="${currentPage < totalPages}">
                            <%-- Điều hướng đến trang dữ liệu được chọn. --%>
                            <a href="${pageContext.request.contextPath}/phong-chieu/view?page=${currentPage + 1}" class="btn btn-ghost btn-sm">Sau &rsaquo;</a>
                            <a href="${pageContext.request.contextPath}/phong-chieu/view?page=${totalPages}" class="btn btn-ghost btn-sm">Cuối &raquo;</a>
                        </c:if>
                    </div>
                </div>

            </div>
        </main>
    </div>
</div>

<!-- POP-UP THÊM PHÒNG CHIẾU -->
<div class="modal-backdrop ${openModal == 'add' ? 'open' : ''}" id="addPhongChieuModal">
    <div class="modal-box">
        <%-- Hiển thị tiêu đề và nút đóng hộp thoại. --%>
        <div class="modal-header">
            <h3>Thêm phòng chiếu</h3>
            <%-- Đóng hộp thoại hoặc hủy thao tác đang làm. --%>
            <button type="button" class="modal-close" onclick="closeModal('addPhongChieuModal')">&times;</button>
        </div>

        <%-- Mở đúng hộp thoại khi máy chủ trả dữ liệu hoặc lỗi. --%>
        <c:if test="${openModal == 'add' and not empty error}">
            <%-- Hiển thị phản hồi kiểm tra hoặc lưu dữ liệu. --%>
            <div class="alert-error" id="addPhongChieuError"><c:out value="${error}"/></div>
        </c:if>

        <%-- Gửi dữ liệu để thêm một bản ghi mới. --%>
        <form action="${pageContext.request.contextPath}/phong-chieu/add" method="post">
            <div class="form-stack">
                <div class="form-group">
                    <%-- Gắn nhãn mã phòng với ô nhập tương ứng. --%>
                    <label for="addMaPhong">Mã phòng</label>
                    <%-- Tạo ô nhập mã phòng trong biểu mẫu. --%>
                    <input type="text" id="addMaPhong" name="maPhong" class="form-control"
                           value="Tự động khi lưu" readonly style="background:var(--bg-input); cursor:not-allowed;">
                </div>
                <div class="form-group">
                    <%-- Gắn nhãn tên phòng với ô nhập tương ứng. --%>
                    <label for="addTenPhong">Tên phòng<span class="required-star">*</span></label>
                    <%-- Tạo ô nhập tên phòng trong biểu mẫu. --%>
                    <input type="text" id="addTenPhong" name="tenPhong" class="form-control"
                           value="${openModal == 'add' ? pc.tenPhong : ''}"
                           placeholder="VD: Phòng 11 - Tiêu Chuẩn">
                </div>
                <div class="form-group">
                    <%-- Gắn nhãn loại phòng với ô nhập tương ứng. --%>
                    <label for="addLoaiPhong">Loại phòng chiếu<span class="required-star">*</span></label>
                    <%-- Cho phép chọn loại phòng từ danh sách. --%>
                    <select id="addLoaiPhong" name="loaiPhong" class="form-control" required>
                        <option value="">-- Chọn loại phòng chiếu --</option>
                        <%-- Duyệt danh mục loại phòng để dựng các mục giao diện. --%>
                        <c:forEach items="${listLoaiPhong}" var="lp">
                            <option value="<c:out value='${lp.maLoaiPhong}'/>" ${openModal == 'add' && loaiPhongTheoMa[pc.maLoaiPhongHienThi].maLoaiPhong == lp.maLoaiPhong ? 'selected' : ''}>
                                <%-- Xuất nội dung dưới dạng văn bản HTML đã được thoát ký tự. --%>
                                <c:out value="${lp.tenLoaiPhong}"/>
                            </option>
                        </c:forEach>
                    </select>
                </div>
                <div class="form-group">
                    <%-- Gắn nhãn sức chứa với ô nhập tương ứng. --%>
                    <label for="addSucChua">Sức chứa<span class="required-star">*</span></label>
                    <%-- Tạo ô nhập sức chứa trong biểu mẫu. --%>
                    <input type="number" id="addSucChua" name="sucChua" class="form-control" min="1"
                           value="${openModal == 'add' ? pc.sucChua : ''}"
                           placeholder="VD: 120">
                </div>
                <div style="font-size:12px; color:var(--text-secondary);">
                    (<span class="required-star">*</span>) Trường bắt buộc nhập
                </div>
            </div>
            <%-- Nhóm các nút xác nhận, lưu hoặc hủy. --%>
            <div class="modal-footer">
                <%-- Đóng hộp thoại hoặc hủy thao tác đang làm. --%>
                <button type="button" class="btn btn-ghost" onclick="closeModal('addPhongChieuModal')">Hủy</button>
                <%-- Mở biểu mẫu thêm bản ghi mới. --%>
                <button type="submit" class="btn btn-pink">Thêm</button>
            </div>
        </form>
    </div>
</div>

<!-- POP-UP SỬA PHÒNG CHIẾU -->
<div class="modal-backdrop ${openModal == 'update' ? 'open' : ''}" id="editPhongChieuModal">
    <div class="modal-box">
        <%-- Hiển thị tiêu đề và nút đóng hộp thoại. --%>
        <div class="modal-header">
            <h3>Sửa phòng chiếu</h3>
            <%-- Đóng hộp thoại hoặc hủy thao tác đang làm. --%>
            <button type="button" class="modal-close" onclick="closeModal('editPhongChieuModal')">&times;</button>
        </div>

        <%-- Mở đúng hộp thoại khi máy chủ trả dữ liệu hoặc lỗi. --%>
        <c:if test="${openModal == 'update' and not empty error}">
            <%-- Hiển thị phản hồi kiểm tra hoặc lưu dữ liệu. --%>
            <div class="alert-error" id="editPhongChieuError"><c:out value="${error}"/></div>
        </c:if>

        <%-- Gửi dữ liệu để cập nhật bản ghi đã chọn. --%>
        <form action="${pageContext.request.contextPath}/phong-chieu/update" method="post" onsubmit="return validateEditPhongChieu();">
            <div class="form-stack">
                <div class="form-group">
                    <%-- Gắn nhãn mã phòng với ô nhập tương ứng. --%>
                    <label for="editMaPhong">Mã phòng<span class="required-star">*</span></label>
                    <%-- Tạo ô nhập mã phòng trong biểu mẫu. --%>
                    <input type="text" id="editMaPhong" name="maPhong" class="form-control"
                           value="${openModal == 'update' ? pc.maPhong : ''}" readonly>
                </div>
                <div class="form-group">
                    <%-- Gắn nhãn tên phòng với ô nhập tương ứng. --%>
                    <label for="editTenPhong">Tên phòng<span class="required-star">*</span></label>
                    <%-- Tạo ô nhập tên phòng trong biểu mẫu. --%>
                    <input type="text" id="editTenPhong" name="tenPhong" class="form-control"
                           value="${openModal == 'update' ? pc.tenPhong : ''}">
                </div>
                <div class="form-group">
                    <%-- Gắn nhãn loại phòng với ô nhập tương ứng. --%>
                    <label for="editLoaiPhong">Loại phòng chiếu<span class="required-star">*</span></label>
                    <%-- Cho phép chọn loại phòng từ danh sách. --%>
                    <select id="editLoaiPhong" name="loaiPhong" class="form-control" required>
                        <option value="">-- Chọn loại phòng chiếu --</option>
                        <%-- Duyệt danh mục loại phòng để dựng các mục giao diện. --%>
                        <c:forEach items="${listLoaiPhong}" var="lp">
                            <option value="<c:out value='${lp.maLoaiPhong}'/>" ${openModal == 'update' && loaiPhongTheoMa[pc.maLoaiPhongHienThi].maLoaiPhong == lp.maLoaiPhong ? 'selected' : ''}>
                                <%-- Xuất nội dung dưới dạng văn bản HTML đã được thoát ký tự. --%>
                                <c:out value="${lp.tenLoaiPhong}"/>
                            </option>
                        </c:forEach>
                    </select>
                </div>
                <div class="form-group">
                    <%-- Gắn nhãn sức chứa với ô nhập tương ứng. --%>
                    <label for="editSucChua">Sức chứa<span class="required-star">*</span></label>
                    <%-- Tạo ô nhập sức chứa trong biểu mẫu. --%>
                    <input type="number" id="editSucChua" name="sucChua" class="form-control" min="1"
                           value="${openModal == 'update' ? pc.sucChua : ''}">
                    <small id="editSucChuaHint" style="display:none; color:var(--text-secondary); font-size:12px; margin-top:4px;"></small>
                </div>
                <div style="font-size:12px; color:var(--text-secondary);">
                    (<span class="required-star">*</span>) Trường bắt buộc nhập
                </div>
            </div>
            <%-- Nhóm các nút xác nhận, lưu hoặc hủy. --%>
            <div class="modal-footer">
                <%-- Đóng hộp thoại hoặc hủy thao tác đang làm. --%>
                <button type="button" class="btn btn-ghost" onclick="closeModal('editPhongChieuModal')">Hủy</button>
                <%-- Gửi dữ liệu từ biểu mẫu này. --%>
                <button type="submit" class="btn btn-pink">Lưu cập nhật</button>
            </div>
        </form>
    </div>
</div>

<!-- POP-UP CHI TIẾT PHÒNG CHIẾU -->
<div class="modal-backdrop ${openModal == 'detail' ? 'open' : ''}" id="detailPhongChieuModal">
    <div class="modal-box">
        <%-- Hiển thị tiêu đề và nút đóng hộp thoại. --%>
        <div class="modal-header">
            <h3>Chi tiết phòng chiếu</h3>
            <%-- Mở thông tin chi tiết của bản ghi. --%>
            <button type="button" class="modal-close" onclick="closeModal('detailPhongChieuModal')">&times;</button>
        </div>
        <div class="form-stack">
            <div class="form-group">
                <label>Mã phòng</label>
                <div class="form-control" style="background:var(--bg-input);" id="detailMaPhong"><c:out value="${pc.maPhong}"/></div>
            </div>
            <div class="form-group">
                <label>Tên phòng</label>
                <div class="form-control" style="background:var(--bg-input);" id="detailTenPhong"><c:out value="${pc.tenPhong}"/></div>
            </div>
            <div class="form-group">
                <label>Loại phòng chiếu</label>
                <div class="form-control" style="background:var(--bg-input);" id="detailLoaiPhong"><c:out value="${loaiPhongTheoMa[pc.maLoaiPhongHienThi].tenLoaiPhong}" default="${pc.maLoaiPhongHienThi}"/></div>
            </div>
            <div class="form-group">
                <label>Sức chứa</label>
                <div class="form-control" style="background:var(--bg-input);" id="detailSucChua"><c:out value="${pc.sucChua}"/></div>
            </div>
        </div>
        <%-- Nhóm các nút xác nhận, lưu hoặc hủy. --%>
        <div class="modal-footer">
            <%-- Mở thông tin chi tiết của bản ghi. --%>
            <button type="button" class="btn btn-pink" onclick="closeModal('detailPhongChieuModal')">Đóng</button>
        </div>
    </div>
</div>

<!-- POP-UP QUẢN LÝ LOẠI PHÒNG (DANH SÁCH, THÊM, SỬA, XÓA) -->
<div class="modal-backdrop ${param.openModal == 'loaiPhong' ? 'open' : ''}" id="loaiPhongModal">
    <div class="modal-box" style="max-width: 680px; width: 95%;">
        <%-- Hiển thị tiêu đề và nút đóng hộp thoại. --%>
        <div class="modal-header">
            <h3>Quản lý loại phòng chiếu</h3>
            <%-- Đóng hộp thoại hoặc hủy thao tác đang làm. --%>
            <button type="button" class="modal-close" onclick="closeModal('loaiPhongModal')">&times;</button>
        </div>

        <!-- THÔNG BÁO KẾT QUẢ THAO TÁC TRONG MODAL -->
        <c:if test="${param.lpMsg == 'add_ok'}">
            <div class="alert-success" style="padding: 10px 14px; margin-bottom: 12px; font-size: 13px; background: #ecfdf5; color: #065f46; border: 1px solid #a7f3d0; border-radius: var(--radius-sm); font-weight: 500;">
                ✓ Thêm loại phòng thành công!
            </div>
        </c:if>
        <%-- Chỉ hiện thông báo tương ứng với kết quả quản lý loại phòng. --%>
        <c:if test="${param.lpMsg == 'update_ok'}">
            <div class="alert-success" style="padding: 10px 14px; margin-bottom: 12px; font-size: 13px; background: #ecfdf5; color: #065f46; border: 1px solid #a7f3d0; border-radius: var(--radius-sm); font-weight: 500;">
                ✓ Cập nhật loại phòng thành công!
            </div>
        </c:if>
        <%-- Chỉ hiện thông báo tương ứng với kết quả quản lý loại phòng. --%>
        <c:if test="${param.lpMsg == 'delete_ok'}">
            <div class="alert-success" style="padding: 10px 14px; margin-bottom: 12px; font-size: 13px; background: #ecfdf5; color: #065f46; border: 1px solid #a7f3d0; border-radius: var(--radius-sm); font-weight: 500;">
                ✓ Xóa loại phòng thành công!
            </div>
        </c:if>
        <%-- Chỉ hiện thông báo tương ứng với kết quả quản lý loại phòng. --%>
        <c:if test="${param.lpMsg == 'in_use'}">
            <%-- Hiển thị phản hồi kiểm tra hoặc lưu dữ liệu. --%>
            <div class="alert-error" style="padding: 10px 14px; margin-bottom: 12px; font-size: 13px;">
                ✕ Không thể xóa vì loại phòng này đang được sử dụng bởi phòng chiếu!
            </div>
        </c:if>
        <%-- Chỉ hiện thông báo tương ứng với kết quả quản lý loại phòng. --%>
        <c:if test="${param.lpMsg == 'duplicate'}">
            <%-- Hiển thị phản hồi kiểm tra hoặc lưu dữ liệu. --%>
            <div class="alert-error" style="padding: 10px 14px; margin-bottom: 12px; font-size: 13px;">
                ✕ Mã loại phòng đã tồn tại!
            </div>
        </c:if>
        <%-- Chỉ hiện thông báo tương ứng với kết quả quản lý loại phòng. --%>
        <c:if test="${param.lpMsg == 'empty'}">
            <%-- Hiển thị phản hồi kiểm tra hoặc lưu dữ liệu. --%>
            <div class="alert-error" style="padding: 10px 14px; margin-bottom: 12px; font-size: 13px;">
                ✕ Vui lòng nhập đầy đủ Mã loại phòng và Tên loại phòng!
            </div>
        </c:if>
        <%-- Chỉ hiện thông báo tương ứng với kết quả quản lý loại phòng. --%>
        <c:if test="${param.lpMsg == 'invalid_format'}">
            <%-- Hiển thị phản hồi kiểm tra hoặc lưu dữ liệu. --%>
            <div class="alert-error" style="padding: 10px 14px; margin-bottom: 12px; font-size: 13px;">
                Chọn ít nhất một định dạng phù hợp với công nghệ của loại phòng.
            </div>
        </c:if>
        <%-- Chỉ hiện thông báo tương ứng với kết quả quản lý loại phòng. --%>
        <c:if test="${param.lpMsg == 'error'}">
            <%-- Hiển thị phản hồi kiểm tra hoặc lưu dữ liệu. --%>
            <div class="alert-error" style="padding: 10px 14px; margin-bottom: 12px; font-size: 13px;">
                ✕ Có lỗi xảy ra trong quá trình xử lý! Vui lòng thử lại.
            </div>
        </c:if>

        <!-- FORM THÊM / CẬP NHẬT LOẠI PHÒNG -->
        <div style="background: var(--bg-input); padding: 14px 16px; border-radius: var(--radius-sm); margin-bottom: 16px; border: 1px solid var(--border-subtle);">
            <div id="lpFormTitle" style="font-weight: 600; font-size: 13px; margin-bottom: 10px; color: var(--text-primary);">
                + Thêm loại phòng mới
            </div>
            <%-- Gửi biểu mẫu theo phương thức POST tới servlet xử lý. --%>
            <form id="loaiPhongForm" action="${pageContext.request.contextPath}/phong-chieu/loai-phong-add" method="post" style="display: flex; gap: 10px; align-items: flex-end; flex-wrap: wrap;">
                <div style="flex: 1; min-width: 130px;">
                    <%-- Gắn nhãn mã loại phòng với ô nhập tương ứng. --%>
                    <label for="lpMaLoai" style="display:block; font-size: 12px; margin-bottom: 4px; font-weight: 500;">Mã loại phòng<span class="required-star">*</span></label>
                    <%-- Tạo ô nhập mã loại phòng trong biểu mẫu. --%>
                    <input type="text" id="lpMaLoai" name="maLoaiPhong" class="form-control" placeholder="VD: 2D, IMAX..." required style="height: 38px;">
                </div>
                <div style="flex: 2; min-width: 200px;">
                    <%-- Gắn nhãn tên loại phòng với ô nhập tương ứng. --%>
                    <label for="lpTenLoai" style="display:block; font-size: 12px; margin-bottom: 4px; font-weight: 500;">Tên loại phòng<span class="required-star">*</span></label>
                    <%-- Tạo ô nhập tên loại phòng trong biểu mẫu. --%>
                    <input type="text" id="lpTenLoai" name="tenLoaiPhong" class="form-control" placeholder="VD: Phòng chiếu IMAX Laser" required style="height: 38px;">
                </div>
                <%-- Nhóm các trường có cùng mục đích trong biểu mẫu. --%>
                <fieldset style="flex: 1 0 100%; min-width: 0; border: 0; padding: 0; margin: 0;">
                    <legend style="font-size: 12px; font-weight: 500; margin-bottom: 6px;">
                        Định dạng hỗ trợ<span class="required-star">*</span>
                    </legend>
                    <div style="display: flex; flex-wrap: wrap; gap: 8px 14px;">
                        <%-- Duyệt danh mục định dạng chiếu để dựng các mục giao diện. --%>
                        <c:forEach items="${listDinhDang}" var="dd">
                            <label style="display: inline-flex; align-items: center; gap: 5px;">
                                <%-- Tạo ô nhập danh sách mã định dạng trong biểu mẫu. --%>
                                <input type="checkbox" name="dinhDangIds" value="${dd.maDinhDang}">
                                <%-- Xuất nội dung dưới dạng văn bản HTML đã được thoát ký tự. --%>
                                <c:out value="${dd.tenDinhDang}"/>
                            </label>
                        </c:forEach>
                        <%-- Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng. --%>
                        <c:if test="${empty listDinhDang}">Chưa có định dạng trong danh mục.</c:if>
                    </div>
                </fieldset>
                <div style="display: flex; gap: 6px;">
                    <%-- Mở biểu mẫu thêm bản ghi mới. --%>
                    <button type="submit" id="lpBtnSubmit" class="btn btn-pink" style="height: 38px;">Thêm</button>
                    <%-- Đóng hộp thoại hoặc hủy thao tác đang làm. --%>
                    <button type="button" id="lpBtnCancel" class="btn btn-ghost" style="height: 38px; display: none;" onclick="cancelEditLoaiPhong()">Hủy</button>
                </div>
            </form>
        </div>

        <!-- DANH SÁCH BẢNG LOẠI PHÒNG -->
        <div class="table-wrap" style="max-height: 260px; overflow-y: auto; border: 1px solid var(--border-subtle); border-radius: var(--radius-sm);">
            <%-- Hiển thị danh sách bản ghi theo từng cột. --%>
            <table>
                <%-- Khai báo tiêu đề các cột để đọc bảng dễ hơn. --%>
                <thead>
                <tr>
                    <th style="width: 50px;">STT</th>
                    <th style="width: 140px;">Mã loại phòng</th>
                    <th>Tên loại phòng</th>
                    <th>Định dạng hỗ trợ</th>
                    <th style="width: 140px; text-align: center;">Hành động</th>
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
                        <td>
                            <%-- Duyệt định dạng theo loại phòng để dựng các mục giao diện. --%>
                            <c:forEach items="${dinhDangTheoLoai[item.maLoaiPhong]}" var="dd" varStatus="st">
                                <%-- Kiểm tra vị trí để hiển thị đúng dấu phân cách hoặc điều hướng. --%>
                                <c:if test="${not st.first}">, </c:if><c:out value="${dd.tenDinhDang}"/>
                            </c:forEach>
                            <%-- Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng. --%>
                            <c:if test="${empty dinhDangTheoLoai[item.maLoaiPhong]}">Chưa có định dạng phù hợp</c:if>
                        </td>
                        <td style="text-align: center;">
                            <div class="action-group" style="justify-content: center; gap: 4px;">
                                <button type="button"
                                        class="btn btn-outline btn-sm"
                                        data-ma="<c:out value='${item.maLoaiPhong}'/>"
                                        data-ten="<c:out value='${item.tenLoaiPhong}'/>"
                                        data-formats="<c:forEach items='${dinhDangTheoLoai[item.maLoaiPhong]}' var='dd' varStatus='formatStatus'>${formatStatus.first ? '' : ','}${dd.maDinhDang}</c:forEach>"
                                        onclick="startEditLoaiPhong(this)">Sửa</button>
                                <a href="${pageContext.request.contextPath}/phong-chieu/loai-phong-delete?id=${item.maLoaiPhong}"
                                   class="btn btn-sm"
                                   style="background: #fff1f2; color: #e11d48; border: 1px solid #fda4af;"
                                   onclick="return confirm('Bạn có chắc chắn muốn xóa loại phòng [${item.maLoaiPhong} - ${item.tenLoaiPhong}] không?');">Xóa</a>
                            </div>
                        </td>
                    </tr>
                </c:forEach>
                <%-- Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng. --%>
                <c:if test="${empty listLoaiPhong}">
                    <tr>
                        <td colspan="5" style="text-align: center; color: var(--text-muted); padding: 25px;">
                            Chưa có loại phòng nào!
                        </td>
                    </tr>
                </c:if>
                </tbody>
            </table>
        </div>

        <%-- Nhóm các nút xác nhận, lưu hoặc hủy. --%>
        <div class="modal-footer" style="margin-top: 16px;">
            <%-- Đóng hộp thoại hoặc hủy thao tác đang làm. --%>
            <button type="button" class="btn btn-pink" onclick="closeModal('loaiPhongModal')">Đóng</button>
        </div>
    </div>
</div>

<%-- Nạp mã xử lý tương tác cho màn hình. --%>
<script src="${pageContext.request.contextPath}/assets/js/cinema-mock.js?v=5"></script>
<%-- Khai báo các thao tác trên biểu mẫu và hộp thoại. --%>
<script>
    // Mở popup thêm mới phòng chiếu và reset trắng form nhập liệu
    function openAddPhongChieu() {
        <%-- Tìm phần tử hiển thị khối thông báo lỗi. --%>
        const err = document.getElementById('addPhongChieuError');
        <%-- Kiểm tra điều kiện về khối thông báo lỗi. --%>
        if (err) err.style.display = 'none';
        <%-- Điền mã phòng trong hộp thoại. --%>
        document.getElementById('addMaPhong').value = 'Tự động khi lưu';
        <%-- Xóa tên phòng trong hộp thoại. --%>
        document.getElementById('addTenPhong').value = '';
        <%-- Xóa loại phòng trong hộp thoại. --%>
        document.getElementById('addLoaiPhong').value = '';
        <%-- Xóa sức chứa trong hộp thoại. --%>
        document.getElementById('addSucChua').value = '';
        <%-- Hiển thị hộp thoại bằng lớp trạng thái mở. --%>
        document.getElementById('addPhongChieuModal').classList.add('open');
    }

    <%-- Chặn lưu sức chứa thấp hơn số chỗ hiện có. --%>
    function validateEditPhongChieu() {
        <%-- Tìm phần tử hiển thị sức chứa. --%>
        const sucChuaInput = document.getElementById('editSucChua');
        <%-- Chuyển giá trị nhập sang số để kiểm tra. --%>
        const val = parseInt(sucChuaInput.value, 10);
        const minVal = parseInt(sucChuaInput.min || '1', 10);
        if (val < minVal) {
            <%-- Hiển thị lý do không thể lưu dữ liệu. --%>
            alert('Không thể lưu! Sức chứa (' + val + ' chỗ) không được nhỏ hơn tổng số chỗ ngồi hiện có (' + minVal + ' chỗ) của phòng chiếu!');
            <%-- Đặt con trỏ vào ô cần thao tác tiếp. --%>
            sucChuaInput.focus();
            <%-- Chặn gửi biểu mẫu để người dùng sửa dữ liệu. --%>
            return false;
        }
        <%-- Cho phép biểu mẫu tiếp tục gửi. --%>
        return true;
    }

    // Mở popup cập nhật phòng chiếu và nạp dữ liệu từ nút bấm
    function openEditPhongChieuFromBtn(btn) {
        <%-- Tìm phần tử hiển thị khối thông báo lỗi. --%>
        const err = document.getElementById('editPhongChieuError');
        <%-- Kiểm tra điều kiện về khối thông báo lỗi. --%>
        if (err) err.style.display = 'none';
        <%-- Điền mã phòng trong hộp thoại. --%>
        document.getElementById('editMaPhong').value = btn.getAttribute('data-ma') || '';
        <%-- Điền tên phòng trong hộp thoại. --%>
        document.getElementById('editTenPhong').value = btn.getAttribute('data-ten') || '';

        <%-- Đọc dữ liệu gắn trên phần tử được chọn. --%>
        const loaiVal = btn.getAttribute('data-loai') || '';
        <%-- Tìm phần tử hiển thị loại phòng. --%>
        const selectLoai = document.getElementById('editLoaiPhong');
        <%-- Điền ô chọn loại trong hộp thoại. --%>
        selectLoai.value = loaiVal;

        <%-- Tìm phần tử hiển thị sức chứa. --%>
        const sucChuaInput = document.getElementById('editSucChua');
        <%-- Điền nội dung cho phần tử giao diện. --%>
        sucChuaInput.value = btn.getAttribute('data-succhua') || '';
        
        <%-- Lấy số chỗ tối thiểu từ dữ liệu của nút được bấm. --%>
        const minSeats = parseInt(btn.getAttribute('data-minseats') || '0', 10);
        <%-- Tìm phần tử hiển thị dòng hướng dẫn. --%>
        const hint = document.getElementById('editSucChuaHint');
        <%-- Đối chiếu sức chứa với số chỗ hiện có. --%>
        if (minSeats > 0) {
            <%-- Cập nhật sức chứa tối thiểu dựa trên số chỗ hiện tại. --%>
            sucChuaInput.min = minSeats;
            <%-- Kiểm tra điều kiện về dòng hướng dẫn. --%>
            if (hint) {
                <%-- Điền dòng hướng dẫn trong hộp thoại. --%>
                hint.textContent = 'Phòng hiện đã có ' + minSeats + ' chỗ ngồi. Sức chứa tối thiểu phải là ' + minSeats + '.';
                <%-- Ẩn hoặc hiện phần tử theo trạng thái hiện tại. --%>
                hint.style.display = 'block';
                <%-- Đặt màu cho nội dung hướng dẫn. --%>
                hint.style.color = '#e11d48';
            }
        } else {
            <%-- Cập nhật sức chứa tối thiểu dựa trên số chỗ hiện tại. --%>
            sucChuaInput.min = 1;
            <%-- Kiểm tra điều kiện về dòng hướng dẫn. --%>
            if (hint) {
                <%-- Ẩn hoặc hiện phần tử theo trạng thái hiện tại. --%>
                hint.style.display = 'none';
            }
        }
        <%-- Hiển thị hộp thoại bằng lớp trạng thái mở. --%>
        document.getElementById('editPhongChieuModal').classList.add('open');
    }

    // Mở popup xem chi tiết thông tin phòng chiếu
    function openDetailPhongChieuFromBtn(btn) {
        <%-- Điền mã phòng trong hộp thoại. --%>
        document.getElementById('detailMaPhong').textContent = btn.getAttribute('data-ma') || '';
        <%-- Điền tên phòng trong hộp thoại. --%>
        document.getElementById('detailTenPhong').textContent = btn.getAttribute('data-ten') || '';
        <%-- Điền loại phòng trong hộp thoại. --%>
        document.getElementById('detailLoaiPhong').textContent = btn.getAttribute('data-loai') || '';
        <%-- Điền sức chứa trong hộp thoại. --%>
        document.getElementById('detailSucChua').textContent = (btn.getAttribute('data-succhua') || '') + ' ghế';
        <%-- Hiển thị hộp thoại bằng lớp trạng thái mở. --%>
        document.getElementById('detailPhongChieuModal').classList.add('open');
    }

    // Đổ dữ liệu loại phòng lên form để chuẩn bị cập nhật
    function startEditLoaiPhong(btn) {
        <%-- Lấy mã từ dữ liệu của nút được bấm. --%>
        const ma = btn.getAttribute('data-ma') || '';
        <%-- Lấy tên từ dữ liệu của nút được bấm. --%>
        const ten = btn.getAttribute('data-ten') || '';

        <%-- Tìm phần tử hiển thị biểu mẫu. --%>
        const form = document.getElementById('loaiPhongForm');
        <%-- Đổi đường dẫn nhận dữ liệu khi biểu mẫu được gửi. --%>
        form.action = '${pageContext.request.contextPath}/phong-chieu/loai-phong-update';

        <%-- Tìm phần tử hiển thị mã loại phòng. --%>
        const maInput = document.getElementById('lpMaLoai');
        <%-- Điền nội dung cho phần tử giao diện. --%>
        maInput.value = ma;
        <%-- Đặt quyền nhập liệu cho ô mã trong chế độ hiện tại. --%>
        maInput.readOnly = true;

        <%-- Tìm phần tử hiển thị tên loại phòng. --%>
        const tenInput = document.getElementById('lpTenLoai');
        <%-- Điền nội dung cho phần tử giao diện. --%>
        tenInput.value = ten;
        const formats = new Set((btn.dataset.formats || '').split(','));
        <%-- Áp dụng trạng thái cho từng ô trong biểu mẫu. --%>
        for (const input of form.querySelectorAll('input[name="dinhDangIds"]')) {
            <%-- Đồng bộ trạng thái đánh dấu của ô chọn. --%>
            input.checked = formats.has(input.value);
        }
        <%-- Đặt con trỏ vào ô cần thao tác tiếp. --%>
        tenInput.focus();

        <%-- Điền tiêu đề form loại phòng trong hộp thoại. --%>
        document.getElementById('lpFormTitle').textContent = 'Chỉnh sửa loại phòng: ' + ma;
        <%-- Điền nút lưu loại phòng trong hộp thoại. --%>
        document.getElementById('lpBtnSubmit').textContent = 'Lưu';
        <%-- Ẩn hoặc hiện phần tử theo trạng thái hiện tại. --%>
        document.getElementById('lpBtnCancel').style.display = 'inline-flex';
    }

    // Hủy chế độ chỉnh sửa loại phòng và quay lại trạng thái thêm mới
    function cancelEditLoaiPhong() {
        <%-- Tìm phần tử hiển thị biểu mẫu. --%>
        const form = document.getElementById('loaiPhongForm');
        <%-- Đổi đường dẫn nhận dữ liệu khi biểu mẫu được gửi. --%>
        form.action = '${pageContext.request.contextPath}/phong-chieu/loai-phong-add';

        <%-- Tìm phần tử hiển thị mã loại phòng. --%>
        const maInput = document.getElementById('lpMaLoai');
        <%-- Xóa nội dung cho phần tử giao diện. --%>
        maInput.value = '';
        <%-- Đặt quyền nhập liệu cho ô mã trong chế độ hiện tại. --%>
        maInput.readOnly = false;

        <%-- Xóa tên loại phòng trong hộp thoại. --%>
        document.getElementById('lpTenLoai').value = '';
        <%-- Áp dụng trạng thái cho từng ô trong biểu mẫu. --%>
        for (const input of form.querySelectorAll('input[name="dinhDangIds"]')) {
            <%-- Đồng bộ trạng thái đánh dấu của ô chọn. --%>
            input.checked = false;
        }

        <%-- Điền tiêu đề form loại phòng trong hộp thoại. --%>
        document.getElementById('lpFormTitle').textContent = '+ Thêm loại phòng mới';
        <%-- Điền nút lưu loại phòng trong hộp thoại. --%>
        document.getElementById('lpBtnSubmit').textContent = 'Thêm';
        <%-- Ẩn hoặc hiện phần tử theo trạng thái hiện tại. --%>
        document.getElementById('lpBtnCancel').style.display = 'none';
    }
</script>
</body>
</html>
