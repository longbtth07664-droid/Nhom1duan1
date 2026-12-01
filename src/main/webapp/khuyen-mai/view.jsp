<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <%-- Khai báo mã UTF-8 để hiển thị đúng tiếng Việt. --%>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý khuyến mãi · CINEMAX</title>
    <%-- Nạp bộ kiểu giao diện chung của CINEMAX. --%>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/cinema-theme.css?v=12">
    <%-- Nạp bộ kiểu dành cho màn hình này. --%>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/khuyen-mai.css">
</head>
<body>
<%-- Tạo đường dẫn theo đúng ngữ cảnh triển khai. --%>
<c:url var="voucherUrl" value="/quan-ly-khuyen-mai"/>
<%-- Dùng quy ước tiếng Việt khi hiển thị số và tiền. --%>
<fmt:setLocale value="vi_VN"/>
<div class="app-shell">
    <%-- Nạp thanh điều hướng quản lý dùng chung. --%>
    <jsp:include page="/menuadmin.jsp"/>
    <%-- Đánh dấu vùng nội dung chính của trang. --%>
    <main class="main-wrapper">
        <div class="voucher-page">
            <%-- Nhóm tiêu đề và các thao tác chính của màn hình. --%>
            <header class="voucher-header">
                <div class="voucher-navigation">
                    <%-- Đóng hoặc mở thanh điều hướng trên màn hình nhỏ. --%>
                    <button type="button" class="mobile-menu-btn" aria-label="Menu quản lý" aria-controls="sidebar" onclick="toggleSidebar()">☰</button>
                    <h1>Quản lý khuyến mãi</h1>
                </div>
                <%-- Mở biểu mẫu thêm bản ghi mới. --%>
                <a href="${voucherUrl}?action=add" class="btn btn-pink voucher-primary">
                    <span aria-hidden="true">+</span> Thêm voucher
                </a>
            </header>

            <%-- Chỉ hiện thông báo khi có nội dung phản hồi. --%>
            <c:if test="${not empty sessionScope.kmFlashMsg}">
                <%-- Hiển thị phản hồi kiểm tra hoặc lưu dữ liệu. --%>
                <div class="voucher-notice ${sessionScope.kmFlashType == 'success' ? 'is-success' : 'is-error'}" role="status">
                    <%-- Xuất nội dung dưới dạng văn bản HTML đã được thoát ký tự. --%>
                    <c:out value="${sessionScope.kmFlashMsg}"/>
                </div>
                <%-- Xóa thông báo khỏi phiên sau khi đã hiển thị. --%>
                <c:remove var="kmFlashMsg" scope="session"/>
                <c:remove var="kmFlashType" scope="session"/>
            </c:if>

            <%-- Tách vùng nội dung theo chức năng để dễ theo dõi. --%>
            <section class="voucher-panel" aria-labelledby="voucher-list-title">
                <%-- Nhóm bộ tìm kiếm và các nút thao tác danh sách. --%>
                <div class="voucher-toolbar">
                    <div class="voucher-list-heading">
                        <h2 id="voucher-list-title">Danh sách voucher</h2>
                        <span class="voucher-count">${fn:length(listKhuyenMai)} voucher</span>
                    </div>
                    <%-- Gửi bộ lọc hoặc từ khóa theo phương thức GET. --%>
                    <form method="get" action="${voucherUrl}" class="voucher-search" role="search">
                        <%-- Gắn nhãn từ khóa tìm kiếm với ô nhập tương ứng. --%>
                        <label class="voucher-sr-only" for="voucher-keyword">Tìm voucher</label>
                        <%-- Tạo ô nhập từ khóa tìm kiếm trong biểu mẫu. --%>
                        <input id="voucher-keyword" type="search" name="keyword" class="form-control"
                               value="<c:out value='${keyword}'/>" placeholder="Tìm tên hoặc mã voucher">
                        <%-- Gửi dữ liệu từ biểu mẫu này. --%>
                        <button type="submit" class="btn btn-outline">Tìm</button>
                        <%-- Kiểm tra từ khóa để trình bày đúng trạng thái tìm kiếm. --%>
                        <c:if test="${not empty keyword}">
                            <a href="${voucherUrl}" class="btn btn-ghost">Xóa lọc</a>
                        </c:if>
                    </form>
                </div>

                <%-- Chọn một nhánh giao diện dựa trên dữ liệu. --%>
                <c:choose>
                    <%-- Hiện trạng thái rỗng khi danh sách voucher không có kết quả. --%>
                    <c:when test="${empty listKhuyenMai}">
                        <div class="voucher-empty">
                            <h3>${empty keyword ? 'Chưa có voucher' : 'Không tìm thấy voucher'}</h3>
                            <%-- Chọn một nhánh giao diện dựa trên dữ liệu. --%>
                            <c:choose>
                                <%-- Kiểm tra từ khóa để trình bày đúng trạng thái tìm kiếm. --%>
                                <c:when test="${empty keyword}">
                                    <%-- Mở biểu mẫu thêm bản ghi mới. --%>
                                    <a href="${voucherUrl}?action=add" class="btn btn-outline">Tạo voucher đầu tiên</a>
                                </c:when>
                                <%-- Hiển thị nhánh mặc định khi các điều kiện trên không khớp. --%>
                                <c:otherwise>
                                    <p>Thử tìm bằng tên hoặc mã khác.</p>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </c:when>
                    <%-- Hiển thị nhánh mặc định khi các điều kiện trên không khớp. --%>
                    <c:otherwise>
                        <%-- Cho bảng cuộn khi chiều rộng vùng chứa bị giới hạn. --%>
                        <div class="voucher-table-wrap">
                            <%-- Hiển thị danh sách bản ghi theo từng cột. --%>
                            <table class="voucher-table" aria-labelledby="voucher-list-title">
                                <%-- Khai báo tiêu đề các cột để đọc bảng dễ hơn. --%>
                                <thead>
                                    <tr>
                                        <th scope="col">Voucher</th>
                                        <th scope="col">Mức giảm</th>
                                        <th scope="col">Điều kiện áp dụng</th>
                                        <th scope="col">Thời hạn</th>
                                        <th scope="col">Trạng thái</th>
                                        <th scope="col" class="voucher-action-heading">Thao tác</th>
                                    </tr>
                                </thead>
                                <%-- Chứa các dòng dữ liệu được dựng từ kết quả truy vấn. --%>
                                <tbody>
                                    <%-- Duyệt danh sách voucher để dựng các mục giao diện. --%>
                                    <c:forEach items="${listKhuyenMai}" var="km">
                                        <tr>
                                            <td data-label="Voucher">
                                                <span class="voucher-code"><c:out value="${km.maCode}"/></span>
                                                <strong class="voucher-name"><c:out value="${km.tenKM}"/></strong>
                                            </td>
                                            <td data-label="Mức giảm">
                                                <strong class="voucher-discount">−<fmt:formatNumber value="${km.phanTramGiam}" pattern="0.##"/>%</strong>
                                                <%-- Kiểm tra điều kiện về voucher và mức giảm tối đa. --%>
                                                <c:if test="${km.soTienGiamToiDa > 0}">
                                                    <small>Tối đa <fmt:formatNumber value="${km.soTienGiamToiDa}" pattern="#,##0"/> đ</small>
                                                </c:if>
                                            </td>
                                            <td data-label="Điều kiện">
                                                <%-- Hiển thị điều kiện áp dụng dưới dạng nhãn. --%>
                                                <div class="voucher-tags">
                                                    <%-- Kiểm tra điều kiện về voucher và giá trị đơn tối thiểu. --%>
                                                    <c:if test="${km.donToiThieu > 0}">
                                                        <span>Đơn từ <fmt:formatNumber value="${km.donToiThieu}" pattern="#,##0"/> đ</span>
                                                    </c:if>
                                                    <%-- Kiểm tra dữ liệu có tồn tại trước khi tiếp tục. --%>
                                                    <c:if test="${km.gioChieuTu != null || km.gioChieuDen != null}">
                                                        <span><c:out value="${km.gioChieuTu != null ? km.gioChieuTu : '00:00'}"/> – <c:out value="${km.gioChieuDen != null ? km.gioChieuDen : '23:59'}"/></span>
                                                    </c:if>
                                                    <%-- Kiểm tra dữ liệu có tồn tại trước khi tiếp tục. --%>
                                                    <c:if test="${km.tuoiToiThieu != null || km.tuoiToiDa != null}">
                                                        <span><c:out value="${km.tuoiToiThieu != null ? km.tuoiToiThieu : '0'}"/> – <c:out value="${km.tuoiToiDa != null ? km.tuoiToiDa : '100+'}"/> tuổi</span>
                                                    </c:if>
                                                    <%-- Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng. --%>
                                                    <c:if test="${not empty km.thuTrongTuan && km.thuTrongTuan != 'ALL'}">
                                                        <span>
                                                            <%-- Tách các ngày áp dụng để hiển thị thành danh sách. --%>
                                                            <c:forTokens items="${km.thuTrongTuan}" delims="," var="day" varStatus="dayStatus"><c:if test="${not dayStatus.first}">, </c:if><c:out value="${day == '8' || day == 'CN' ? 'CN' : 'T'.concat(day)}"/></c:forTokens>
                                                        </span>
                                                    </c:if>
                                                    <%-- Kiểm tra điều kiện về voucher và số vé tối thiểu. --%>
                                                    <c:if test="${km.soVeToiThieu > 1}">
                                                        <span>Từ ${km.soVeToiThieu} vé</span>
                                                    </c:if>
                                                    <%-- Xử lý trường hợp dữ liệu thiếu hoặc danh sách rỗng. --%>
                                                    <c:if test="${km.donToiThieu <= 0 && km.gioChieuTu == null && km.gioChieuDen == null && km.tuoiToiThieu == null && km.tuoiToiDa == null && (empty km.thuTrongTuan || km.thuTrongTuan == 'ALL') && km.soVeToiThieu <= 1}">
                                                        <small>Không giới hạn</small>
                                                    </c:if>
                                                </div>
                                            </td>
                                            <td data-label="Thời hạn" class="voucher-dates">
                                                <span>Từ ${km.ngayBatDau != null ? km.ngayBatDau.format(displayDate) : '—'}</span>
                                                <span>Đến ${km.ngayKetThuc != null ? km.ngayKetThuc.format(displayDate) : '—'}</span>
                                            </td>
                                            <td data-label="Trạng thái">
                                                <span class="voucher-status ${km.trangThai == 'Đang áp dụng' ? 'is-active' : ''}">
                                                    <%-- Xuất nội dung dưới dạng văn bản HTML đã được thoát ký tự. --%>
                                                    <c:out value="${km.trangThai}"/>
                                                </span>
                                            </td>
                                            <td data-label="Thao tác">
                                                <div class="voucher-actions">
                                                    <%-- Mở biểu mẫu sửa bản ghi đã chọn. --%>
                                                    <a class="btn btn-outline" href="${voucherUrl}?action=edit&amp;id=${km.maKM}">Sửa</a>
                                                    <%-- Gửi biểu mẫu theo phương thức POST tới servlet xử lý. --%>
                                                    <form method="post" action="${voucherUrl}">
                                                        <%-- Gửi kèm thao tác với biểu mẫu. --%>
                                                        <input type="hidden" name="action" value="toggle">
                                                        <%-- Gửi kèm mã bản ghi với biểu mẫu. --%>
                                                        <input type="hidden" name="id" value="${km.maKM}">
                                                        <%-- Gửi dữ liệu từ biểu mẫu này. --%>
                                                        <button type="submit" class="btn btn-ghost">${km.trangThai == 'Đang áp dụng' ? 'Tạm ngưng' : 'Kích hoạt'}</button>
                                                    </form>
                                                    <%-- Gửi biểu mẫu theo phương thức POST tới servlet xử lý. --%>
                                                    <form method="post" action="${voucherUrl}" onsubmit="return confirm('Xác nhận xóa hoặc hủy voucher này?');">
                                                        <%-- Gửi kèm thao tác với biểu mẫu. --%>
                                                        <input type="hidden" name="action" value="delete">
                                                        <%-- Gửi kèm mã bản ghi với biểu mẫu. --%>
                                                        <input type="hidden" name="id" value="${km.maKM}">
                                                        <%-- Gửi dữ liệu từ biểu mẫu này. --%>
                                                        <button type="submit" class="btn btn-ghost voucher-delete">Xóa</button>
                                                    </form>
                                                </div>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </c:otherwise>
                </c:choose>
            </section>
        </div>
    </main>
</div>
</body>
</html>
