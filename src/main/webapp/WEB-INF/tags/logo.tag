<%@ tag body-content="empty" pageEncoding="UTF-8" %>
<%@ attribute name="size" required="true" %>
<%@ attribute name="roleLabel" required="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- Gộp logo, tên rạp và vai trò thành một liên kết trong menu. --%>
<a class="${empty roleLabel ? 'cinema-logo-link' : 'sidebar-brand cinema-logo-link'}"
   href="${pageContext.request.contextPath}/index.jsp" title="Về trang chủ">
    <img src="${pageContext.request.contextPath}/assets/images/cinemax-logo.png"
         alt="${empty roleLabel ? 'CINEMAX' : ''}" width="${size}" height="${size}">
    <c:if test="${not empty roleLabel}">
        <div class="brand-text">
            <h1>Rạp Chiếu Phim CINEMAX</h1>
            <span><c:out value="${roleLabel}"/></span>
        </div>
    </c:if>
</a>
