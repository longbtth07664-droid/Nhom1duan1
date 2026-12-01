<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<fmt:setLocale value="vi_VN"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lí định dạng - Rạp Chiếu Phim CINEMAX</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/cinema-theme.css?v=12">
</head>
<body>
<div class="app-shell">
    <!-- MENU BÊN TRÁI -->
    <jsp:include page="/menuadmin.jsp" />

    <!-- NỘI DUNG QUẢN LÍ ĐỊNH DẠNG -->
    <div class="main-wrapper">
        <header class="topbar">
            <div class="topbar-left">
                <button type="button" class="mobile-menu-btn" onclick="toggleSidebar()">☰</button>
                <div class="page-title-wrap">
                    <h2>Quản lí định dạng chiếu</h2>
                </div>
            </div>
            <div class="topbar-right">
                <a href="${pageContext.request.contextPath}/thong-ke" class="btn btn-ghost btn-sm">Menu chính</a>
            </div>
        </header>

        <main class="content-area">
            <c:if test="${param.msg == 'add_ok'}">
                <div class="alert-success">Thêm định dạng thành công!</div>
            </c:if>
            <c:if test="${param.msg == 'update_ok'}">
                <div class="alert-success">Cập nhật định dạng thành công!</div>
            </c:if>
            <c:if test="${param.msg == 'delete_ok'}">
                <div class="alert-success">Đã xóa định dạng thành công!</div>
            </c:if>
            <c:if test="${param.msg == 'in_use'}">
                <div class="alert-error">Không thể xóa! Định dạng này đang được gắn với Phim hoặc Phòng chiếu.</div>
            </c:if>
            <c:if test="${param.msg == 'error'}">
                <div class="alert-error">Thao tác thất bại, vui lòng thử lại!</div>
            </c:if>

            <div class="card">
                <div class="card-header">
                    <div>
                        <div class="card-title">Danh sách định dạng trình chiếu</div>
                        <div class="card-subtitle">Quản lý các định dạng (2D, 3D, IMAX, 4DX...) và mức phụ thu giá vé</div>
                    </div>
                    <div style="display:flex; align-items:center; gap:10px;">
                        <button type="button" class="btn btn-pink" onclick="openModal('addDinhDangModal')">+ Thêm</button>
                        <span class="badge-pink">${listDinhDang.size()} định dạng</span>
                    </div>
                </div>

                <div class="table-wrap">
                    <table>
                        <thead>
                        <tr>
                            <th>STT</th>
                            <th>Mã định dạng</th>
                            <th>Tên định dạng</th>
                            <th>Phụ thu giá vé</th>
                            <th>Hành động</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach items="${listDinhDang}" var="item" varStatus="st">
                            <tr>
                                <td>${st.index + 1}</td>
                                <td><strong><c:out value="${item.maDinhDang}"/></strong></td>
                                <td><strong><c:out value="${item.tenDinhDang}"/></strong></td>
                                <td>
                                    <span style="color:#db2777; font-weight:700;">
                                        +<fmt:formatNumber value="${item.phuThu != null ? item.phuThu : 0}" pattern="#,##0"/> đ
                                    </span>
                                </td>
                                <td>
                                    <div class="action-group">
                                        <button type="button" class="btn btn-outline btn-sm"
                                                data-ma="<c:out value='${item.maDinhDang}'/>"
                                                data-ten="<c:out value='${item.tenDinhDang}'/>"
                                                data-phuthu="${item.phuThu != null ? item.phuThu.intValue() : 0}"
                                                onclick="openEditDinhDang(this)">Sửa</button>
                                        <form action="${pageContext.request.contextPath}/dinh-dang/delete" method="post" style="display:inline;"
                                              onsubmit="return confirm('Bạn có chắc muốn xóa định dạng này không?');">
                                            <input type="hidden" name="id" value="${item.maDinhDang}">
                                            <button type="submit" class="btn btn-outline btn-sm"
                                                    style="color:#DC2626; border-color:#FECACA;">Xóa</button>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty listDinhDang}">
                            <tr>
                                <td colspan="5" style="text-align:center; color:var(--text-secondary);">Chưa có định dạng nào.</td>
                            </tr>
                        </c:if>
                        </tbody>
                    </table>
                </div>
            </div>
        </main>
    </div>
</div>

<!-- POPUP THÊM ĐỊNH DẠNG -->
<div class="modal-backdrop ${openModal == 'add' ? 'open' : ''}" id="addDinhDangModal">
    <div class="modal-box" style="max-width:460px;">
        <div class="modal-header">
            <h3>Thêm định dạng mới</h3>
            <button type="button" class="modal-close" onclick="closeModal('addDinhDangModal')">&times;</button>
        </div>

        <c:if test="${openModal == 'add' and not empty error}">
            <div class="alert-error"><c:out value="${error}"/></div>
        </c:if>

        <form action="${pageContext.request.contextPath}/dinh-dang/add" method="post">
            <div class="form-grid single">
                <div class="form-group">
                    <label>Tên định dạng <span class="required-star">*</span></label>
                    <input type="text" name="tenDinhDang" class="form-control"
                           value="<c:out value='${openModal == "add" ? dd.tenDinhDang : ""}'/>"
                           placeholder="VD: 2D, 3D, IMAX 2D, 4DX..." required>
                </div>
                <div class="form-group">
                    <label>Phụ thu giá vé (VNĐ)</label>
                    <input type="number" name="phuThu" class="form-control" min="0" step="1000"
                           value="${openModal == 'add' && dd.phuThu != null ? dd.phuThu.intValue() : 0}"
                           placeholder="VD: 0, 30000, 50000">
                </div>
            </div>
            <div class="modal-actions">
                <button type="button" class="btn btn-ghost" onclick="closeModal('addDinhDangModal')">Hủy</button>
                <button type="submit" class="btn btn-pink">Lưu định dạng</button>
            </div>
        </form>
    </div>
</div>

<!-- POPUP CẬP NHẬT ĐỊNH DẠNG -->
<div class="modal-backdrop ${openModal == 'update' ? 'open' : ''}" id="editDinhDangModal">
    <div class="modal-box" style="max-width:460px;">
        <div class="modal-header">
            <h3>Cập nhật định dạng</h3>
            <button type="button" class="modal-close" onclick="closeModal('editDinhDangModal')">&times;</button>
        </div>

        <c:if test="${openModal == 'update' and not empty error}">
            <div class="alert-error"><c:out value="${error}"/></div>
        </c:if>

        <form action="${pageContext.request.contextPath}/dinh-dang/update" method="post">
            <div class="form-grid single">
                <div class="form-group">
                    <label>Mã định dạng</label>
                    <input type="text" id="editMaDinhDang" name="maDinhDang" class="form-control"
                           value="<c:out value='${dd.maDinhDang}'/>" readonly>
                </div>
                <div class="form-group">
                    <label>Tên định dạng <span class="required-star">*</span></label>
                    <input type="text" id="editTenDinhDang" name="tenDinhDang" class="form-control"
                           value="<c:out value='${dd.tenDinhDang}'/>" required>
                </div>
                <div class="form-group">
                    <label>Phụ thu giá vé (VNĐ)</label>
                    <input type="number" id="editPhuThu" name="phuThu" class="form-control" min="0" step="1000"
                           value="${dd.phuThu != null ? dd.phuThu.intValue() : 0}" required>
                </div>
            </div>
            <div class="modal-actions">
                <button type="button" class="btn btn-ghost" onclick="closeModal('editDinhDangModal')">Hủy</button>
                <button type="submit" class="btn btn-pink">Lưu thay đổi</button>
            </div>
        </form>
    </div>
</div>

<script src="${pageContext.request.contextPath}/assets/js/cinema-mock.js?v=14"></script>
<script>
    function openEditDinhDang(btn) {
        document.getElementById('editMaDinhDang').value = btn.dataset.ma;
        document.getElementById('editTenDinhDang').value = btn.dataset.ten;
        document.getElementById('editPhuThu').value = btn.dataset.phuthu;
        openModal('editDinhDangModal');
    }
</script>
</body>
</html>
