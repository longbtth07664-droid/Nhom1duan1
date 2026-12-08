<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quầy Bán Vé (POS) - Rạp Chiếu Phim CINEMAX</title>
    <script>
        (function () {
            try {
                const params = new URLSearchParams(window.location.search);
                if (params.get('reset') === '1' || params.get('newOrder') === '1') {
                    sessionStorage.removeItem('pos_active_url');
                    sessionStorage.removeItem('pos_ma_suat');
                    sessionStorage.removeItem('pos_selected_seats');
                    sessionStorage.removeItem('pos_selected_combos');
                    sessionStorage.removeItem('pos_fnb_search');
                    sessionStorage.removeItem('pos_checkout_draft');
                    sessionStorage.removeItem('pos_is_paid');
                    return;
                }
                if (params.get('fnbOnly') === '1' || (params.get('step') === '3' && !params.get('maSuat'))) {
                    sessionStorage.removeItem('pos_ma_suat');
                    sessionStorage.removeItem('pos_selected_seats');
                    sessionStorage.setItem('pos_active_url', window.location.pathname + window.location.search);
                    return;
                }
                if (!window.location.search && sessionStorage.getItem('pos_is_paid') !== 'true') {
                    const savedUrl = sessionStorage.getItem('pos_active_url');
                    const currentUrl = window.location.pathname + window.location.search;
                    if (savedUrl && savedUrl !== currentUrl && (savedUrl.includes('/ban-ve') || savedUrl.includes('/thanh-toan'))) {
                        window.location.replace(savedUrl);
                    }
                }
            } catch (e) {}
        })();
    </script>
    <!-- CSS giao diện hệ thống chung -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/cinema-theme.css?v=13">
    <!-- CSS riêng cho module Bán vé POS -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/ban-ve.css?v=4">
</head>
<body>
<div class="app-shell">
    <!-- 1. MENU ĐIỀU HƯỚNG BÊN TRÁI (TỰ ĐỘNG THEO QUYỀN QUẢN LÝ / NHÂN VIÊN) -->
    <c:choose>
        <c:when test="${sessionScope.userRole != 'QuanLy' && sessionScope.userRole != 'Quản lý'}">
            <jsp:include page="/menunv.jsp" />
        </c:when>
        <c:otherwise>
            <jsp:include page="/menuadmin.jsp" />
        </c:otherwise>
    </c:choose>

    <!-- 2. NỘI DUNG CHÍNH CỦA TRANG -->
    <div class="main-wrapper" style="background:#f8fafc;">
        <!-- Topbar tối màu chuẩn phong cách rạp phim POS -->
        <header class="topbar-pos-dark">
            <div class="pos-shift-info">
                <button type="button" class="mobile-menu-btn" onclick="toggleSidebar()" style="color:#ffffff;">☰</button>
                <span>
                    Ca làm việc: <strong>Sáng</strong> • Thu ngân:
                    <strong><%= session.getAttribute("userName") != null ? session.getAttribute("userName") : "Trần Văn Quản" %></strong>
                    (<%= session.getAttribute("userRole") != null ? session.getAttribute("userRole") : "QL" %>)
                </span>
            </div>

            <!-- Stepper 3 bước (Vé) hoặc Tiêu đề Bán Bắp nước lẻ -->
            <div class="pos-stepper-dark">
                <c:choose>
                    <c:when test="${isFnbOnly}">
                        <span class="step-pill-btn active">
                            🍿 Bán Bắp nước / Combo riêng (Không cần vé)
                        </span>
                        <a href="javascript:void(0)"
                           onclick="proceedToFnbCheckout('${pageContext.request.contextPath}/thanh-toan?fnbOnly=1')"
                           class="step-pill-btn">
                            Thanh toán luôn →
                        </a>
                        <a href="${pageContext.request.contextPath}/ban-ve?ngayChieu=${selectedNgay}&step=1"
                           class="step-pill-btn">
                            ← Quay lại Bán vé (3 bước)
                        </a>
                    </c:when>
                    <c:when test="${not empty selectedSuat}">
                        <a href="${pageContext.request.contextPath}/ban-ve?ngayChieu=${selectedNgay}&step=1"
                           class="step-pill-btn ${currentStep == 1 ? 'active' : ''}">
                            1. Phim & Suất chiếu
                        </a>
                        <a href="${pageContext.request.contextPath}/ban-ve?ngayChieu=${selectedNgay}&maSuat=${selectedSuat.maSuat}&step=2"
                           class="step-pill-btn ${currentStep == 2 ? 'active' : ''}">
                            2. Chọn ghế
                        </a>
                        <a href="javascript:void(0)"
                           onclick="proceedToCombo('${pageContext.request.contextPath}/ban-ve?ngayChieu=${selectedNgay}&maSuat=${selectedSuat.maSuat}&step=3')"
                           class="step-pill-btn ${currentStep == 3 ? 'active' : ''}">
                            3. Chọn Bắp nước & Combo
                        </a>
                        <a href="javascript:void(0)"
                           onclick="proceedToCheckout('${pageContext.request.contextPath}/thanh-toan?ngayChieu=${selectedNgay}&maSuat=${selectedSuat.maSuat}')"
                           class="step-pill-btn ${currentStep == 4 ? 'active' : ''}">
                            4. Thanh toán
                        </a>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/ban-ve?ngayChieu=${selectedNgay}&step=1"
                           class="step-pill-btn ${currentStep == 1 ? 'active' : ''}">
                            1. Phim & Suất chiếu
                        </a>
                        <span class="step-pill-btn disabled">2. Chọn ghế</span>
                        <span class="step-pill-btn disabled">3. Chọn Combo</span>
                        <span class="step-pill-btn disabled">4. Thanh toán</span>
                        <a href="${pageContext.request.contextPath}/ban-ve?ngayChieu=${selectedNgay}&step=3&fnbOnly=1"
                           class="step-pill-btn" style="background:#e11d48; border-color:#e11d48; color:#fff;"
                           title="Bán bắp nước / combo riêng không cần chọn ghế">
                            🍿 Bán Bắp nước riêng
                        </a>
                    </c:otherwise>
                </c:choose>
            </div>
        </header>

        <main class="content-area" style="padding: 16px 20px;">
            <c:if test="${caMigrationReady && caDangMo == null}">
                <div style="background:#fff1f2; border:1px solid #fecdd3; border-left:5px solid #e11d48; border-radius:10px; padding:12px 16px; margin-bottom:14px; display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px;">
                    <div style="color:#9f1239; font-size:13.5px; font-weight:600;">
                        ⚠️ <strong>Chưa có ca bán hàng nào đang mở!</strong> Vui lòng mở ca &amp; nhập tiền đầu ca trước khi lập hóa đơn / thu tiền.
                    </div>
                    <a href="${pageContext.request.contextPath}/ca-ban-hang" class="btn btn-pink btn-sm" style="text-decoration:none; font-weight:700;">
                        Mở ca bán hàng ngay →
                    </a>
                </div>
            </c:if>
            <!-- BỐ CỤC 2 CỘT: CỘT THAO TÁC BÊN TRÁI & CHI TIẾT HÓA ĐƠN BÊN PHẢI -->
            <div class="pos-container">
                <!-- CỘT TRÁI: HIỂN THỊ TỪNG BƯỚC THEO JSP RIÊNG BIỆT (KHÔNG DÙNG STEP1/2) -->
                <section class="pos-main-col">
                    <c:choose>
                        <c:when test="${currentStep == 1}">
                            <jsp:include page="/ban-ve/chon_phim.jsp" />
                        </c:when>

                        <c:when test="${currentStep == 2}">
                            <jsp:include page="/ban-ve/chon_ghe.jsp" />
                        </c:when>

                        <c:when test="${currentStep == 3}">
                            <jsp:include page="/ban-ve/chon_combo.jsp" />
                        </c:when>

                        <c:otherwise>
                            <jsp:include page="/ban-ve/chon_phim.jsp" />
                        </c:otherwise>
                    </c:choose>
                </section>

                <!-- CỘT PHẢI: CHI TIẾT HÓA ĐƠN DÙNG CHUNG -->
                <jsp:include page="/ban-ve/chi_tiet_hoa_don.jsp" />
            </div>
        </main>
    </div>
</div>

<!-- Scripts xử lý JavaScript -->
<script src="${pageContext.request.contextPath}/assets/js/cinema-mock.js?v=18"></script>
<script src="${pageContext.request.contextPath}/assets/js/ban-ve.js?v=11"></script>
</body>
</html>
