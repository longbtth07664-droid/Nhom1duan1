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
                    let hasCart = false;
                    try {
                        const seats = JSON.parse(sessionStorage.getItem('pos_selected_seats') || '[]');
                        const combos = JSON.parse(sessionStorage.getItem('pos_selected_combos') || '{}');
                        hasCart = (Array.isArray(seats) && seats.length > 0) || (combos && Object.keys(combos).length > 0);
                    } catch (err) {}
                    if (hasCart && savedUrl && savedUrl !== currentUrl && savedUrl.includes('/ban-ve')) {
                        window.location.replace(savedUrl);
                    } else if (!hasCart) {
                        sessionStorage.removeItem('pos_active_url');
                    }
                }
            } catch (e) {}
        })();
    </script>
    <!-- CSS giao diện hệ thống chung -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/cinema-theme.css?v=14">
    <!-- CSS riêng cho module Bán vé POS -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/ban-ve.css?v=5">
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
                    Ca làm việc:
                    <strong>
                        <c:choose>
                            <c:when test="${caDangMo != null}">${caDangMo.tenCa} (#Ca${caDangMo.maCa})</c:when>
                            <c:otherwise>Chưa mở ca</c:otherwise>
                        </c:choose>
                    </strong> • Nhân viên:
                    <strong><%= session.getAttribute("userName") != null ? session.getAttribute("userName") : "Trần Văn Quản" %></strong>
                    (<%= session.getAttribute("userRole") != null ? session.getAttribute("userRole") : "QL" %>)
                </span>
            </div>

            <!-- Stepper 3 bước (Vé) hoặc Tiêu đề Bán Bắp nước lẻ -->
            <div class="pos-stepper-dark">
                <c:choose>
                    <c:when test="${isFnbOnly}">
                        <span class="step-pill-btn active">
                            1. Chọn Bắp nước &amp; Combo
                        </span>
                        <a href="javascript:void(0)"
                           onclick="proceedToFnbCheckout('${pageContext.request.contextPath}/thanh-toan?fnbOnly=1')"
                           class="step-pill-btn">
                            2. Thanh toán luôn →
                        </a>
                    </c:when>
                    <c:when test="${not empty selectedSuat}">
                        <a href="${pageContext.request.contextPath}/ban-ve?ngayChieu=${selectedNgay}&step=1"
                           class="step-pill-btn ${currentStep == 1 ? 'active' : ''}">
                            1. Phim &amp; Suất chiếu
                        </a>
                        <a href="${pageContext.request.contextPath}/ban-ve?ngayChieu=${selectedNgay}&maSuat=${selectedSuat.maSuat}&step=2"
                           class="step-pill-btn ${currentStep == 2 ? 'active' : ''}">
                            2. Chọn ghế
                        </a>
                        <a href="javascript:void(0)"
                           onclick="proceedToCombo('${pageContext.request.contextPath}/ban-ve?ngayChieu=${selectedNgay}&maSuat=${selectedSuat.maSuat}&step=3')"
                           class="step-pill-btn ${currentStep == 3 ? 'active' : ''}">
                            3. Chọn Combo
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
                            1. Phim &amp; Suất chiếu
                        </a>
                        <span class="step-pill-btn disabled">2. Chọn ghế</span>
                        <span class="step-pill-btn disabled">3. Chọn Combo</span>
                        <span class="step-pill-btn disabled">4. Thanh toán</span>
                    </c:otherwise>
                </c:choose>
            </div>
        </header>

        <main class="content-area" style="padding: 16px 20px;">
            <!-- Thanh chuyển chế độ bán hàng trong POS: Bán vé (3 bước) vs Bán Combo/Bắp nước riêng -->
            <div style="display:flex; align-items:center; justify-content:space-between; flex-wrap:wrap; gap:10px; margin-bottom:14px;">
                <div style="display:inline-flex; background:#e2e8f0; padding:4px; border-radius:12px; gap:4px;">
                    <a href="${pageContext.request.contextPath}/ban-ve?ngayChieu=${selectedNgay}&step=1"
                       style="text-decoration:none; padding:8px 16px; border-radius:9px; font-size:13px; font-weight:700; display:inline-flex; align-items:center; gap:6px; transition:all 0.15s; ${!isFnbOnly ? 'background:#ffffff; color:#e11d48; box-shadow:0 1px 4px rgba(15,23,42,0.1);' : 'color:#475569;'}">
                        🎟️ Bán Vé Xem Phim (3 bước)
                    </a>
                    <a href="${pageContext.request.contextPath}/ban-ve?ngayChieu=${selectedNgay}&step=3&fnbOnly=1"
                       style="text-decoration:none; padding:8px 16px; border-radius:9px; font-size:13px; font-weight:700; display:inline-flex; align-items:center; gap:6px; transition:all 0.15s; ${isFnbOnly ? 'background:#ffffff; color:#c2410c; box-shadow:0 1px 4px rgba(15,23,42,0.1);' : 'color:#475569;'}">
                        🍿 Bán Bắp Nước / Combo Riêng (Không cần vé)
                    </a>
                </div>
                <c:if test="${caDangMo != null}">
                    <span style="font-size:12px; font-weight:700; color:#15803d; background:#dcfce7; border:1px solid #86efac; padding:5px 12px; border-radius:999px;">
                        ● Đang mở: ${caDangMo.tenCa} (#Ca${caDangMo.maCa})
                    </span>
                </c:if>
            </div>
            <c:if test="${caDangMo != null && isManager && not empty caDangMo.dsMaNhanVien}">
                <div style="background:#fffbeb; border:1px solid #fde68a; border-left:5px solid #f59e0b; border-radius:10px; padding:9px 14px; margin-bottom:14px; font-size:12.5px; color:#92400e;">
                    <i class="fa-solid fa-circle-info" style="margin-right:5px;"></i>
                    <strong>Lưu ý két ca:</strong> ${caDangMo.tenCa} (#Ca${caDangMo.maCa}) đang phân công cho <strong><c:out value="${caDangMo.danhSachNhanVienLabel}"/></strong>. Đơn Quản lý thu tiền mặt sẽ ghi nhận chung vào két của ca này.
                </div>
            </c:if>
            <c:if test="${caDangMo == null}">
                <c:choose>
                    <c:when test="${isManager}">
                        <div style="background:#fff1f2; border:1px solid #fecdd3; border-left:5px solid #e11d48; border-radius:10px; padding:12px 16px; margin-bottom:14px; display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px;">
                            <div style="color:#9f1239; font-size:13.5px; font-weight:600;">
                                ⚠️ <strong>Hiện chưa có ca bán hàng nào đang mở.</strong> Vui lòng Mở ca (phân công nhân viên hoặc chọn Quản lý tự đứng quầy) trước khi bán vé &amp; thu tiền.
                            </div>
                            <a href="${pageContext.request.contextPath}/ca-ban-hang" class="btn btn-pink btn-sm" style="text-decoration:none; font-weight:700;">
                                Mở ca bán hàng ngay →
                            </a>
                        </div>
                    </c:when>
                    <c:when test="${caHeThongDangMo != null}">
                        <div style="background:#fff1f2; border:1px solid #fecdd3; border-left:5px solid #e11d48; border-radius:10px; padding:12px 16px; margin-bottom:14px; display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px;">
                            <div style="color:#9f1239; font-size:13.5px; font-weight:600;">
                                ⚠️ <strong>Ca hiện tại (${caHeThongDangMo.tenCa} #Ca${caHeThongDangMo.maCa})</strong> đang phân công cho: <strong><c:out value="${caHeThongDangMo.danhSachNhanVienLabel}"/></strong>. Tài khoản của bạn chưa được phân công vào ca này.
                            </div>
                            <a href="${pageContext.request.contextPath}/ca-ban-hang" class="btn btn-pink btn-sm" style="text-decoration:none; font-weight:700;">
                                Xem ca làm việc →
                            </a>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div style="background:#fff1f2; border:1px solid #fecdd3; border-left:5px solid #e11d48; border-radius:10px; padding:12px 16px; margin-bottom:14px; display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px;">
                            <div style="color:#9f1239; font-size:13.5px; font-weight:600;">
                                ⚠️ <strong>Hiện chưa có ca bán hàng nào đang mở.</strong> Vui lòng báo Quản lý mở ca &amp; phân công bạn đứng quầy trước khi lập hóa đơn.
                            </div>
                            <a href="${pageContext.request.contextPath}/ca-ban-hang" class="btn btn-pink btn-sm" style="text-decoration:none; font-weight:700;">
                                Xem ca làm việc →
                            </a>
                        </div>
                    </c:otherwise>
                </c:choose>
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
