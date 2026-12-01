<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <%-- Khai báo mã UTF-8 để hiển thị đúng tiếng Việt. --%>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sửa voucher · CINEMAX</title>
    <%-- Nạp bộ kiểu giao diện chung của CINEMAX. --%>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/cinema-theme.css?v=12">
    <%-- Nạp bộ kiểu dành cho màn hình này. --%>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/khuyen-mai.css">
</head>
<body>
<%-- Tạo đường dẫn theo đúng ngữ cảnh triển khai. --%>
<c:url var="voucherUrl" value="/quan-ly-khuyen-mai"/>
<div class="app-shell">
    <%-- Nạp thanh điều hướng quản lý dùng chung. --%>
    <jsp:include page="/menuadmin.jsp"/>
    <%-- Đánh dấu vùng nội dung chính của trang. --%>
    <main class="main-wrapper">
        <div class="voucher-page voucher-editor">
            <div class="voucher-navigation voucher-breadcrumb">
                <%-- Đóng hoặc mở thanh điều hướng trên màn hình nhỏ. --%>
                <button type="button" class="mobile-menu-btn" aria-label="Menu quản lý" aria-controls="sidebar" onclick="toggleSidebar()">☰</button>
                <%-- Quay về danh sách voucher. --%>
                <a class="voucher-back" href="${voucherUrl}"><span aria-hidden="true">←</span> Danh sách voucher</a>
            </div>
            <%-- Nhóm tiêu đề và các thao tác chính của màn hình. --%>
            <header class="voucher-header voucher-editor-header">
                <h1>Sửa voucher</h1>
                <span class="voucher-code"><c:out value="${voucher.maCode}"/></span>
            </header>

            <%-- Chỉ hiện thông báo khi có nội dung phản hồi. --%>
            <c:if test="${not empty formError}">
                <%-- Hiển thị phản hồi kiểm tra hoặc lưu dữ liệu. --%>
                <div class="voucher-notice is-error" role="alert"><c:out value="${formError}"/></div>
            </c:if>

            <%-- Gửi biểu mẫu theo phương thức POST tới servlet xử lý. --%>
            <form method="post" action="${voucherUrl}" class="voucher-panel voucher-form">
                <%-- Gửi kèm thao tác với biểu mẫu. --%>
                <input type="hidden" name="action" value="update">
                <%-- Gửi kèm mã nội bộ của voucher với biểu mẫu. --%>
                <input type="hidden" name="maKM" value="${voucher.maKM}">
                <%-- Chèn nhóm trường voucher dùng chung cho trang thêm và sửa. --%>
                <%@ include file="voucher-fields.jspf" %>
                <%-- Đặt các nút lưu và thoát ở cuối biểu mẫu. --%>
                <footer class="voucher-form-actions">
                    <%-- Đóng hộp thoại hoặc hủy thao tác đang làm. --%>
                    <a href="${voucherUrl}" class="btn btn-outline">Hủy</a>
                    <%-- Gửi dữ liệu từ biểu mẫu này. --%>
                    <button type="submit" class="btn btn-pink voucher-primary">Lưu thay đổi</button>
                </footer>
            </form>
        </div>
    </main>
</div>
</body>
</html>
