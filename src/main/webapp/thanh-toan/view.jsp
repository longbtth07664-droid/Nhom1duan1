<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Thanh Toán & Xuất Vé - Rạp Chiếu Phim CINEMAX</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/cinema-theme.css?v=12">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <!-- Thư viện tạo mã vạch chuẩn quốc tế Code 128 (JsBarcode) -->
    <script src="https://cdn.jsdelivr.net/npm/jsbarcode@3.11.6/dist/JsBarcode.all.min.js"></script>
    <style>
        .checkout-layout {
            display: grid;
            grid-template-columns: 1.15fr 0.85fr;
            gap: 24px;
            align-items: flex-start;
        }
        @media (max-width: 1024px) {
            .checkout-layout {
                grid-template-columns: 1fr;
            }
        }
        .checkout-card {
            background: #ffffff;
            border-radius: var(--radius-md);
            padding: 20px;
            margin-bottom: 20px;
            border: 1px solid var(--border-subtle);
            box-shadow: 0 1px 3px rgba(0,0,0,0.03);
        }
        .card-heading {
            font-size: 14px;
            font-weight: 700;
            color: var(--text-primary);
            margin-bottom: 14px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        .movie-summary-box {
            background: #fff1f2;
            border: 1px solid #fecdd3;
            border-radius: 12px;
            padding: 16px;
            margin-bottom: 16px;
        }
        .movie-title {
            font-size: 18px;
            font-weight: 800;
            color: #e11d48;
            margin-bottom: 6px;
        }
        .movie-meta-item {
            font-size: 13px;
            color: #475569;
            margin-bottom: 4px;
        }
        .movie-meta-item strong {
            color: #0f172a;
        }

        .item-list-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 10px 0;
            border-bottom: 1px dashed var(--border-subtle);
            font-size: 13px;
        }
        .item-list-row:last-child {
            border-bottom: none;
        }
        .seat-tag {
            display: inline-block;
            background: #ffe4e6;
            color: #e11d48;
            font-weight: 700;
            padding: 2px 8px;
            border-radius: 6px;
            margin-right: 6px;
            font-size: 12px;
        }

        /* KHÁCH HÀNG THÂN THIẾT */
        .member-search-wrap {
            display: flex;
            gap: 10px;
            margin-bottom: 12px;
        }
        .member-input {
            flex: 1;
            height: 38px;
            padding: 0 12px;
            border: 1px solid var(--border-strong);
            border-radius: var(--radius-sm);
            background: var(--bg-input);
            font-size: 13px;
            outline: none;
        }
        .member-input:focus {
            border-color: var(--pink);
            background: #fff;
        }
        .member-result-card {
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            padding: 12px;
            font-size: 13px;
            display: none;
        }

        /* TABS PHƯƠNG THỨC THANH TOÁN */
        .pay-tabs {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 8px;
            margin-bottom: 20px;
        }
        .pay-tab-btn {
            border: 2px solid var(--border-subtle);
            background: #ffffff;
            border-radius: 10px;
            padding: 14px 8px;
            text-align: center;
            cursor: pointer;
            transition: all 0.2s ease;
            font-weight: 600;
            font-size: 13px;
            color: var(--text-secondary);
        }
        .pay-tab-btn i {
            display: block;
            font-size: 22px;
            margin-bottom: 6px;
        }
        .pay-tab-btn.active {
            border-color: #e11d48;
            background: #fff1f2;
            color: #e11d48;
        }

        .pay-tab-content {
            display: none;
        }
        .pay-tab-content.active {
            display: block;
        }

        /* Nút tiền nhanh */
        .quick-cash-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 8px;
            margin: 12px 0;
        }
        .quick-cash-btn {
            background: #f1f5f9;
            border: 1px solid #cbd5e1;
            border-radius: 8px;
            padding: 8px 0;
            font-size: 13px;
            font-weight: 600;
            cursor: pointer;
            color: #334155;
            transition: all 0.15s ease;
        }
        .quick-cash-btn:hover {
            background: #e2e8f0;
            border-color: #94a3b8;
        }

        .change-return-box {
            background: #f0fdf4;
            border: 1px solid #bbf7d0;
            border-radius: 10px;
            padding: 14px 18px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-top: 16px;
        }
        .change-return-box .val {
            font-size: 20px;
            font-weight: 800;
            color: #16a34a;
        }

        /* VIETQR */
        .qr-display-box {
            background: #ffffff;
            border: 1px dashed #cbd5e1;
            border-radius: 12px;
            padding: 20px;
            text-align: center;
        }
        .qr-img {
            width: 220px;
            height: 220px;
            object-fit: contain;
            border-radius: 8px;
            border: 1px solid #e2e8f0;
            margin: 0 auto 12px auto;
            display: block;
        }

        /* TỔNG KẾT TIỀN */
        .order-sum-box {
            background: #f8fafc;
            border-radius: 12px;
            padding: 16px;
            border: 1px solid var(--border-subtle);
        }
        .sum-line {
            display: flex;
            justify-content: space-between;
            margin-bottom: 8px;
            font-size: 13px;
            color: #475569;
        }
        .sum-line.total {
            font-size: 18px;
            font-weight: 800;
            color: #e11d48;
            margin-top: 10px;
            padding-top: 10px;
            border-top: 2px dashed #cbd5e1;
        }

        .btn-checkout-submit {
            width: 100%;
            height: 52px;
            background: #e11d48;
            color: #ffffff;
            border: none;
            border-radius: 12px;
            font-size: 16px;
            font-weight: 700;
            cursor: pointer;
            box-shadow: 0 4px 12px rgba(225, 29, 72, 0.3);
            transition: all 0.2s ease;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
            margin-top: 16px;
        }
        .btn-checkout-submit:hover {
            background: #be123c;
            transform: translateY(-1px);
        }

        /* CUSTOM VOUCHER DROPDOWN (KHÔNG ICON EMOJI, PHÂN NHÓM RÕ RÀNG) */
        .v-dropdown {
            position: relative;
            margin-bottom: 8px;
        }
        .v-trigger {
            width: 100%;
            min-height: 38px;
            background: #ffffff;
            border: 1px solid var(--border-strong);
            border-radius: 8px;
            padding: 6px 12px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 8px;
            cursor: pointer;
            text-align: left;
            font-size: 12.5px;
            font-weight: 600;
            color: #0f172a;
            transition: border-color 0.15s ease, box-shadow 0.15s ease;
            box-sizing: border-box;
        }
        .v-trigger:hover, .v-dropdown.open .v-trigger {
            border-color: #e11d48;
            box-shadow: 0 0 0 3px rgba(225, 29, 72, 0.08);
        }
        .v-trigger-label {
            flex: 1;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
        .v-trigger-label.placeholder {
            color: #64748b;
            font-weight: 500;
        }
        .v-trigger-right {
            display: flex;
            align-items: center;
            gap: 6px;
            flex-shrink: 0;
        }
        .v-avail-badge {
            font-size: 10.5px;
            font-weight: 700;
            color: #0f172a;
            background: #f1f5f9;
            padding: 2px 7px;
            border-radius: 999px;
        }
        .v-caret {
            font-size: 11px;
            color: #64748b;
            transition: transform 0.15s ease;
        }
        .v-dropdown.open .v-caret {
            transform: rotate(180deg);
        }
        .v-menu {
            display: none;
            position: absolute;
            top: calc(100% + 4px);
            left: 0;
            right: 0;
            background: #ffffff;
            border: 1px solid #cbd5e1;
            border-radius: 10px;
            box-shadow: 0 12px 28px rgba(15, 23, 42, 0.14);
            max-height: 310px;
            overflow-y: auto;
            z-index: 60;
        }
        .v-dropdown.open .v-menu {
            display: block;
        }
        .v-group-header {
            padding: 7px 12px;
            background: #f8fafc;
            border-top: 1px solid #e2e8f0;
            border-bottom: 1px solid #e2e8f0;
            display: flex;
            justify-content: space-between;
            align-items: center;
            font-size: 10.5px;
            font-weight: 800;
            color: #475569;
            text-transform: uppercase;
            letter-spacing: 0.4px;
            position: sticky;
            top: 0;
            z-index: 2;
        }
        .v-group:first-child .v-group-header {
            border-top: none;
        }
        .v-group-sub {
            font-weight: 600;
            color: #94a3b8;
            text-transform: none;
            letter-spacing: 0;
            font-size: 10.5px;
        }
        .v-item {
            padding: 9px 12px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            cursor: pointer;
            border-bottom: 1px solid #f1f5f9;
            border-left: 3px solid transparent;
            transition: background 0.12s ease;
        }
        .v-item:last-child {
            border-bottom: none;
        }
        .v-item:hover:not(.disabled) {
            background: #fff1f2;
        }
        .v-item.selected {
            background: #fff1f2;
            border-left-color: #e11d48;
        }
        .v-item.disabled {
            opacity: 0.55;
            background: #f8fafc;
            cursor: not-allowed;
        }
        .v-item-info {
            flex: 1;
            min-width: 0;
        }
        .v-item-top {
            display: flex;
            align-items: center;
            gap: 6px;
            flex-wrap: wrap;
        }
        .v-item-name {
            font-size: 12.5px;
            font-weight: 700;
            color: #0f172a;
        }
        .v-item.disabled .v-item-name {
            color: #64748b;
        }
        .v-item-code {
            font-size: 10.5px;
            font-weight: 700;
            font-family: ui-monospace, SFMono-Regular, Menlo, monospace;
            color: #475569;
            background: #f1f5f9;
            padding: 1px 6px;
            border-radius: 4px;
        }
        .v-item-meta {
            font-size: 11px;
            color: #64748b;
            margin-top: 2px;
        }
        .v-item-reason {
            font-size: 11px;
            font-weight: 600;
            color: #dc2626;
            margin-top: 2px;
        }
        .v-item-pct {
            font-size: 12px;
            font-weight: 800;
            color: #e11d48;
            background: #ffe4e6;
            padding: 3px 8px;
            border-radius: 6px;
            flex-shrink: 0;
        }
        .v-item.disabled .v-item-pct {
            color: #94a3b8;
            background: #e2e8f0;
        }

        /* MODAL HÓA ĐƠN K80 */
        .modal-overlay {
            display: none;
            position: fixed;
            top: 0; left: 0; right: 0; bottom: 0;
            background: rgba(15, 23, 42, 0.65);
            backdrop-filter: blur(4px);
            z-index: 1000;
            align-items: center;
            justify-content: center;
            padding: 20px;
        }
        .modal-overlay.active {
            display: flex;
        }
        .modal-receipt {
            background: #ffffff;
            width: 100%;
            max-width: 480px;
            max-height: 90vh;
            border-radius: 16px;
            overflow-y: auto;
            box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.25);
            display: flex;
            flex-direction: column;
            position: relative;
        }
        .receipt-body {
            padding: 24px 28px;
            font-family: 'Courier New', Courier, monospace;
            color: #1e293b;
        }
        .receipt-cinema-name {
            font-size: 18px;
            font-weight: 800;
            text-align: center;
            letter-spacing: 1px;
            color: #0f172a;
        }
        .receipt-sub {
            font-size: 11px;
            text-align: center;
            color: #64748b;
            margin-top: 2px;
        }
        .receipt-divider {
            border-top: 1px dashed #94a3b8;
            margin: 14px 0;
        }
        .receipt-row {
            display: flex;
            justify-content: space-between;
            font-size: 12px;
            margin-bottom: 5px;
        }
        .receipt-row.grand-total {
            font-size: 16px;
            font-weight: 800;
            color: #e11d48;
            margin-top: 6px;
        }
        .receipt-barcode {
            text-align: center;
            margin-top: 16px;
            padding-top: 12px;
            border-top: 1px dashed #cbd5e1;
        }
        .barcode-stripes {
            font-family: 'Libre Barcode 128', cursive, monospace;
            font-size: 38px;
            letter-spacing: 2px;
            line-height: 1;
        }
        .modal-actions {
            background: #f8fafc;
            padding: 12px 18px;
            border-top: 1px solid var(--border-subtle);
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 8px;
            box-sizing: border-box;
            width: 100%;
        }
        .modal-actions .btn {
            flex: 1;
            padding: 10px 6px;
            font-size: 12.5px;
            font-weight: 700;
            text-align: center;
            justify-content: center;
            white-space: nowrap;
            box-sizing: border-box;
            border-radius: 8px;
            display: inline-flex;
            align-items: center;
        }

        @media print {
            @page {
                size: 80mm auto;
                margin: 2mm;
            }
            body {
                background: #fff !important;
                margin: 0 !important;
                padding: 0 !important;
            }
            .app-shell, .checkout-layout, .topbar, .toast-container, .modal-actions, .btn-close-modal {
                display: none !important;
            }
            #completedReceiptModal.modal-overlay {
                display: block !important;
                position: static !important;
                background: none !important;
                backdrop-filter: none !important;
                padding: 0 !important;
                margin: 0 !important;
                width: auto !important;
                height: auto !important;
            }
            .modal-receipt {
                display: block !important;
                max-width: 80mm !important;
                width: 80mm !important;
                max-height: none !important;
                overflow: visible !important;
                box-shadow: none !important;
                border-radius: 0 !important;
                margin: 0 auto !important;
                padding: 0 !important;
            }
            #printableReceipt {
                position: static !important;
                width: 100% !important;
                padding: 2mm !important;
                margin: 0 !important;
                box-shadow: none !important;
            }
        }
    </style>
</head>
<body>
<div class="app-shell">
    <!-- MENU BÊN TRÁI -->
    <c:choose>
        <c:when test="${sessionScope.userRole != 'QuanLy' && sessionScope.userRole != 'Quản lý'}">
            <jsp:include page="/menunv.jsp" />
        </c:when>
        <c:otherwise>
            <jsp:include page="/menuadmin.jsp" />
        </c:otherwise>
    </c:choose>

    <!-- NỘI DUNG CHÍNH -->
    <main class="main-content">
        <!-- TOPBAR -->
        <c:if test="${caDangMo != null && isManager && not empty caDangMo.dsMaNhanVien}">
            <div style="background:#fffbeb; border:1px solid #fde68a; border-left:5px solid #f59e0b; border-radius:10px; padding:9px 14px; margin-bottom:14px; font-size:12.5px; color:#92400e;">
                <i class="fa-solid fa-circle-info" style="margin-right:5px;"></i>
                <strong>Lưu ý két ca:</strong> ${caDangMo.tenCa} (#Ca${caDangMo.maCa}) đang phân công cho <strong><c:out value="${caDangMo.danhSachNhanVienLabel}"/></strong>. Giao dịch tiền mặt của Quản lý sẽ cộng chung vào két ca này.
            </div>
        </c:if>
        <c:if test="${caDangMo == null}">
            <c:choose>
                <c:when test="${isManager}">
                    <div style="background:#fff1f2; border:1px solid #fecdd3; border-left:5px solid #e11d48; border-radius:10px; padding:12px 16px; margin-bottom:14px; display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px;">
                        <div style="color:#9f1239; font-size:13.5px; font-weight:600;">
                            ⚠️ <strong>Hiện chưa có ca bán hàng nào đang mở.</strong> Vui lòng Mở ca trước khi xác nhận thanh toán hoặc lưu đơn chờ.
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
                            ⚠️ <strong>Hiện chưa có ca bán hàng nào đang mở.</strong> Vui lòng báo Quản lý mở ca &amp; phân công bạn đứng quầy để thanh toán.
                        </div>
                        <a href="${pageContext.request.contextPath}/ca-ban-hang" class="btn btn-pink btn-sm" style="text-decoration:none; font-weight:700;">
                            Xem ca làm việc →
                        </a>
                    </div>
                </c:otherwise>
            </c:choose>
        </c:if>
        <header class="topbar" style="margin-bottom:20px; display:flex; justify-content:space-between; align-items:center;">
            <div style="display:flex; align-items:center; gap:16px;">
                <c:choose>
                    <c:when test="${selectedSuat != null}">
                        <a href="${pageContext.request.contextPath}/ban-ve?ngayChieu=${selectedSuat.ngayChieu}&maSuat=${selectedSuat.maSuat}&step=3" class="btn btn-outline">
                            ← Quay lại Giỏ hàng
                        </a>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/ban-ve?step=3&fnbOnly=1" class="btn btn-outline">
                            ← Quay lại Chọn Bắp Nước
                        </a>
                    </c:otherwise>
                </c:choose>
                <div>
                    <h2 style="font-size:20px; font-weight:800; color:var(--text-primary); margin:0;">
                        ${selectedSuat != null ? 'THANH TOÁN ĐƠN VÉ & XUẤT HÓA ĐƠN' : 'THANH TOÁN ĐƠN BẮP NƯỚC (F&B)'}
                    </h2>
                    <span style="font-size:13px; color:var(--text-secondary);">
                        Thu tiền khách hàng, tích điểm thành viên và in phiếu hóa đơn K80
                    </span>
                </div>
            </div>
            <c:choose>
                <c:when test="${selectedSuat != null}">
                    <div style="font-size:13px; font-weight:600; color:#e11d48; background:#fff1f2; padding:6px 14px; border-radius:20px;">
                        <i class="fa-solid fa-clock" style="margin-right:6px;"></i> Giữ ghế trong 10:00
                    </div>
                </c:when>
                <c:otherwise>
                    <div style="font-size:13px; font-weight:600; color:#c2410c; background:#fff7ed; border:1px solid #fed7aa; padding:6px 14px; border-radius:20px;">
                        🍿 Đơn bắp nước độc lập (Không kèm vé)
                    </div>
                </c:otherwise>
            </c:choose>
        </header>

        <!-- LAYOUT 2 CỘT -->
        <div class="checkout-layout">
            <!-- CỘT TRÁI: TÓM TẮT ĐƠN HÀNG -->
            <div class="left-col">
                <!-- THÔNG TIN PHIM & SUẤT CHIẾU HOẶC ĐƠN F&B -->
                <c:choose>
                    <c:when test="${selectedSuat != null}">
                        <div class="movie-summary-box">
                            <div class="movie-title">
                                <c:out value="${not empty selectedPhim ? selectedPhim.tenPhim : 'Phim chiếu rạp'}"/>
                            </div>
                            <div class="movie-meta-item">
                                Suất chiếu: <strong>${selectedSuat.gioBatDau.toString().substring(0,5)}</strong>
                                • Ngày: <strong>${selectedSuat.ngayChieu}</strong>
                            </div>
                            <div class="movie-meta-item">
                                Phòng: <strong><c:out value="${selectedSuat.phongChieu != null ? selectedSuat.phongChieu.tenPhong : 'Phòng tiêu chuẩn'}"/></strong>
                                (${selectedSuat.dinhDang})
                            </div>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="movie-summary-box" style="background:linear-gradient(135deg,#fff7ed,#ffedd5); border:1px solid #fed7aa; color:#9a3412;">
                            <div class="movie-title" style="color:#c2410c;">
                                🍿 ĐƠN BẮP NƯỚC &amp; COMBO ĐỘC LẬP
                            </div>
                            <div class="movie-meta-item" style="color:#9a3412;">
                                Không kèm vé xem phim • Xuất trình hóa đơn tại quầy Bắp Nước để nhận đồ
                            </div>
                        </div>
                    </c:otherwise>
                </c:choose>

                <!-- DANH SÁCH GHẾ NGỒI ĐÃ CHỌN -->
                <div class="checkout-card" id="seatsSummaryCard" <c:if test="${selectedSuat == null}">style="display:none;"</c:if>>
                    <div class="card-heading">
                        <span>🎟️ Ghế ngồi (<span id="txtSeatCount">0</span> vé)</span>
                        <span id="txtSeatSubtotal" style="color:#0f172a; font-weight:700;">0 đ</span>
                    </div>
                    <div id="seatsSummaryContainer">
                        <div style="color:#94a3b8; font-size:13px; font-style:italic;">Đang tải thông tin ghế...</div>
                    </div>
                </div>

                <!-- DANH SÁCH BẮP NƯỚC COMBO -->
                <div class="checkout-card">
                    <div class="card-heading">
                        <span>🍿 Combo bắp nước (F&B)</span>
                        <span id="txtComboSubtotal" style="color:#0f172a; font-weight:700;">0 đ</span>
                    </div>
                    <div id="combosSummaryContainer">
                        <div style="color:#94a3b8; font-size:13px; font-style:italic;">Chưa chọn combo bắp nước</div>
                    </div>
                </div>

                <!-- KHÁCH HÀNG THÂN THIẾT / VÃNG LAI -->
                <div class="checkout-card">
                    <div class="card-heading" style="display:flex; justify-content:space-between; align-items:center;">
                        <span>👑 Khách hàng (Thành viên / Gia đình vãng lai)</span>
                        <button type="button" class="btn btn-sm btn-outline" style="font-size:11.5px; border-color:#fda4af; color:#e11d48; padding:4px 10px;" onclick="toggleQuickCreateCustomer()">
                            <i class="fa-solid fa-user-plus" style="margin-right:4px;"></i> + Khách mới
                        </button>
                    </div>
                    <div style="font-size:11.5px; color:#64748b; background:#f8fafc; border:1px dashed #cbd5e1; border-radius:8px; padding:7px 10px; margin-bottom:10px;">
                        <i class="fa-solid fa-circle-info" style="color:#0284c7; margin-right:4px;"></i>
                        Nếu là <strong>gia đình / khách vãng lai</strong> không tích điểm: bỏ qua ô này và nhập thẳng <strong>Năm sinh + Số vé giảm</strong> ở mục <em>Mã giảm giá</em> bên phải.
                    </div>

                    <!-- Ô TÌM KIẾM NHANH BẰNG SĐT HOẶC TÊN -->
                    <div class="member-search-wrap">
                        <input type="text" id="memberPhone" class="member-input"
                               placeholder="Tìm theo Tên hoặc Số điện thoại (VD: 0912345678)..."
                               autocomplete="off"
                               oninput="onCustomerInput(this.value)">
                        <button type="button" class="btn btn-outline" onclick="triggerCustomerLookup()" title="Kiểm tra thông tin thành viên">
                            <i class="fa-solid fa-magnifying-glass"></i> Kiểm tra
                        </button>
                    </div>

                    <!-- DROPDOWN CHỌN KHÁCH HÀNG ĐÃ CÓ TRONG HỆ THỐNG -->
                    <div style="margin-bottom: 14px;">
                        <label style="font-size:11.5px; font-weight:700; color:#475569; display:flex; align-items:center; gap:6px; margin-bottom:5px;">
                            <i class="fa-solid fa-address-book" style="color:#e11d48;"></i> Hoặc chọn từ danh sách khách hàng có sẵn:
                        </label>
                        <select id="customerDropdownSelect" class="member-input"
                                style="width:100%; height:40px; background:#ffffff; font-size:13px; font-weight:600; color:#0f172a; cursor:pointer; border:1px solid var(--border-strong); box-sizing:border-box;"
                                onchange="onCustomerSelectDropdown(this.value)">
                            <option value="">-- Bấm vào đây để chọn khách hàng thành viên --</option>
                            <c:forEach items="${danhSachKhachHang}" var="kh">
                                <option value="${kh.sdt}">
                                    ${kh.hoTen} • SĐT: ${kh.sdt} • (${kh.diemTichLuy} điểm)
                                </option>
                            </c:forEach>
                        </select>
                    </div>

                    <!-- FORM TẠO NHANH KHÁCH HÀNG MỚI TẠI QUẦY -->
                    <div id="quickCustomerBox" style="display:none; background:#fff1f2; border:1px solid #fecdd3; border-radius:10px; padding:12px; margin-bottom:12px;">
                        <div style="font-weight:700; color:#e11d48; font-size:12px; margin-bottom:8px; display:flex; justify-content:space-between; align-items:center;">
                            <span><i class="fa-solid fa-address-card" style="margin-right:6px;"></i> ĐĂNG KÝ THÀNH VIÊN MỚI TẠI QUẦY</span>
                            <span style="cursor:pointer; color:#94a3b8; font-size:14px; font-weight:bold;" onclick="toggleQuickCreateCustomer()">✕</span>
                        </div>
                        <div style="display:grid; grid-template-columns: 1fr 1fr; gap:8px; margin-bottom:8px;">
                            <div>
                                <label style="font-size:11px; font-weight:700; color:#475569; display:block; margin-bottom:3px;">HỌ VÀ TÊN *</label>
                                <input type="text" id="quickCustName" class="member-input" style="height:34px; background:#fff; width:100%; box-sizing:border-box;" placeholder="VD: Nguyễn Văn A">
                            </div>
                            <div>
                                <label style="font-size:11px; font-weight:700; color:#475569; display:block; margin-bottom:3px;">SỐ ĐIỆN THOẠI *</label>
                                <input type="text" id="quickCustPhone" class="member-input" style="height:34px; background:#fff; width:100%; box-sizing:border-box;" placeholder="VD: 0987654321">
                            </div>
                        </div>
                        <div style="display:flex; justify-content:flex-end; gap:8px;">
                            <button type="button" class="btn btn-sm btn-ghost" onclick="toggleQuickCreateCustomer()">Hủy</button>
                            <button type="button" class="btn btn-sm btn-pink" onclick="submitQuickCreateCustomer()">
                                <i class="fa-solid fa-check" style="margin-right:4px;"></i> Lưu & Chọn luôn
                            </button>
                        </div>
                    </div>

                    <!-- KẾT QUẢ THÀNH VIÊN ĐƯỢC CHỌN -->
                    <div class="member-result-card" id="memberResultCard">
                        <div style="display:flex; justify-content:space-between; align-items:center;">
                            <div>
                                <div style="display:flex; align-items:center; gap:8px;">
                                    <strong id="memberFoundName" style="color:#0f172a; font-size:14px;">Nguyễn Văn A</strong>
                                    <span id="memberFoundPhoneBadge" style="background:#e0f2fe; color:#0369a1; font-size:11px; font-weight:700; padding:2px 8px; border-radius:99px;">0912345678</span>
                                </div>
                                <div style="font-size:12px; color:#64748b; margin-top:3px;">
                                    Điểm tích lũy: <strong id="memberFoundPoints" style="color:#16a34a; font-size:14px;">0</strong> điểm
                                </div>
                            </div>
                            <div style="text-align:right;">
                                <label style="display:flex; align-items:center; gap:6px; cursor:pointer; font-weight:600; color:#e11d48; font-size:12.5px;">
                                    <input type="checkbox" id="chkUsePoints" onchange="toggleUsePoints(this.checked)">
                                    Dùng điểm giảm giá
                                </label>
                                <button type="button" onclick="clearSelectedCustomer()" style="border:none; background:none; color:#94a3b8; font-size:11px; cursor:pointer; text-decoration:underline; margin-top:3px;">
                                    Bỏ chọn (Khách lẻ)
                                </button>
                            </div>
                        </div>
                    </div>

                    <!-- NẾU LÀ KHÁCH CHƯA TỒN TẠI -->
                    <div id="newMemberBox" style="display:none; margin-top:10px; background:#fffbeb; border:1px solid #fef3c7; border-radius:8px; padding:10px;">
                        <div style="font-size:12px; color:#d97706; margin-bottom:6px;">
                            <i class="fa-solid fa-info-circle"></i> Số điện thoại chưa có trên hệ thống! Nhập tên để đăng ký thành viên:
                        </div>
                        <div style="display:flex; gap:6px;">
                            <input type="text" id="newMemberName" class="member-input" style="background:#fff; height:34px;"
                                   placeholder="Nhập Họ tên khách hàng...">
                            <button type="button" class="btn btn-sm btn-pink" onclick="createCustomerFromNewBox()">Lưu</button>
                        </div>
                    </div>
                </div>
            </div>

            <!-- CỘT PHẢI: KHUYẾN MÃI -> TỔNG KẾT -> PHƯƠNG THỨC THANH TOÁN -->
            <div class="right-col">
                <div class="checkout-card" style="border-top: 4px solid #e11d48;">
                    <!-- 1. MÃ GIẢM GIÁ / KHUYẾN MÃI TẠI QUẦY (ĐƯA LÊN TRƯỚC) -->
                    <div style="padding:14px; background:#f8fafc; border:1px dashed #cbd5e1; border-radius:10px; margin-bottom:16px;">
                        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:8px;">
                            <span style="font-size:12.5px; font-weight:800; color:#0f172a;">
                                1. MÃ GIẢM GIÁ / KHUYẾN MÃI
                            </span>
                            <span style="font-size:11px; color:#64748b;">Áp dụng trước khi tính tiền</span>
                        </div>

                        <c:if test="${not empty activeVouchers}">
                            <div id="bestVoucherSuggestBar" style="display:none; align-items:center; justify-content:space-between; gap:8px; padding:8px 12px; margin-bottom:10px; border-radius:8px; background:#ecfdf5; border:1px solid #10b981; font-size:12.5px; color:#065f46;">
                                <span id="bestVoucherSuggestText"></span>
                                <button type="button" id="btnApplyBestVoucher" onclick="applySuggestedBestVoucher()"
                                        style="border:none; background:#10b981; color:#fff; font-weight:700; font-size:11.5px; padding:5px 10px; border-radius:6px; cursor:pointer; white-space:nowrap;">
                                    Áp dụng ngay
                                </button>
                            </div>
                            <div id="voucherDropdown" class="v-dropdown">
                                <button type="button" id="voucherTriggerBtn" class="v-trigger" onclick="toggleVoucherDropdown(event)">
                                    <span id="voucherTriggerLabel" class="v-trigger-label placeholder">-- Chọn chương trình khuyến mãi --</span>
                                    <span class="v-trigger-right">
                                        <span id="voucherAvailBadge" class="v-avail-badge"></span>
                                        <span class="v-caret">&#9662;</span>
                                    </span>
                                </button>

                                <div id="voucherDropdownMenu" class="v-menu">
                                    <c:if test="${not empty ageVouchers}">
                                        <div class="v-group">
                                            <div class="v-group-header">
                                                <span>Theo độ tuổi</span>
                                                <span class="v-group-sub">Trẻ em / U22 / Cao tuổi</span>
                                            </div>
                                            <c:forEach items="${ageVouchers}" var="km">
                                                <div class="v-item ${!km.suatHopLe ? 'disabled' : ''}"
                                                     data-code="${km.maCode}"
                                                     data-name="${km.tenKM}"
                                                     data-pct="${km.phanTram}"
                                                     data-suat-ok="${km.suatHopLe}"
                                                     data-reason="${km.invalidReason}"
                                                     data-min-order="${km.donToiThieu}"
                                                     data-min-tickets="${km.soVeToiThieu}"
                                                     data-has-age="true"
                                                     onclick="onSelectVoucherItem(this)">
                                                    <div class="v-item-info">
                                                        <div class="v-item-top">
                                                            <span class="v-item-name">${km.tenKM}</span>
                                                            <span class="v-item-code">${km.maCode}</span>
                                                        </div>
                                                        <c:if test="${km.tuoiToiThieu != null || km.tuoiToiDa != null}">
                                                            <div class="v-item-meta">Áp dụng: ${km.tuoiToiThieu != null ? km.tuoiToiThieu : '0'}–${km.tuoiToiDa != null ? km.tuoiToiDa : '99'} tuổi</div>
                                                        </c:if>
                                                        <div class="v-item-reason" style="${km.suatHopLe ? 'display:none;' : ''}">Không áp dụng: ${km.invalidReason}</div>
                                                    </div>
                                                    <span class="v-item-pct">-${km.phanTram}%</span>
                                                </div>
                                            </c:forEach>
                                        </div>
                                    </c:if>

                                    <c:if test="${not empty timeVouchers}">
                                        <div class="v-group">
                                            <div class="v-group-header">
                                                <span>Theo khung giờ / Thứ trong tuần</span>
                                                <span class="v-group-sub">Suất chiếu phù hợp</span>
                                            </div>
                                            <c:forEach items="${timeVouchers}" var="km">
                                                <div class="v-item ${!km.suatHopLe ? 'disabled' : ''}"
                                                     data-code="${km.maCode}"
                                                     data-name="${km.tenKM}"
                                                     data-pct="${km.phanTram}"
                                                     data-suat-ok="${km.suatHopLe}"
                                                     data-reason="${km.invalidReason}"
                                                     data-min-order="${km.donToiThieu}"
                                                     data-min-tickets="${km.soVeToiThieu}"
                                                     data-has-age="false"
                                                     onclick="onSelectVoucherItem(this)">
                                                    <div class="v-item-info">
                                                        <div class="v-item-top">
                                                            <span class="v-item-name">${km.tenKM}</span>
                                                            <span class="v-item-code">${km.maCode}</span>
                                                        </div>
                                                        <div class="v-item-reason" style="${km.suatHopLe ? 'display:none;' : ''}">Không áp dụng: ${km.invalidReason}</div>
                                                    </div>
                                                    <span class="v-item-pct">-${km.phanTram}%</span>
                                                </div>
                                            </c:forEach>
                                        </div>
                                    </c:if>

                                    <c:if test="${not empty generalVouchers}">
                                        <div class="v-group">
                                            <div class="v-group-header">
                                                <span>Ưu đãi chung</span>
                                                <span class="v-group-sub">Toàn thời gian</span>
                                            </div>
                                            <c:forEach items="${generalVouchers}" var="km">
                                                <div class="v-item ${!km.suatHopLe ? 'disabled' : ''}"
                                                     data-code="${km.maCode}"
                                                     data-name="${km.tenKM}"
                                                     data-pct="${km.phanTram}"
                                                     data-suat-ok="${km.suatHopLe}"
                                                     data-reason="${km.invalidReason}"
                                                     data-min-order="${km.donToiThieu}"
                                                     data-min-tickets="${km.soVeToiThieu}"
                                                     data-has-age="false"
                                                     onclick="onSelectVoucherItem(this)">
                                                    <div class="v-item-info">
                                                        <div class="v-item-top">
                                                            <span class="v-item-name">${km.tenKM}</span>
                                                            <span class="v-item-code">${km.maCode}</span>
                                                        </div>
                                                        <div class="v-item-reason" style="${km.suatHopLe ? 'display:none;' : ''}">Không áp dụng: ${km.invalidReason}</div>
                                                    </div>
                                                    <span class="v-item-pct">-${km.phanTram}%</span>
                                                </div>
                                            </c:forEach>
                                        </div>
                                    </c:if>
                                </div>
                            </div>
                        </c:if>

                        <div style="display:flex; gap:8px; align-items:center; margin-bottom:8px;">
                            <input type="text" id="voucherCodeInput" class="member-input"
                                   style="flex:1; height:38px; background:#fff; text-transform:uppercase; font-weight:700; letter-spacing:0.5px;"
                                   placeholder="Nhập mã (VD: U22_STUDENT, KID_10)...">
                            <button type="button" id="btnApplyVoucher" class="btn btn-pink"
                                    style="height:38px; padding:0 16px; font-size:12.5px; font-weight:700; white-space:nowrap;"
                                    onclick="applyVoucherCode()">
                                Áp dụng
                            </button>
                            <button type="button" id="btnRemoveVoucher" class="btn btn-outline"
                                    style="display:none; height:38px; padding:0 12px; font-size:12px; color:#dc2626; border-color:#fecaca; white-space:nowrap;"
                                    onclick="removeVoucher()">
                                Gỡ mã
                            </button>
                        </div>

                        <div id="ageVoucherFieldsWrap" style="display:none; margin-top:6px;">
                            <div id="eligibleTicketsWrap" style="background:#fff; border:1px solid var(--border-strong); border-radius:8px; padding:8px 10px; box-sizing:border-box;">
                                <div style="display:flex; align-items:center; justify-content:space-between; margin-bottom:6px;">
                                    <span style="font-size:11.5px; font-weight:700; color:#475569;">
                                        Chọn vé áp dụng ưu đãi:
                                    </span>
                                    <span id="eligibleTicketsTotalLabel" style="font-size:11.5px; color:#e11d48; font-weight:700;">1 / 1 vé</span>
                                </div>
                                <div id="eligibleSeatsList" style="display:flex; flex-direction:column; gap:5px; max-height:150px; overflow-y:auto;"></div>
                            </div>
                        </div>

                        <div id="voucherStatusMsg" style="display:none; margin-top:8px; font-size:12px; font-weight:600; padding:8px 10px; border-radius:8px;"></div>
                    </div>

                    <!-- 2. TỔNG KẾT TIỀN ĐƠN HÀNG (SAU GIẢM GIÁ) -->
                    <div class="order-sum-box" style="margin-bottom:18px;">
                        <div class="sum-line">
                            <span>Tạm tính tiền vé:</span>
                            <span id="sumTicket">0 đ</span>
                        </div>
                        <div class="sum-line">
                            <span>Tạm tính combo:</span>
                            <span id="sumCombo">0 đ</span>
                        </div>
                        <div class="sum-line" id="discountRow" style="display:none; color:#16a34a;">
                            <span id="discountLabel">Giảm giá:</span>
                            <span id="sumDiscount">-0 đ</span>
                        </div>
                        <div class="sum-line total">
                            <span>TỔNG THANH TOÁN:</span>
                            <span id="sumGrandTotal">0 đ</span>
                        </div>
                    </div>

                    <!-- 3. PHƯƠNG THỨC THANH TOÁN -->
                    <div class="card-heading">
                        <span>💳 2. PHƯƠNG THỨC THANH TOÁN</span>
                    </div>

                    <!-- TABS -->
                    <div class="pay-tabs">
                        <div class="pay-tab-btn active" onclick="switchPayTab('cash')">
                            <i class="fa-solid fa-money-bill-wave"></i>
                            Tiền mặt
                        </div>
                        <div class="pay-tab-btn" onclick="switchPayTab('vietqr')">
                            <i class="fa-solid fa-qrcode"></i>
                            Chuyển khoản QR
                        </div>
                        <div class="pay-tab-btn" onclick="switchPayTab('card')">
                            <i class="fa-solid fa-credit-card"></i>
                            Thẻ POS
                        </div>
                    </div>

                    <!-- TAB 1: TIỀN MẶT -->
                    <div class="pay-tab-content active" id="tabContent_cash">
                        <label style="font-size:12px; font-weight:700; color:#475569; display:block; margin-bottom:6px;">
                            TIỀN KHÁCH ĐƯA (VND)
                        </label>
                        <input type="text" id="inputCashGiven" class="member-input"
                               style="font-size:18px; font-weight:700; color:#0f172a; height:46px;"
                               placeholder="Nhập số tiền khách đưa..."
                               oninput="handleCashInput(this.value)">

                        <!-- Nút tiền nhanh -->
                        <div class="quick-cash-grid">
                            <button type="button" class="quick-cash-btn" onclick="setExactCash()">Đúng số tiền</button>
                            <button type="button" class="quick-cash-btn" onclick="setCashAmount(100000)">100.000 đ</button>
                            <button type="button" class="quick-cash-btn" onclick="setCashAmount(200000)">200.000 đ</button>
                            <button type="button" class="quick-cash-btn" onclick="setCashAmount(300000)">300.000 đ</button>
                            <button type="button" class="quick-cash-btn" onclick="setCashAmount(500000)">500.000 đ</button>
                            <button type="button" class="quick-cash-btn" onclick="setCashAmount(1000000)">1.000.000 đ</button>
                        </div>

                        <!-- Tiền thối lại -->
                        <div class="change-return-box">
                            <span style="font-size:13px; font-weight:700; color:#166534;">TIỀN THỐI LẠI:</span>
                            <span class="val" id="txtChangeReturn">0 đ</span>
                        </div>
                    </div>

                    <!-- TAB 2: CHUYỂN KHOẢN VIETQR -->
                    <div class="pay-tab-content" id="tabContent_vietqr">
                        <div class="qr-display-box">
                            <img id="vietQrImg" src="" alt="Mã VietQR" class="qr-img">
                            <div style="font-size:13px; font-weight:700; color:#0f172a;">QUÉT MÃ ĐỂ THANH TOÁN</div>
                            <div style="font-size:12px; color:#64748b; margin-top:2px;">
                                Ngân hàng: <strong>MBBank</strong> • STK: <strong>0912345678</strong>
                            </div>
                            <div style="font-size:12px; color:#e11d48; margin-top:2px;">
                                Nội dung CK: <strong id="txtQrMemo">CINEMAX</strong>
                            </div>
                        </div>
                        <div style="margin-top:14px; padding:12px 14px; background:#fff1f2; border:1px solid #fecdd3; border-radius:10px; text-align:left;">
                            <label style="display:flex; align-items:center; gap:8px; cursor:pointer; font-size:13px; font-weight:700; color:#9f1239;">
                                <input type="checkbox" id="chkQrReceived" style="width:18px; height:18px; accent-color:#e11d48; cursor:pointer;">
                                <span>Xác nhận đã nhận đủ tiền chuyển khoản trong tài khoản</span>
                            </label>
                            <div style="font-size:11.5px; color:#64748b; margin-top:3px; margin-left:26px;">
                                Nhân viên vui lòng kiểm tra app/biến động số dư trước khi xác nhận.
                            </div>
                        </div>
                    </div>

                    <!-- TAB 3: THẺ NGÂN HÀNG -->
                    <div class="pay-tab-content" id="tabContent_card">
                        <div style="background:#f8fafc; border:1px solid #e2e8f0; border-radius:10px; padding:16px;">
                            <label style="font-size:12px; font-weight:700; color:#475569; display:block; margin-bottom:6px;">
                                MÃ CHUẨN CHI / GIAO DỊCH POS
                            </label>
                            <input type="text" id="cardAuthCode" class="member-input"
                                   placeholder="Nhập mã chuẩn chi từ bill POS (VD: 048291)...">
                            <div style="font-size:11px; color:#64748b; margin-top:6px;">
                                Vui lòng quẹt thẻ khách trên thiết bị POS của ngân hàng trước khi xác nhận.
                            </div>
                        </div>
                        <div style="margin-top:14px; padding:12px 14px; background:#eff6ff; border:1px solid #bfdbfe; border-radius:10px; text-align:left;">
                            <label style="display:flex; align-items:center; gap:8px; cursor:pointer; font-size:13px; font-weight:700; color:#1e40af;">
                                <input type="checkbox" id="chkCardReceived" style="width:18px; height:18px; accent-color:#2563eb; cursor:pointer;">
                                <span>Xác nhận giao dịch quẹt thẻ trên máy POS đã thành công</span>
                            </label>
                        </div>
                    </div>

                    <!-- NÚT XÁC NHẬN THANH TOÁN & LƯU ĐƠN CHỜ THANH TOÁN -->
                    <div style="display:flex; gap:12px; margin-top:20px;">
                        <button type="button" id="btnSavePending" ${caDangMo == null ? 'disabled' : ''} class="btn btn-outline"
                                style="flex:1; height:48px; font-weight:700; border-color:#f59e0b; color:#d97706; background:#fffbeb; border-radius:10px; font-size:13px; ${caDangMo == null ? 'opacity:0.5; cursor:not-allowed;' : ''}"
                                onclick="savePendingOrder()" title="Lưu tạm hóa đơn chưa thu tiền để giữ chỗ">
                            <i class="fa-solid fa-hourglass-half" style="margin-right:6px;"></i> Lưu chờ thanh toán
                        </button>
                        <button type="button" class="btn-checkout-submit" ${caDangMo == null ? 'disabled' : ''}
                                style="flex:1.6; margin-top:0; ${caDangMo == null ? 'opacity:0.5; cursor:not-allowed;' : ''}" onclick="executeCheckout()">
                            <i class="fa-solid fa-check"></i> XÁC NHẬN THANH TOÁN (F9)
                        </button>
                    </div>
                </div>
            </div>
        </div>
    </main>
</div>

<!-- MODAL HÓA ĐƠN K80 HOÀN TẤT -->
<div class="modal-overlay <c:if test="${isCompleted}">active</c:if>" id="completedReceiptModal">
    <div class="modal-receipt">
        <button type="button" class="btn-close-modal" onclick="closeReceiptModal()" 
                style="position:absolute; top:14px; right:14px; border:none; background:#f1f5f9; width:32px; height:32px; border-radius:50%; cursor:pointer; font-size:16px; font-weight:700; color:#64748b; display:flex; align-items:center; justify-content:center; z-index:10;" title="Đóng">✕</button>
        <div class="receipt-body" id="printableReceipt">
            <div class="receipt-cinema-name">CINEMAX CINEMA</div>
            <div class="receipt-sub">Tầng 5, TTTM Vincom Center • Hotline: 1900 6868</div>
            <div class="receipt-sub" style="margin-bottom:8px;">--- PHIẾU VÉ & HÓA ĐƠN K80 ---</div>

            <div class="receipt-divider"></div>

            <div class="receipt-row">
                <span>Số HĐ:</span>
                <strong id="k80Code">#HD${hoaDon != null ? hoaDon.maDatVe : '00'}</strong>
            </div>
            <div class="receipt-row">
                <span>Ngày in:</span>
                <span id="k80Date">${hoaDon != null ? hoaDon.ngayDatFormatted : ''}</span>
            </div>
            <div class="receipt-row">
                <span>Nhân viên:</span>
                <span id="k80Cashier">${hoaDon != null && hoaDon.tenThuNgan != null ? hoaDon.tenThuNgan : 'Nhân viên'}</span>
            </div>
            <div class="receipt-row">
                <span>Khách hàng:</span>
                <span id="k80Customer">${hoaDon != null ? hoaDon.tenKhachHang : 'Khách vãng lai'}<c:if test="${hoaDon != null && not empty hoaDon.sdtKhachHang}"> (${hoaDon.sdtKhachHang})</c:if></span>
            </div>
            <div class="receipt-row">
                <span>Hình thức:</span>
                <span id="k80Method">${hoaDon != null ? hoaDon.phuongThuc : 'Tiền mặt'}</span>
            </div>

            <div class="receipt-divider"></div>

            <!-- DANH SÁCH VÉ TRONG HÓA ĐƠN -->
            <div id="k80TicketsSection" <c:if test="${hoaDon != null && empty hoaDon.danhSachVe}">style="display:none;"</c:if>>
                <div style="font-weight:700; margin-bottom:6px; font-size:12px; text-transform:uppercase;">
                    🎬 CHI TIẾT VÉ XEM PHIM
                </div>
                <div id="k80TicketsContainer">
                    <c:if test="${not empty hoaDon.danhSachVe}">
                        <c:set var="firstK80Ve" value="${hoaDon.danhSachVe[0]}"/>
                        <div style="margin-bottom:6px;">
                            <div style="font-weight:700; font-size:12px;">${firstK80Ve.tenPhim}</div>
                            <div style="font-size:11px; color:#475569; margin-bottom:4px;">
                                Suất: <strong>${firstK80Ve.gioChieu}</strong> • ${firstK80Ve.ngayChieu} | Phòng: ${firstK80Ve.tenPhong}
                            </div>
                            <c:forEach items="${hoaDon.danhSachVe}" var="v">
                                <div class="receipt-row">
                                    <span>Vé <strong style="font-family:monospace;">#VE${v.maVe}</strong> • Ghế <strong>${v.tenGhe}</strong></span>
                                    <span>${v.giaVeFormatted}</span>
                                </div>
                            </c:forEach>
                        </div>
                    </c:if>
                </div>
            </div>

            <!-- DANH SÁCH COMBO -->
            <div id="k80ComboWrapper" <c:if test="${empty hoaDon.danhSachChiTiet}">style="display:none;"</c:if>>
                <div style="font-weight:700; margin-top:10px; margin-bottom:6px; font-size:12px; text-transform:uppercase;">
                    🍿 COMBO BẮP NƯỚC (F&B)
                </div>
                <div id="k80CombosContainer">
                    <c:forEach items="${hoaDon.danhSachChiTiet}" var="c">
                        <div class="receipt-row">
                            <span><strong>${c.soLuong}x</strong> ${c.tenCombo}</span>
                            <span>${c.thanhTienFormatted}</span>
                        </div>
                    </c:forEach>
                </div>
            </div>

            <div class="receipt-divider"></div>

            <div class="receipt-row" id="k80SubtotalRow">
                <span>Tạm tính:</span>
                <span id="k80Subtotal">${hoaDon != null ? hoaDon.tongTienFormatted : '0 đ'}</span>
            </div>
            <div class="receipt-row" id="k80DiscountRow" style="color:#16a34a; ${hoaDon != null && hoaDon.tienGiam != null && hoaDon.tienGiam > 0 ? '' : 'display:none;'}">
                <span>Giảm giá:</span>
                <span id="k80Discount">-${hoaDon != null && hoaDon.tienGiam != null ? hoaDon.tienGiam : 0} đ</span>
            </div>
            <div class="receipt-row grand-total">
                <span>TỔNG CỘNG:</span>
                <span id="k80Total">${hoaDon != null ? hoaDon.tongTienFormatted : '0 đ'}</span>
            </div>

            <div class="receipt-barcode">
                <div style="text-align:center; margin:6px 0;">
                    <!-- Mã vạch Code 128 vẽ bằng SVG vector, máy quét và camera quét phát ăn ngay -->
                    <svg id="k80BarcodeSvg" style="max-width:100%; height:42px; margin:2px auto; display:block;"></svg>
                </div>
                <div style="font-size:11px; margin-top:2px; font-weight:700; color:#334155; font-family:monospace;" id="k80BarcodeText">CINEMAX-HD${hoaDon != null ? hoaDon.maDatVe : '00'}</div>
                <div style="font-size:10.5px; font-weight:700; color:#475569; margin-top:2px;">MÃ HÓA ĐƠN (Tra cứu &amp; nhận bắp nước tại quầy)</div>
                <div style="font-size:11.5px; font-weight:700; margin-top:6px;">
                    Cảm ơn quý khách &amp; Hẹn gặp lại!
                </div>
            </div>

            <!-- PHẦN MÔ PHỎNG CUỐNG VÉ RỜI CHO TỪNG KHÁCH -->
            <div id="k80TicketStubsSection" style="margin-top:14px;" <c:if test="${empty hoaDon.danhSachVe}">style="display:none;"</c:if>>
                <div style="text-align:center; font-size:10.5px; color:#64748b; border-top:1.5px dashed #64748b; padding-top:8px; margin-bottom:10px; font-weight:700; letter-spacing:0.5px;">
                    ✂ -------- PHẦN VÉ VÀO RẠP (TÁCH RỜI TỪNG VÉ) --------
                </div>
                <div id="k80TicketStubsContainer">
                    <c:set var="totalK80Tickets" value="${not empty hoaDon.danhSachVe ? hoaDon.danhSachVe.size() : 0}"/>
                    <c:forEach items="${hoaDon.danhSachVe}" var="v" varStatus="st">
                        <div style="border:1.5px dashed #64748b; border-radius:8px; padding:10px 12px; margin-bottom:10px; background:#ffffff; page-break-inside:avoid; break-inside:avoid;">
                            <div style="display:flex; justify-content:space-between; align-items:center; border-bottom:1px dotted #cbd5e1; padding-bottom:4px; margin-bottom:6px;">
                                <span style="font-size:11px; font-weight:800; color:#0f172a;">CINEMAX • ${totalK80Tickets > 1 ? 'VÉ XEM PHIM ('.concat(st.count).concat('/').concat(totalK80Tickets).concat(')') : 'VÉ XEM PHIM'}</span>
                                <span style="font-size:11px; font-weight:800; color:#e11d48; font-family:monospace;">#VE${v.maVe}</span>
                            </div>
                            <div style="font-size:13px; font-weight:800; color:#0f172a; margin-bottom:4px;">${v.tenPhim}</div>
                            <div class="receipt-row">
                                <span>Ngày: <strong>${v.ngayChieu}</strong></span>
                                <span>Giờ: <strong style="font-size:13px;">${v.gioChieu}</strong></span>
                            </div>
                            <div class="receipt-row">
                                <span>Phòng: <strong>${v.tenPhong}</strong></span>
                                <span>Số HĐ: <strong>#HD${hoaDon.maDatVe}</strong></span>
                            </div>
                            <div class="receipt-row" style="align-items:center; margin-top:4px; padding-top:4px; border-top:1px dotted #e2e8f0;">
                                <span>Ghế: <strong style="font-size:16px; color:#e11d48;">${v.tenGhe}</strong></span>
                                <span>Giá: <strong>${v.giaVeFormatted}</strong></span>
                            </div>
                            <div style="text-align:center; margin-top:6px; padding-top:6px; border-top:1px dotted #cbd5e1;">
                                <svg class="k80-ticket-barcode" data-code="VE${v.maVe}" style="max-width:100%; height:34px; margin:0 auto; display:block;"></svg>
                                <div style="font-size:10.5px; font-family:monospace; font-weight:700; color:#334155;">VE${v.maVe}</div>
                            </div>
                            <c:if test="${not empty hoaDon.danhSachChiTiet}">
                                <div style="font-size:10px; color:#b45309; text-align:center; margin-top:4px; font-weight:700;">* Nhận bắp nước theo Hóa đơn #HD${hoaDon.maDatVe}</div>
                            </c:if>
                            <div style="font-size:9.5px; color:#64748b; text-align:center; margin-top:3px;">
                                Có mặt trước giờ chiếu 15-30p • Chỉ có giá trị cho 01 khách
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </div>
        </div>

        <div class="modal-actions">
            <button type="button" class="btn btn-ghost" onclick="closeReceiptModal()" title="Đóng cửa sổ mô phỏng">
                <i class="fa-solid fa-xmark" style="margin-right:5px;"></i> Đóng
            </button>
            <a href="${pageContext.request.contextPath}/ban-ve" class="btn btn-ghost" onclick="clearCartSession()" title="Tạo đơn vé mới">
                <i class="fa-solid fa-plus" style="margin-right:5px;"></i> Bán đơn mới
            </a>
            <a href="${pageContext.request.contextPath}/hoa-don" class="btn btn-outline" style="text-decoration:none;" title="Đi đến danh sách hóa đơn">
                <i class="fa-solid fa-receipt" style="margin-right:5px;"></i> QL Hóa đơn
            </a>
            <button type="button" class="btn btn-pink" onclick="window.print()" title="In phiếu K80 ra máy in nhiệt">
                <i class="fa-solid fa-print" style="margin-right:5px;"></i> In HĐ (K80)
            </button>
        </div>
    </div>
</div>

<script>
    const CHECKOUT_STATE = {
        selectedSeats: [],
        selectedCombos: {},
        currentMethod: 'Tiền mặt',
        ticketTotal: 0,
        comboTotal: 0,
        discount: 0,
        pointDiscount: 0,
        voucherDiscount: 0,
        maKM: null,
        voucherCode: null,
        grandTotal: 0,
        customer: null,
        maSuat: ${selectedSuat != null ? selectedSuat.maSuat : 0}
    };

    document.addEventListener('DOMContentLoaded', function () {
        const isCompletedPage = ${isCompleted == true ? 'true' : 'false'};
        if (isCompletedPage) {
            CHECKOUT_STATE.isPaid = true;
            clearCartSession();
        } else {
            sessionStorage.removeItem('pos_is_paid');
            sessionStorage.setItem('pos_active_url', window.location.pathname + window.location.search);
            if (CHECKOUT_STATE.maSuat) {
                sessionStorage.setItem('pos_ma_suat', String(CHECKOUT_STATE.maSuat));
            }
        }

        loadDataFromSession();
        updateTotals();
        refreshVoucherDropdownAvailability();
        updateVietQr();

        if (!isCompletedPage) {
            restoreCheckoutDraft();
            bindCheckoutDraftListeners();
        }

        // Đóng modal khi bấm ra ngoài vùng xám
        const modal = document.getElementById('completedReceiptModal');
        if (modal) {
            modal.addEventListener('click', function(e) {
                if (e.target === this) {
                    closeReceiptModal();
                }
            });
        }

        // Phím tắt F9 để thanh toán, Escape để đóng modal mô phỏng K80
        document.addEventListener('keydown', function (e) {
            if (e.key === 'F9') {
                e.preventDefault();
                executeCheckout();
            } else if (e.key === 'Escape') {
                closeReceiptModal();
            }
        });
    });

    function saveCheckoutDraft() {
        if (CHECKOUT_STATE.isPaid) return;
        try {
            const memberPhoneEl = document.getElementById('memberPhone');
            const newNameEl = document.getElementById('newMemberName');
            const chkPtsEl = document.getElementById('chkUsePoints');
            const voucherInputEl = document.getElementById('voucherCodeInput');
            const cashInputEl = document.getElementById('inputCashGiven');
            const chkQrEl = document.getElementById('chkQrReceived');
            const cardCodeEl = document.getElementById('cardAuthCode');
            const chkCardEl = document.getElementById('chkCardReceived');

            const draft = {
                maSuat: String(CHECKOUT_STATE.maSuat || ''),
                customerPhone: (CHECKOUT_STATE.customer && CHECKOUT_STATE.customer.sdt)
                    ? CHECKOUT_STATE.customer.sdt
                    : (memberPhoneEl ? memberPhoneEl.value.trim() : ''),
                newMemberName: newNameEl ? newNameEl.value.trim() : '',
                chkUsePoints: !!(chkPtsEl && chkPtsEl.checked),
                voucherCode: CHECKOUT_STATE.voucherCode || (voucherInputEl ? voucherInputEl.value.trim() : ''),
                eligibleSeatIds: Array.from(document.querySelectorAll('#eligibleSeatsList .chk-eligible-seat:checked'))
                    .map(cb => String(cb.value)),
                currentMethod: CHECKOUT_STATE.currentMethod || 'Tiền mặt',
                cashGiven: cashInputEl ? cashInputEl.value : '',
                chkQrReceived: !!(chkQrEl && chkQrEl.checked),
                cardAuthCode: cardCodeEl ? cardCodeEl.value : '',
                chkCardReceived: !!(chkCardEl && chkCardEl.checked)
            };
            sessionStorage.setItem('pos_checkout_draft', JSON.stringify(draft));
            sessionStorage.setItem('pos_active_url', window.location.pathname + window.location.search);
        } catch (e) {}
    }

    function bindCheckoutDraftListeners() {
        ['memberPhone', 'newMemberName', 'voucherCodeInput', 'cardAuthCode'].forEach(id => {
            const el = document.getElementById(id);
            if (el) el.addEventListener('input', saveCheckoutDraft);
        });
        ['chkQrReceived', 'chkCardReceived'].forEach(id => {
            const el = document.getElementById(id);
            if (el) el.addEventListener('change', saveCheckoutDraft);
        });
        window.addEventListener('pagehide', saveCheckoutDraft);
    }

    function restoreCheckoutDraft() {
        try {
            const raw = sessionStorage.getItem('pos_checkout_draft');
            if (!raw) return;
            const draft = JSON.parse(raw);
            if (!draft || String(draft.maSuat) !== String(CHECKOUT_STATE.maSuat || '')) return;

            if (draft.currentMethod === 'Chuyển khoản (VietQR)') {
                switchPayTab('vietqr');
            } else if (draft.currentMethod === 'Thẻ ngân hàng') {
                switchPayTab('card');
            } else {
                switchPayTab('cash');
            }

            if (draft.cashGiven) {
                const cashEl = document.getElementById('inputCashGiven');
                if (cashEl) {
                    cashEl.value = draft.cashGiven;
                    calculateChange();
                }
            }
            const chkQr = document.getElementById('chkQrReceived');
            if (chkQr) chkQr.checked = !!draft.chkQrReceived;
            const cardCode = document.getElementById('cardAuthCode');
            if (cardCode && draft.cardAuthCode) cardCode.value = draft.cardAuthCode;
            const chkCard = document.getElementById('chkCardReceived');
            if (chkCard) chkCard.checked = !!draft.chkCardReceived;

            const restoreVoucherPart = () => {
                if (!draft.voucherCode) return;
                const vInput = document.getElementById('voucherCodeInput');
                if (vInput) vInput.value = draft.voucherCode;
                if (Array.isArray(draft.eligibleSeatIds) && draft.eligibleSeatIds.length > 0) {
                    const dd = document.getElementById('voucherDropdown');
                    const item = dd ? dd.querySelector('.v-item[data-code="' + draft.voucherCode + '"]') : null;
                    if (item && item.dataset.hasAge === 'true') {
                        updateAgeVoucherFieldsUI(true);
                        const allowSet = new Set(draft.eligibleSeatIds.map(String));
                        document.querySelectorAll('#eligibleSeatsList .chk-eligible-seat').forEach(cb => {
                            cb.checked = allowSet.has(String(cb.value));
                        });
                    }
                }
                applyVoucherCode();
            };

            if (draft.customerPhone) {
                const phoneEl = document.getElementById('memberPhone');
                if (phoneEl) phoneEl.value = draft.customerPhone;
                triggerCustomerLookup(draft.customerPhone, function (found) {
                    if (!found && draft.newMemberName) {
                        const newNameEl = document.getElementById('newMemberName');
                        if (newNameEl) newNameEl.value = draft.newMemberName;
                    }
                    if (found && draft.chkUsePoints) {
                        const chkPts = document.getElementById('chkUsePoints');
                        if (chkPts) {
                            chkPts.checked = true;
                            toggleUsePoints(true);
                        }
                    }
                    restoreVoucherPart();
                });
            } else {
                restoreVoucherPart();
            }
        } catch (e) {
            console.error('Lỗi khôi phục nháp thanh toán:', e);
        }
    }

    function loadDataFromSession() {
        try {
            const seatsStr = sessionStorage.getItem('pos_selected_seats');
            if (seatsStr) {
                CHECKOUT_STATE.selectedSeats = JSON.parse(seatsStr);
            }
            const combosStr = sessionStorage.getItem('pos_selected_combos');
            if (combosStr) {
                CHECKOUT_STATE.selectedCombos = JSON.parse(combosStr);
            }
        } catch (e) {
            console.error(e);
        }

        renderSeatsSummary();
        renderCombosSummary();
    }

    function renderSeatsSummary() {
        const container = document.getElementById('seatsSummaryContainer');
        const txtCount = document.getElementById('txtSeatCount');
        const txtSubtotal = document.getElementById('txtSeatSubtotal');

        if (CHECKOUT_STATE.selectedSeats.length === 0) {
            container.innerHTML = '<div style="color:#94a3b8; font-size:13px; font-style:italic;">Chưa chọn ghế ngồi nào</div>';
            txtCount.textContent = '0';
            txtSubtotal.textContent = '0 đ';
            CHECKOUT_STATE.ticketTotal = 0;
            return;
        }

        let html = '';
        let total = 0;
        txtCount.textContent = CHECKOUT_STATE.selectedSeats.length;

        CHECKOUT_STATE.selectedSeats.forEach(s => {
            const price = parseFloat(s.gia) || 0;
            total += price;
            html += `
                <div class="item-list-row">
                    <div>
                        <span class="seat-tag">\${s.tenGhe}</span>
                        <span style="color:#64748b; font-size:12px;">\${s.loaiGhe || 'Ghế thường'}</span>
                    </div>
                    <strong>\${formatVND(price)}</strong>
                </div>
            `;
        });

        container.innerHTML = html;
        txtSubtotal.textContent = formatVND(total);
        CHECKOUT_STATE.ticketTotal = total;
    }

    function renderCombosSummary() {
        const container = document.getElementById('combosSummaryContainer');
        const txtSubtotal = document.getElementById('txtComboSubtotal');
        const comboKeys = Object.keys(CHECKOUT_STATE.selectedCombos);

        if (comboKeys.length === 0) {
            container.innerHTML = '<div style="color:#94a3b8; font-size:13px; font-style:italic;">Chưa chọn bắp nước / combo</div>';
            txtSubtotal.textContent = '0 đ';
            CHECKOUT_STATE.comboTotal = 0;
            return;
        }

        let html = '';
        let total = 0;

        comboKeys.forEach(k => {
            const c = CHECKOUT_STATE.selectedCombos[k];
            const sub = c.gia * c.soLuong;
            total += sub;
            const badge = c.isProduct
                ? '<span style="font-size:10px; background:#e0f2fe; color:#0369a1; padding:1px 5px; border-radius:4px; margin-right:4px; font-weight:600;">Lẻ</span>'
                : '<span style="font-size:10px; background:#fce7f3; color:#db2777; padding:1px 5px; border-radius:4px; margin-right:4px; font-weight:600;">Combo</span>';
            html += `
                <div class="item-list-row">
                    <div>
                        <strong>\${c.soLuong}x</strong> \${badge}\${c.tenCombo}
                    </div>
                    <strong>\${formatVND(sub)}</strong>
                </div>
            `;
        });

        container.innerHTML = html;
        txtSubtotal.textContent = formatVND(total);
        CHECKOUT_STATE.comboTotal = total;
    }

    function updateTotals() {
        const rawTotal = CHECKOUT_STATE.ticketTotal + CHECKOUT_STATE.comboTotal;
        CHECKOUT_STATE.discount = Math.min(rawTotal, (CHECKOUT_STATE.pointDiscount || 0) + (CHECKOUT_STATE.voucherDiscount || 0));
        CHECKOUT_STATE.grandTotal = Math.max(0, rawTotal - CHECKOUT_STATE.discount);

        document.getElementById('sumTicket').textContent = formatVND(CHECKOUT_STATE.ticketTotal);
        document.getElementById('sumCombo').textContent = formatVND(CHECKOUT_STATE.comboTotal);
        document.getElementById('sumGrandTotal').textContent = formatVND(CHECKOUT_STATE.grandTotal);

        const discountRow = document.getElementById('discountRow');
        const discountLabel = document.getElementById('discountLabel');
        if (CHECKOUT_STATE.discount > 0) {
            discountRow.style.display = 'flex';
            if (CHECKOUT_STATE.voucherDiscount > 0 && CHECKOUT_STATE.pointDiscount > 0) {
                discountLabel.textContent = 'Giảm giá (Voucher ' + CHECKOUT_STATE.voucherCode + ' + Điểm):';
            } else if (CHECKOUT_STATE.voucherDiscount > 0) {
                discountLabel.textContent = 'Giảm giá (Voucher ' + CHECKOUT_STATE.voucherCode + '):';
            } else {
                discountLabel.textContent = 'Giảm giá (Điểm tích lũy):';
            }
            document.getElementById('sumDiscount').textContent = '-' + formatVND(CHECKOUT_STATE.discount);
        } else {
            discountRow.style.display = 'none';
        }

        const cashInput = document.getElementById('inputCashGiven');
        if (cashInput && cashInput.value && cashInput.value.trim().length > 0) {
            calculateChange();
        } else {
            const el = document.getElementById('txtChangeReturn');
            if (el) {
                el.textContent = 'Chưa nhập tiền khách đưa';
                el.style.color = '#64748b';
            }
        }
        updateVietQr();
    }

    function switchPayTab(method) {
        document.querySelectorAll('.pay-tab-btn').forEach(btn => btn.classList.remove('active'));
        document.querySelectorAll('.pay-tab-content').forEach(c => c.classList.remove('active'));

        if (method === 'cash') {
            document.querySelector('.pay-tab-btn:nth-child(1)').classList.add('active');
            document.getElementById('tabContent_cash').classList.add('active');
            CHECKOUT_STATE.currentMethod = 'Tiền mặt';
        } else if (method === 'vietqr') {
            document.querySelector('.pay-tab-btn:nth-child(2)').classList.add('active');
            document.getElementById('tabContent_vietqr').classList.add('active');
            CHECKOUT_STATE.currentMethod = 'Chuyển khoản (VietQR)';
            updateVietQr();
        } else if (method === 'card') {
            document.querySelector('.pay-tab-btn:nth-child(3)').classList.add('active');
            document.getElementById('tabContent_card').classList.add('active');
            CHECKOUT_STATE.currentMethod = 'Thẻ ngân hàng';
        }
        saveCheckoutDraft();
    }

    function handleCashInput(val) {
        calculateChange();
        saveCheckoutDraft();
    }

    function setCashAmount(amt) {
        document.getElementById('inputCashGiven').value = new Intl.NumberFormat('vi-VN').format(amt);
        calculateChange();
        saveCheckoutDraft();
    }

    function setExactCash() {
        setCashAmount(CHECKOUT_STATE.grandTotal);
    }

    function calculateChange() {
        const cashInput = document.getElementById('inputCashGiven');
        const el = document.getElementById('txtChangeReturn');
        if (!cashInput || !el) return;

        const inputVal = cashInput.value.replace(/[^0-9]/g, '');
        if (!inputVal || inputVal.trim() === '') {
            el.textContent = 'Chưa nhập tiền khách đưa';
            el.style.color = '#64748b';
            return;
        }

        const given = parseFloat(inputVal) || 0;
        const change = given - CHECKOUT_STATE.grandTotal;

        if (change >= 0) {
            el.textContent = formatVND(change);
            el.style.color = '#16a34a';
        } else {
            el.textContent = 'Còn thiếu ' + formatVND(Math.abs(change));
            el.style.color = '#dc2626';
        }
    }

    function updateVietQr() {
        const amt = CHECKOUT_STATE.grandTotal;
        const memo = 'CINEMAX ' + CHECKOUT_STATE.maSuat;
        const qrUrl = 'https://api.vietqr.io/image/970422-0912345678-compact.png?amount=' + amt + '&addInfo=' + encodeURIComponent(memo) + '&accountName=RAP%20PHIM%20CINEMAX';
        const img = document.getElementById('vietQrImg');
        if (img) img.src = qrUrl;
        const memoEl = document.getElementById('txtQrMemo');
        if (memoEl) memoEl.textContent = memo;
    }

    function toggleQuickCreateCustomer() {
        const box = document.getElementById('quickCustomerBox');
        if (!box) return;
        if (box.style.display === 'none' || box.style.display === '') {
            box.style.display = 'block';
            const curInput = document.getElementById('memberPhone').value.trim();
            if (curInput && /^[0-9]+$/.test(curInput)) {
                document.getElementById('quickCustPhone').value = curInput;
            }
            document.getElementById('quickCustName').focus();
        } else {
            box.style.display = 'none';
        }
    }

    function onCustomerSelectDropdown(sdt) {
        if (!sdt) {
            clearSelectedCustomer();
            return;
        }
        document.getElementById('memberPhone').value = sdt;
        triggerCustomerLookup(sdt);
    }

    function onCustomerInput(val) {
        if (!val) {
            clearSelectedCustomer();
            return;
        }
        val = val.trim();
        // Nếu người dùng gõ đủ 10 số điện thoại
        if (/^[0-9]{10,11}$/.test(val)) {
            triggerCustomerLookup(val);
        }
    }

    function clearSelectedCustomer() {
        CHECKOUT_STATE.customer = null;
        CHECKOUT_STATE.pointDiscount = 0;
        const resCard = document.getElementById('memberResultCard');
        if (resCard) resCard.style.display = 'none';
        const newBox = document.getElementById('newMemberBox');
        if (newBox) newBox.style.display = 'none';
        const phoneInput = document.getElementById('memberPhone');
        if (phoneInput) phoneInput.value = '';
        const dropdown = document.getElementById('customerDropdownSelect');
        if (dropdown) dropdown.value = '';
        const chk = document.getElementById('chkUsePoints');
        if (chk) chk.checked = false;
        updateTotals();
        saveCheckoutDraft();
    }

    function handlePhoneLookup(phone) {
        if (phone && phone.trim().length >= 10) {
            triggerCustomerLookup(phone);
        }
    }

    function triggerCustomerLookup(customPhone, onDone) {
        const phone = customPhone || document.getElementById('memberPhone').value.trim();
        if (!phone) {
            if (typeof onDone === 'function') onDone(false);
            return;
        }

        fetch('${pageContext.request.contextPath}/thanh-toan?action=checkCustomer&sdt=' + encodeURIComponent(phone))
            .then(res => res.json())
            .then(data => {
                const resCard = document.getElementById('memberResultCard');
                const newBox = document.getElementById('newMemberBox');

                if (data.found) {
                    CHECKOUT_STATE.customer = data;
                    document.getElementById('memberFoundName').textContent = data.hoTen;
                    document.getElementById('memberFoundPoints').textContent = data.diemTichLuy;
                    const badge = document.getElementById('memberFoundPhoneBadge');
                    if (badge) badge.textContent = data.sdt;
                    resCard.style.display = 'block';
                    newBox.style.display = 'none';
                    document.getElementById('memberPhone').value = data.sdt;
                    const dropdown = document.getElementById('customerDropdownSelect');
                    if (dropdown) dropdown.value = data.sdt;
                } else {
                    CHECKOUT_STATE.customer = null;
                    resCard.style.display = 'none';
                    newBox.style.display = 'block';
                    const nameInput = document.getElementById('newMemberName');
                    if (nameInput && !onDone) nameInput.focus();
                }
                if (typeof onDone === 'function') onDone(!!data.found);
                saveCheckoutDraft();
            })
            .catch(err => {
                console.error(err);
                if (typeof onDone === 'function') onDone(false);
            });
    }

    function submitQuickCreateCustomer() {
        const name = document.getElementById('quickCustName').value.trim();
        const phone = document.getElementById('quickCustPhone').value.trim();
        if (!name || !phone) {
            alert('Vui lòng nhập đầy đủ Họ tên và Số điện thoại!');
            return;
        }

        fetch('${pageContext.request.contextPath}/thanh-toan?action=createCustomer&hoTen=' + encodeURIComponent(name) + '&sdt=' + encodeURIComponent(phone))
            .then(res => res.json())
            .then(data => {
                if (data.success) {
                    alert(data.message || 'Thêm khách hàng thành công!');
                    const box = document.getElementById('quickCustomerBox');
                    if (box) box.style.display = 'none';
                    document.getElementById('memberPhone').value = data.sdt;

                    // Thêm ngay khách hàng mới vào dropdown và chọn luôn
                    const dropdown = document.getElementById('customerDropdownSelect');
                    if (dropdown) {
                        const opt = document.createElement('option');
                        opt.value = data.sdt;
                        opt.textContent = data.hoTen + ' • SĐT: ' + data.sdt + ' • (0 điểm)';
                        dropdown.appendChild(opt);
                        dropdown.value = data.sdt;
                    }

                    triggerCustomerLookup(data.sdt);
                } else {
                    alert(data.message || 'Có lỗi xảy ra khi lưu khách hàng!');
                }
            })
            .catch(err => {
                alert('Lỗi kết nối khi tạo khách hàng!');
                console.error(err);
            });
    }

    function createCustomerFromNewBox() {
        const phone = document.getElementById('memberPhone').value.trim();
        const name = document.getElementById('newMemberName').value.trim();
        if (!name || !phone) {
            alert('Vui lòng nhập Họ tên khách hàng!');
            return;
        }
        document.getElementById('quickCustName').value = name;
        document.getElementById('quickCustPhone').value = phone;
        submitQuickCreateCustomer();
    }

    function toggleUsePoints(use) {
        if (!use || !CHECKOUT_STATE.customer) {
            CHECKOUT_STATE.pointDiscount = 0;
        } else {
            // Tính Voucher trước, sau đó dùng điểm giảm tối đa 50% phần tiền còn lại (1 điểm = 1.000đ)
            const rawTotal = CHECKOUT_STATE.ticketTotal + CHECKOUT_STATE.comboTotal;
            const afterVoucher = Math.max(0, rawTotal - (CHECKOUT_STATE.voucherDiscount || 0));
            const maxAllowed = Math.floor(afterVoucher * 0.5);
            const pointValue = (CHECKOUT_STATE.customer.diemTichLuy || 0) * 1000;
            CHECKOUT_STATE.pointDiscount = Math.min(maxAllowed, pointValue);
        }
        updateTotals();
        saveCheckoutDraft();
    }

    function toggleVoucherDropdown(e) {
        if (e) e.stopPropagation();
        const dd = document.getElementById('voucherDropdown');
        if (dd) dd.classList.toggle('open');
    }

    document.addEventListener('click', function(e) {
        const dd = document.getElementById('voucherDropdown');
        if (dd && !dd.contains(e.target)) {
            dd.classList.remove('open');
        }
    });

    function syncSelectedVoucherItemUI(code) {
        const dd = document.getElementById('voucherDropdown');
        const label = document.getElementById('voucherTriggerLabel');
        if (!dd || !label) return;
        const upperCode = (code || '').trim().toUpperCase();
        let matchedItem = null;
        dd.querySelectorAll('.v-item').forEach(item => {
            const isMatch = upperCode && (item.dataset.code || '').toUpperCase() === upperCode;
            item.classList.toggle('selected', !!isMatch);
            if (isMatch) matchedItem = item;
        });
        if (matchedItem) {
            label.textContent = '[' + matchedItem.dataset.code + '] ' + matchedItem.dataset.name + ' (-' + matchedItem.dataset.pct + '%)';
            label.classList.remove('placeholder');
        } else if (!upperCode) {
            label.textContent = '-- Chọn chương trình khuyến mãi --';
            label.classList.add('placeholder');
        }
    }

    function refreshVoucherDropdownAvailability() {
        const dd = document.getElementById('voucherDropdown');
        if (!dd) return;
        const rawTotal = (CHECKOUT_STATE.ticketTotal || 0) + (CHECKOUT_STATE.comboTotal || 0);
        const seatsCount = CHECKOUT_STATE.selectedSeats ? CHECKOUT_STATE.selectedSeats.length : 0;
        let availCount = 0;
        let bestItem = null;
        let bestPct = -1;

        dd.querySelectorAll('.v-item').forEach(item => {
            const oldBest = item.querySelector('.v-best-tag');
            if (oldBest) oldBest.remove();

            const suatOk = item.dataset.suatOk !== 'false';
            const minOrder = parseFloat(item.dataset.minOrder || '0');
            const minTickets = parseInt(item.dataset.minTickets || '1', 10);
            let reason = item.dataset.reason || '';

            if (suatOk) {
                if (minTickets > 1 && seatsCount < minTickets) {
                    reason = 'Cần từ ' + minTickets + ' vé';
                } else if (minOrder > 0 && rawTotal < minOrder) {
                    reason = 'Đơn từ ' + formatVND(minOrder);
                }
            }

            const reasonEl = item.querySelector('.v-item-reason');
            if (!suatOk || reason) {
                item.classList.add('disabled');
                if (reasonEl) {
                    reasonEl.textContent = 'Không áp dụng: ' + reason;
                    reasonEl.style.display = 'block';
                }
            } else {
                item.classList.remove('disabled');
                availCount++;
                if (reasonEl) {
                    reasonEl.textContent = '';
                    reasonEl.style.display = 'none';
                }
                const pct = parseFloat(item.dataset.pct || '0');
                const isAge = item.dataset.hasAge === 'true';
                if (!isAge && pct > bestPct) {
                    bestPct = pct;
                    bestItem = item;
                }
            }
        });

        const badge = document.getElementById('voucherAvailBadge');
        if (badge) {
            badge.textContent = availCount + ' khả dụng';
        }

        const suggestBar = document.getElementById('bestVoucherSuggestBar');
        const suggestText = document.getElementById('bestVoucherSuggestText');
        if (bestItem && bestPct > 0 && rawTotal > 0) {
            const estSave = Math.round(rawTotal * bestPct / 100);
            const topRow = bestItem.querySelector('.v-item-top');
            if (topRow) {
                const tag = document.createElement('span');
                tag.className = 'v-best-tag';
                tag.style.cssText = 'background:#10b981; color:#fff; font-size:10px; font-weight:700; padding:1px 6px; border-radius:99px; margin-left:6px;';
                tag.textContent = 'Tốt nhất';
                topRow.appendChild(tag);
            }
            if (suggestBar && suggestText) {
                suggestBar.dataset.bestCode = bestItem.dataset.code || '';
                suggestText.innerHTML = '💡 Gợi ý giảm nhiều nhất: <strong>' + bestItem.dataset.code + '</strong> (-' + bestPct + '%, tiết kiệm ~<strong>' + formatVND(estSave) + '</strong>)';
                suggestBar.style.display = 'flex';
            }
        } else if (suggestBar) {
            suggestBar.style.display = 'none';
        }
    }

    function applySuggestedBestVoucher() {
        const suggestBar = document.getElementById('bestVoucherSuggestBar');
        const code = suggestBar ? suggestBar.dataset.bestCode : '';
        if (!code) return;
        const dd = document.getElementById('voucherDropdown');
        const item = dd ? dd.querySelector('.v-item[data-code="' + code + '"]') : null;
        if (item) {
            onSelectVoucherItem(item);
        }
    }

    function updateAgeVoucherFieldsUI(hasAgeLimit) {
        const wrap = document.getElementById('ageVoucherFieldsWrap');
        const listEl = document.getElementById('eligibleSeatsList');
        const totalLabel = document.getElementById('eligibleTicketsTotalLabel');
        const seats = CHECKOUT_STATE.selectedSeats || [];
        const seatsCount = seats.length;
        if (!wrap || !listEl) return;
        if (!hasAgeLimit || seatsCount < 2) {
            wrap.style.display = 'none';
            return;
        }

        // Lưu lại các ghế đã tích trước đó (nếu có)
        const prevChecked = new Set(
            Array.from(listEl.querySelectorAll('.chk-eligible-seat:checked')).map(cb => String(cb.value))
        );

        let html = '';
        seats.forEach((s, idx) => {
            const seatId = String(s.maGhe);
            const checked = prevChecked.size > 0 ? prevChecked.has(seatId) : (idx === 0);
            const seatType = s.loaiGhe || 'Thường';
            const seatPrice = parseFloat(s.gia) || 0;
            html += '<label style="display:flex; align-items:center; justify-content:space-between; padding:5px 8px; border-radius:6px; border:1px solid #e2e8f0; background:#f8fafc; cursor:pointer; font-size:12px;">'
                + '<span style="display:flex; align-items:center; gap:7px;">'
                + '<input type="checkbox" class="chk-eligible-seat" value="' + seatId + '" data-price="' + seatPrice + '" ' + (checked ? 'checked' : '')
                + ' style="width:15px; height:15px; accent-color:#e11d48;" onchange="onEligibleSeatChange(this)">'
                + '<strong style="color:#0f172a;">' + (s.tenGhe || seatId) + '</strong>'
                + '<span style="font-size:11px; color:#64748b; background:#e2e8f0; padding:1px 6px; border-radius:4px;">' + seatType + '</span>'
                + '</span>'
                + '<span style="font-weight:700; color:#e11d48;">' + formatVND(seatPrice) + '</span>'
                + '</label>';
        });
        listEl.innerHTML = html;

        const checkedCount = listEl.querySelectorAll('.chk-eligible-seat:checked').length;
        if (totalLabel) totalLabel.textContent = checkedCount + ' / ' + seatsCount + ' vé';
        wrap.style.display = 'block';
    }

    function onEligibleSeatChange(cb) {
        const listEl = document.getElementById('eligibleSeatsList');
        if (!listEl) return;
        const checked = listEl.querySelectorAll('.chk-eligible-seat:checked');
        if (checked.length === 0 && cb) {
            cb.checked = true;
            return;
        }
        const seatsCount = (CHECKOUT_STATE.selectedSeats || []).length;
        const totalLabel = document.getElementById('eligibleTicketsTotalLabel');
        if (totalLabel) totalLabel.textContent = listEl.querySelectorAll('.chk-eligible-seat:checked').length + ' / ' + seatsCount + ' vé';
        if (CHECKOUT_STATE.voucherCode) {
            applyVoucherCode();
        }
    }

    function onSelectVoucherItem(itemEl) {
        if (!itemEl || itemEl.classList.contains('disabled')) return;
        const code = itemEl.dataset.code;
        const hasAge = itemEl.dataset.hasAge === 'true';
        const dd = document.getElementById('voucherDropdown');
        if (dd) dd.classList.remove('open');

        syncSelectedVoucherItemUI(code);
        updateAgeVoucherFieldsUI(hasAge);

        const input = document.getElementById('voucherCodeInput');
        if (input && code) {
            input.value = code;
            applyVoucherCode();
        }
    }

    function applyVoucherCode() {
        const codeInput = document.getElementById('voucherCodeInput');
        const statusEl = document.getElementById('voucherStatusMsg');
        const code = codeInput ? codeInput.value.trim() : '';

        if (!code) {
            showVoucherStatus(false, 'Vui lòng nhập hoặc chọn mã khuyến mãi!');
            if (codeInput) codeInput.focus();
            return;
        }

        const rawTotal = CHECKOUT_STATE.ticketTotal + CHECKOUT_STATE.comboTotal;
        const seatsCount = CHECKOUT_STATE.selectedSeats ? CHECKOUT_STATE.selectedSeats.length : 1;
        const sdt = (CHECKOUT_STATE.customer && CHECKOUT_STATE.customer.sdt)
            ? CHECKOUT_STATE.customer.sdt
            : (document.getElementById('memberPhone') ? document.getElementById('memberPhone').value.trim() : '');
        const namSinh = '';
        const checkedBoxes = document.querySelectorAll('#eligibleSeatsList .chk-eligible-seat:checked');
        let eligibleTickets = seatsCount;
        let eligibleAmount = CHECKOUT_STATE.ticketTotal;
        if (checkedBoxes && checkedBoxes.length > 0 && seatsCount >= 2) {
            eligibleTickets = checkedBoxes.length;
            eligibleAmount = 0;
            checkedBoxes.forEach(cb => {
                eligibleAmount += parseFloat(cb.dataset.price || '0') || 0;
            });
        }

        const url = '${pageContext.request.contextPath}/thanh-toan?action=applyVoucher'
            + '&code=' + encodeURIComponent(code)
            + '&maSuat=' + encodeURIComponent(CHECKOUT_STATE.maSuat)
            + '&sdt=' + encodeURIComponent(sdt)
            + '&namSinh=' + encodeURIComponent(namSinh)
            + '&tongTien=' + encodeURIComponent(rawTotal)
            + '&tienVe=' + encodeURIComponent(CHECKOUT_STATE.ticketTotal)
            + '&seatsCount=' + encodeURIComponent(seatsCount)
            + '&eligibleTickets=' + encodeURIComponent(eligibleTickets)
            + '&eligibleAmount=' + encodeURIComponent(eligibleAmount);

        fetch(url)
            .then(res => res.json())
            .then(data => {
                if (data.success) {
                    CHECKOUT_STATE.maKM = data.maKM;
                    CHECKOUT_STATE.voucherCode = data.maCode;
                    CHECKOUT_STATE.voucherDiscount = parseFloat(data.tienGiam) || 0;
                    syncSelectedVoucherItemUI(data.maCode);
                    updateAgeVoucherFieldsUI(!!data.hasAgeLimit);
                    showVoucherStatus(true, data.message || ('Áp dụng mã ' + data.maCode + ' thành công!'));
                    const btnRemove = document.getElementById('btnRemoveVoucher');
                    if (btnRemove) btnRemove.style.display = 'inline-flex';
                } else {
                    CHECKOUT_STATE.maKM = null;
                    CHECKOUT_STATE.voucherCode = null;
                    CHECKOUT_STATE.voucherDiscount = 0;
                    if (data.message && (data.message.includes('Ngày sinh') || data.message.includes('tuổi'))) {
                        updateAgeVoucherFieldsUI(true);
                    }
                    showVoucherStatus(false, data.message || 'Mã giảm giá không hợp lệ!');
                    const btnRemove = document.getElementById('btnRemoveVoucher');
                    if (btnRemove) btnRemove.style.display = 'none';
                }
                const chkPts = document.getElementById('chkUsePoints');
                if (chkPts && chkPts.checked) toggleUsePoints(true);
                else updateTotals();
                saveCheckoutDraft();
            })
            .catch(err => {
                console.error(err);
                showVoucherStatus(false, 'Lỗi kết nối khi kiểm tra mã giảm giá!');
            });
    }

    function removeVoucher() {
        CHECKOUT_STATE.maKM = null;
        CHECKOUT_STATE.voucherCode = null;
        CHECKOUT_STATE.voucherDiscount = 0;
        const codeInput = document.getElementById('voucherCodeInput');
        if (codeInput) codeInput.value = '';
        syncSelectedVoucherItemUI('');
        const statusEl = document.getElementById('voucherStatusMsg');
        if (statusEl) statusEl.style.display = 'none';
        const btnRemove = document.getElementById('btnRemoveVoucher');
        if (btnRemove) btnRemove.style.display = 'none';
        const eligList = document.getElementById('eligibleSeatsList');
        if (eligList) eligList.innerHTML = '';
        updateAgeVoucherFieldsUI(false);
        const chkPts = document.getElementById('chkUsePoints');
        if (chkPts && chkPts.checked) toggleUsePoints(true);
        else updateTotals();
        saveCheckoutDraft();
    }

    function showVoucherStatus(isSuccess, msg) {
        const statusEl = document.getElementById('voucherStatusMsg');
        if (!statusEl) return;
        statusEl.style.display = 'block';
        if (isSuccess) {
            statusEl.style.background = '#dcfce7';
            statusEl.style.color = '#166534';
            statusEl.style.border = '1px solid #86efac';
            statusEl.innerHTML = '<i class="fa-solid fa-circle-check" style="margin-right:6px;"></i>' + msg;
        } else {
            statusEl.style.background = '#fee2e2';
            statusEl.style.color = '#991b1b';
            statusEl.style.border = '1px solid #fca5a5';
            statusEl.innerHTML = '<i class="fa-solid fa-circle-exclamation" style="margin-right:6px;"></i>' + msg;
        }
    }

    function executeCheckout() {
        const IS_MANAGER_ROLE = ${isManager == true ? 'true' : 'false'};
        if (!'${caDangMo != null ? caDangMo.maCa : ""}') {
            alert(IS_MANAGER_ROLE ? 'Chưa có ca bán hàng đang mở! Vui lòng vào Ca bán hàng để Mở ca trước khi thanh toán.' : 'Cần có ca đang mở cho bạn để giao dịch.');
            return;
        }
        const hasTickets = CHECKOUT_STATE.selectedSeats && CHECKOUT_STATE.selectedSeats.length > 0;
        const hasCombos = Object.values(CHECKOUT_STATE.selectedCombos || {}).some(c => c && c.soLuong > 0);
        if (!hasTickets && !hasCombos) {
            alert('Vui lòng chọn ít nhất 1 ghế ngồi hoặc 1 món bắp nước/combo để thanh toán!');
            return;
        }

        // 1. Kiểm tra tiền khách đưa nếu chọn Tiền mặt
        if (CHECKOUT_STATE.currentMethod === 'Tiền mặt') {
            const cashInput = document.getElementById('inputCashGiven');
            const inputVal = cashInput ? cashInput.value.replace(/[^0-9]/g, '') : '';
            if (!inputVal || inputVal.trim() === '') {
                alert('Khách hàng chưa thanh toán! Vui lòng nhập số tiền khách đưa (hoặc bấm nút "Đúng số tiền") trước khi xác nhận.');
                if (cashInput) cashInput.focus();
                return;
            }
            const given = parseFloat(inputVal) || 0;
            if (given < CHECKOUT_STATE.grandTotal) {
                const missing = CHECKOUT_STATE.grandTotal - given;
                alert('Số tiền khách đưa chưa đủ để thanh toán! Còn thiếu ' + formatVND(missing) + '. Vui lòng kiểm tra lại!');
                if (cashInput) cashInput.focus();
                return;
            }
        }

        // 2. Kiểm tra nếu chọn Chuyển khoản VietQR
        if (CHECKOUT_STATE.currentMethod === 'Chuyển khoản (VietQR)') {
            const chk = document.getElementById('chkQrReceived');
            if (!chk || !chk.checked) {
                alert('Khách hàng chưa thanh toán! Vui lòng kiểm tra tài khoản ngân hàng và tích xác nhận "Đã nhận đủ tiền chuyển khoản" trước khi xuất vé.');
                if (chk) chk.focus();
                return;
            }
        }

        // 3. Kiểm tra nếu chọn Thẻ ngân hàng
        if (CHECKOUT_STATE.currentMethod === 'Thẻ ngân hàng') {
            const chk = document.getElementById('chkCardReceived');
            if (!chk || !chk.checked) {
                alert('Chưa hoàn tất thanh toán thẻ! Vui lòng quẹt thẻ khách trên thiết bị POS và tích xác nhận giao dịch thành công trước khi xuất vé.');
                if (chk) chk.focus();
                return;
            }
        }

        // 4. Hộp thoại xác nhận cuối cùng tránh bấm nhầm
        const confirmMsg = 'XÁC NHẬN THANH TOÁN:\n' +
            '• Số tiền cần thu: ' + formatVND(CHECKOUT_STATE.grandTotal) + '\n' +
            '• Hình thức: ' + CHECKOUT_STATE.currentMethod + '\n\n' +
            'Bạn có chắc chắn muốn hoàn tất giao dịch và xuất vé in hóa đơn?';
        if (!confirm(confirmMsg)) {
            return;
        }

        const phone = document.getElementById('memberPhone').value.trim();
        const newName = document.getElementById('newMemberName') ? document.getElementById('newMemberName').value.trim() : '';
        const hoTen = (CHECKOUT_STATE.customer && CHECKOUT_STATE.customer.hoTen) ? CHECKOUT_STATE.customer.hoTen : newName;

        const payload = {
            maSuat: CHECKOUT_STATE.maSuat,
            maKM: CHECKOUT_STATE.maKM,
            namSinh: document.getElementById('voucherBirthYear') ? document.getElementById('voucherBirthYear').value.trim() : '',
            sdt: phone,
            hoTen: hoTen,
            phuongThuc: CHECKOUT_STATE.currentMethod,
            tongTien: CHECKOUT_STATE.grandTotal,
            tienGiam: CHECKOUT_STATE.discount,
            tienGiamDiem: CHECKOUT_STATE.pointDiscount || 0,
            seatsData: JSON.stringify(CHECKOUT_STATE.selectedSeats),
            combosData: JSON.stringify(Object.values(CHECKOUT_STATE.selectedCombos))
        };

        const btn = document.querySelector('.btn-checkout-submit');
        const btnPending = document.getElementById('btnSavePending');
        btn.disabled = true;
        btn.innerHTML = '<i class="fa-solid fa-spinner fa-spin"></i> Đang xử lý giao dịch & xuất hóa đơn...';
        if (btnPending) {
            btnPending.disabled = true;
            btnPending.style.display = 'none';
        }

        fetch('${pageContext.request.contextPath}/thanh-toan?maCa=${caDangMo != null ? caDangMo.maCa : 0}&yeuCau=${yeuCauPOS}', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json;charset=UTF-8' },
            body: JSON.stringify(payload)
        })
        .then(res => res.json())
        .then(data => {
            if (data.success) {
                // Đánh dấu đơn hàng đã thanh toán thành công
                CHECKOUT_STATE.isPaid = true;

                // Khóa vĩnh viễn nút thanh toán và nút lưu chờ của đơn này
                btn.disabled = true;
                btn.style.background = '#16a34a';
                btn.innerHTML = '<i class="fa-solid fa-circle-check"></i> ĐÃ THANH TOÁN THÀNH CÔNG (#HD' + data.maDatVe + ')';
                if (btnPending) {
                    btnPending.disabled = true;
                    btnPending.style.display = 'none';
                }

                const hadTickets = Array.isArray(CHECKOUT_STATE.selectedSeats) && CHECKOUT_STATE.selectedSeats.length > 0;

                // Xóa toàn bộ nháp POS trong session và trong bộ nhớ sau khi hoàn tất
                clearCartSession();
                sessionStorage.setItem('pos_is_paid', 'true');
                CHECKOUT_STATE.selectedSeats = [];
                CHECKOUT_STATE.selectedCombos = {};

                // Thông báo thành công cho thu ngân
                alert(data.message || (hadTickets
                    ? 'Thanh toán thành công đơn vé #HD' + data.maDatVe + '! Đang xuất hóa đơn in vé...'
                    : 'Thanh toán thành công đơn bắp nước #HD' + data.maDatVe + '! Đang xuất hóa đơn...'));

                // Mở ngay modal in hóa đơn K80 trên màn hình mà KHÔNG reload trang
                openCompletedReceipt(data.maDatVe);
            } else {
                alert(data.message || 'Thanh toán thất bại!');
                btn.disabled = false;
                btn.innerHTML = '<i class="fa-solid fa-check"></i> XÁC NHẬN THANH TOÁN (F9)';
                if (btnPending) {
                    btnPending.disabled = false;
                    btnPending.style.display = 'inline-flex';
                }
            }
        })
        .catch(err => {
            console.error(err);
            alert('Lỗi kết nối tới máy chủ!');
            btn.disabled = false;
            btn.innerHTML = '<i class="fa-solid fa-check"></i> XÁC NHẬN THANH TOÁN (F9)';
            if (btnPending) {
                btnPending.disabled = false;
                btnPending.style.display = 'inline-flex';
            }
        });
    }

    function savePendingOrder() {
        const IS_MANAGER_ROLE = ${isManager == true ? 'true' : 'false'};
        if (!'${caDangMo != null ? caDangMo.maCa : ""}') {
            alert(IS_MANAGER_ROLE ? 'Chưa có ca bán hàng đang mở! Vui lòng vào Ca bán hàng để Mở ca trước khi thanh toán.' : 'Cần có ca đang mở cho bạn để giao dịch.');
            return;
        }
        if (CHECKOUT_STATE.isPaid) {
            alert('Đơn hàng này đã được thanh toán hoàn tất! Không thể lưu chờ thanh toán.');
            return;
        }

        const hasTickets = CHECKOUT_STATE.selectedSeats && CHECKOUT_STATE.selectedSeats.length > 0;
        const hasCombos = Object.values(CHECKOUT_STATE.selectedCombos || {}).some(c => c && c.soLuong > 0);
        if (!hasTickets && !hasCombos) {
            alert('Chưa có vé hoặc bắp nước nào được chọn để lưu đơn!');
            return;
        }

        if (!confirm('Xác nhận lưu đơn hàng này vào danh sách [Chờ thanh toán]?\nGhế sẽ được giữ chỗ và bạn có thể thu tiền sau trong Quản lý hóa đơn.')) {
            return;
        }

        const phone = (CHECKOUT_STATE.customer && CHECKOUT_STATE.customer.sdt) ? CHECKOUT_STATE.customer.sdt : (document.getElementById('memberPhone') ? document.getElementById('memberPhone').value.trim() : '');
        const newName = document.getElementById('newMemberName') ? document.getElementById('newMemberName').value.trim() : '';
        const hoTen = (CHECKOUT_STATE.customer && CHECKOUT_STATE.customer.hoTen) ? CHECKOUT_STATE.customer.hoTen : newName;

        const payload = {
            isPending: true,
            maSuat: CHECKOUT_STATE.maSuat,
            maKM: CHECKOUT_STATE.maKM,
            sdt: phone,
            hoTen: hoTen,
            phuongThuc: CHECKOUT_STATE.currentMethod,
            tongTien: CHECKOUT_STATE.grandTotal,
            tienGiam: CHECKOUT_STATE.discount,
            tienGiamDiem: CHECKOUT_STATE.pointDiscount || 0,
            seatsData: JSON.stringify(CHECKOUT_STATE.selectedSeats),
            combosData: JSON.stringify(Object.values(CHECKOUT_STATE.selectedCombos))
        };

        const btnPending = document.getElementById('btnSavePending');
        const btnCheckout = document.querySelector('.btn-checkout-submit');
        if (btnPending) {
            btnPending.disabled = true;
            btnPending.innerHTML = '<i class="fa-solid fa-spinner fa-spin"></i> Đang lưu đơn...';
        }
        if (btnCheckout) {
            btnCheckout.disabled = true;
        }

        fetch('${pageContext.request.contextPath}/thanh-toan?maCa=${caDangMo != null ? caDangMo.maCa : 0}&yeuCau=${yeuCauPOS}', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json;charset=UTF-8' },
            body: JSON.stringify(payload)
        })
        .then(res => res.json())
        .then(data => {
            if (data.success) {
                // Xóa giỏ hàng phiên làm việc hiện tại và trong bộ nhớ
                CHECKOUT_STATE.isPaid = true;
                clearCartSession();
                CHECKOUT_STATE.selectedSeats = [];
                CHECKOUT_STATE.selectedCombos = {};
                alert(data.message || 'Đã lưu đơn thành công ở trạng thái Chờ thanh toán!');
                window.location.href = data.redirectUrl || '${pageContext.request.contextPath}/hoa-don';
            } else {
                alert(data.message || 'Lưu đơn thất bại!');
                if (btnPending) {
                    btnPending.disabled = false;
                    btnPending.innerHTML = '<i class="fa-solid fa-hourglass-half"></i> Lưu chờ thanh toán';
                }
                if (btnCheckout) {
                    btnCheckout.disabled = false;
                }
            }
        })
        .catch(err => {
            console.error(err);
            alert('Lỗi kết nối tới máy chủ khi lưu đơn!');
            if (btnPending) {
                btnPending.disabled = false;
                btnPending.innerHTML = '<i class="fa-solid fa-hourglass-half"></i> Lưu chờ thanh toán';
            }
            if (btnCheckout) {
                btnCheckout.disabled = false;
            }
        });
    }

    function populateReceiptModalFallback(maDatVe) {
        document.getElementById('k80Code').textContent = '#HD' + maDatVe;
        const now = new Date();
        document.getElementById('k80Date').textContent = now.toLocaleDateString('vi-VN') + ' ' + now.toLocaleTimeString('vi-VN', {hour:'2-digit', minute:'2-digit'});
        document.getElementById('k80Method').textContent = CHECKOUT_STATE.currentMethod || 'Tiền mặt';
        document.getElementById('k80Total').textContent = formatVND(CHECKOUT_STATE.grandTotal);
        const barcodeVal = 'HD' + maDatVe;
        document.getElementById('k80BarcodeText').textContent = 'CINEMAX-' + barcodeVal;

        if (window.JsBarcode) {
            try {
                JsBarcode("#k80BarcodeSvg", barcodeVal, {
                    format: "CODE128",
                    width: 1.8,
                    height: 42,
                    displayValue: false,
                    margin: 2
                });
            } catch (e) {
                console.error("Lỗi vẽ mã vạch JsBarcode:", e);
            }
        }

        const modal = document.getElementById('completedReceiptModal');
        if (modal) modal.classList.add('active');
    }

    function openCompletedReceipt(maDatVe) {
        fetch('${pageContext.request.contextPath}/hoa-don?action=detail&id=' + maDatVe)
            .then(res => res.json())
            .then(data => {
                if (data.success) {
                    populateReceiptModal(data);
                    const modal = document.getElementById('completedReceiptModal');
                    if (modal) {
                        modal.classList.add('active');
                    }
                } else {
                    populateReceiptModalFallback(maDatVe);
                }
            })
            .catch(err => {
                console.error("Lỗi lấy chi tiết hóa đơn, hiển thị dữ liệu hiện tại:", err);
                populateReceiptModalFallback(maDatVe);
            });
    }

    function populateReceiptModal(data) {
        document.getElementById('k80Code').textContent = '#' + (data.maHienThi || ('HD' + data.maDatVe));
        document.getElementById('k80Date').textContent = data.ngayDat;
        document.getElementById('k80Cashier').textContent = data.tenThuNgan || 'Nhân viên';
        const custEl = document.getElementById('k80Customer');
        if (custEl) {
            custEl.textContent = (data.tenKhachHang || 'Khách vãng lai') + (data.sdtKhachHang ? (' (' + data.sdtKhachHang + ')') : '');
        }
        document.getElementById('k80Method').textContent = data.phuongThuc || CHECKOUT_STATE.currentMethod;
        const subEl = document.getElementById('k80Subtotal');
        if (subEl) subEl.textContent = data.tamTinhFormatted || data.tongTienFormatted;
        const discRow = document.getElementById('k80DiscountRow');
        const discEl = document.getElementById('k80Discount');
        if (discRow && discEl) {
            if (data.tienGiam && parseFloat(data.tienGiam) > 0) {
                discRow.style.display = 'flex';
                discEl.textContent = '-' + (data.tienGiamFormatted || '0 đ');
            } else {
                discRow.style.display = 'none';
            }
        }
        document.getElementById('k80Total').textContent = data.tongTienFormatted;
        const barcodeVal = 'HD' + data.maDatVe;
        document.getElementById('k80BarcodeText').textContent = 'CINEMAX-' + barcodeVal;

        if (window.JsBarcode) {
            try {
                JsBarcode("#k80BarcodeSvg", barcodeVal, {
                    format: "CODE128",
                    width: 1.8,
                    height: 42,
                    displayValue: false,
                    margin: 2
                });
            } catch (e) {
                console.error("Lỗi vẽ mã vạch JsBarcode:", e);
            }
        }

        const ticketsSec = document.getElementById('k80TicketsSection');
        const ticketsCont = document.getElementById('k80TicketsContainer');
        const stubsSection = document.getElementById('k80TicketStubsSection');
        const stubsCont = document.getElementById('k80TicketStubsContainer');
        const veList = data.veList || [];
        const hasCombo = data.comboList && data.comboList.length > 0;

        if (ticketsCont) {
            ticketsCont.innerHTML = '';
            if (stubsCont) stubsCont.innerHTML = '';

            if (veList.length > 0) {
                if (ticketsSec) ticketsSec.style.display = 'block';
                const firstV = veList[0];
                const summaryDiv = document.createElement('div');
                summaryDiv.style.marginBottom = '6px';
                summaryDiv.innerHTML = `
                    <div style="font-weight:700; font-size:12px;">\${firstV.tenPhim || 'Phim chiếu rạp'}</div>
                    <div style="font-size:11px; color:#475569; margin-bottom:4px;">
                        Suất: <strong>\${firstV.gioChieu || ''}</strong> • \${firstV.ngayChieu || ''} | Phòng: \${firstV.tenPhong || ''}
                    </div>
                `;
                veList.forEach(v => {
                    const row = document.createElement('div');
                    row.className = 'receipt-row';
                    row.innerHTML = `
                        <span>Vé <strong style="font-family:monospace;">#VE\${v.maVe}</strong> • Ghế <strong>\${v.tenGhe}</strong></span>
                        <span>\${v.giaVeFormatted}</span>
                    `;
                    summaryDiv.appendChild(row);
                });
                ticketsCont.appendChild(summaryDiv);

                if (stubsSection && stubsCont) {
                    stubsSection.style.display = 'block';
                    const totalTickets = veList.length;
                    const hdCodeStr = data.maHienThi || ('HD' + data.maDatVe);
                    veList.forEach((v, idx) => {
                        const ticketBarcode = 'VE' + v.maVe;
                        const headerLabel = totalTickets > 1
                            ? ('VÉ XEM PHIM (' + (idx + 1) + '/' + totalTickets + ')')
                            : 'VÉ XEM PHIM';
                        const stub = document.createElement('div');
                        stub.style.cssText = 'border:1.5px dashed #64748b; border-radius:8px; padding:10px 12px; margin-bottom:10px; background:#ffffff; page-break-inside:avoid; break-inside:avoid;';
                        stub.innerHTML = `
                            <div style="display:flex; justify-content:space-between; align-items:center; border-bottom:1px dotted #cbd5e1; padding-bottom:4px; margin-bottom:6px;">
                                <span style="font-size:11px; font-weight:800; color:#0f172a;">CINEMAX • \${headerLabel}</span>
                                <span style="font-size:11px; font-weight:800; color:#e11d48; font-family:monospace;">#\${ticketBarcode}</span>
                            </div>
                            <div style="font-size:13px; font-weight:800; color:#0f172a; margin-bottom:4px;">\${v.tenPhim || 'Phim chiếu rạp'}</div>
                            <div class="receipt-row">
                                <span>Ngày: <strong>\${v.ngayChieu || ''}</strong></span>
                                <span>Giờ: <strong style="font-size:13px;">\${v.gioChieu || ''}</strong></span>
                            </div>
                            <div class="receipt-row">
                                <span>Phòng: <strong>\${v.tenPhong || ''}</strong></span>
                                <span>Số HĐ: <strong>#\${hdCodeStr}</strong></span>
                            </div>
                            <div class="receipt-row" style="align-items:center; margin-top:4px; padding-top:4px; border-top:1px dotted #e2e8f0;">
                                <span>Ghế: <strong style="font-size:16px; color:#e11d48;">\${v.tenGhe}</strong></span>
                                <span>Giá: <strong>\${v.giaVeFormatted}</strong></span>
                            </div>
                            <div style="text-align:center; margin-top:6px; padding-top:6px; border-top:1px dotted #cbd5e1;">
                                <svg class="k80-ticket-barcode" data-code="\${ticketBarcode}" style="max-width:100%; height:34px; margin:0 auto; display:block;"></svg>
                                <div style="font-size:10.5px; font-family:monospace; font-weight:700; color:#334155;">\${ticketBarcode}</div>
                            </div>
                            \${hasCombo ? '<div style="font-size:10px; color:#b45309; text-align:center; margin-top:4px; font-weight:700;">* Nhận bắp nước theo Hóa đơn #' + hdCodeStr + '</div>' : ''}
                            <div style="font-size:9.5px; color:#64748b; text-align:center; margin-top:3px;">
                                Có mặt trước giờ chiếu 15-30p • Chỉ có giá trị cho 01 khách
                            </div>
                        `;
                        stubsCont.appendChild(stub);
                    });
                    renderK80PerTicketBarcodes();
                }
            } else {
                if (ticketsSec) ticketsSec.style.display = 'none';
                if (stubsSection) stubsSection.style.display = 'none';
            }
        }

        const combosCont = document.getElementById('k80CombosContainer');
        const combosWrap = document.getElementById('k80ComboWrapper');
        if (combosCont) {
            combosCont.innerHTML = '';
            if (data.comboList && data.comboList.length > 0) {
                if (combosWrap) combosWrap.style.display = 'block';
                data.comboList.forEach(c => {
                    const div = document.createElement('div');
                    div.className = 'receipt-row';
                    div.innerHTML = `
                        <span><strong>\${c.soLuong}x</strong> \${c.tenCombo}</span>
                        <span>\${c.thanhTienFormatted}</span>
                    `;
                    combosCont.appendChild(div);
                });
            } else {
                if (combosWrap) combosWrap.style.display = 'none';
            }
        }
    }

    function closeReceiptModal() {
        const modal = document.getElementById('completedReceiptModal');
        if (modal) {
            modal.classList.remove('active');
        }
        clearCartSession();
        window.location.href = '${pageContext.request.contextPath}/ban-ve';
    }

    function clearCartSession() {
        sessionStorage.removeItem('pos_active_url');
        sessionStorage.removeItem('pos_ma_suat');
        sessionStorage.removeItem('pos_selected_seats');
        sessionStorage.removeItem('pos_selected_combos');
        sessionStorage.removeItem('pos_fnb_search');
        sessionStorage.removeItem('pos_checkout_draft');
        sessionStorage.removeItem('pos_is_paid');
    }

    function formatVND(num) {
        return new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(num);
    }

    function renderK80PerTicketBarcodes() {
        if (!window.JsBarcode) return;
        document.querySelectorAll('#k80TicketStubsContainer .k80-ticket-barcode').forEach(svg => {
            const code = svg.getAttribute('data-code');
            if (!code) return;
            try {
                JsBarcode(svg, code, {
                    format: "CODE128",
                    width: 1.5,
                    height: 34,
                    displayValue: false,
                    margin: 2
                });
            } catch (e) {}
        });
    }

    // Tự động vẽ mã vạch nếu hóa đơn vừa hoàn tất thanh toán
    document.addEventListener('DOMContentLoaded', function() {
        const modal = document.getElementById('completedReceiptModal');
        if (modal && modal.classList.contains('active')) {
            const hId = '${hoaDon != null ? hoaDon.maDatVe : ""}';
            if (hId && window.JsBarcode) {
                try {
                    JsBarcode("#k80BarcodeSvg", 'HD' + hId, {
                        format: "CODE128",
                        width: 1.8,
                        height: 42,
                        displayValue: false,
                        margin: 2
                    });
                } catch(e) {}
            }
            renderK80PerTicketBarcodes();
        }
    });
</script>
</body>
</html>
