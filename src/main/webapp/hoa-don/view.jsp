<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản Lý Hóa Đơn & Vé - Rạp Chiếu Phim CINEMAX</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/cinema-theme.css?v=12">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/css/select2.min.css">
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/js/select2.min.js"></script>
    <!-- Thư viện tạo mã vạch chuẩn quốc tế Code 128 (JsBarcode) -->
    <script src="https://cdn.jsdelivr.net/npm/jsbarcode@3.11.6/dist/JsBarcode.all.min.js"></script>
    <style>
        .select2-container--default .select2-selection--single {
            height: 38px;
            border: 1px solid #cbd5e1;
            border-radius: 8px;
            display: flex;
            align-items: center;
        }
        .select2-container--default .select2-selection--single .select2-selection__rendered {
            line-height: 36px;
            font-size: 13px;
        }
        .select2-container--default .select2-selection--single .select2-selection__arrow {
            height: 36px;
        }
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: 16px;
            margin-bottom: 24px;
        }
        .stat-card {
            background: #ffffff;
            border-radius: var(--radius-md);
            padding: 18px 20px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            border: 1px solid var(--border-subtle);
            box-shadow: 0 1px 3px rgba(0,0,0,0.04);
        }
        .stat-icon {
            width: 48px;
            height: 48px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 20px;
        }
        .icon-green { background: #dcfce7; color: #16a34a; }
        .icon-blue { background: #e0f2fe; color: #0284c7; }
        .icon-pink { background: #ffe4e6; color: #e11d48; }
        .icon-purple { background: #f3e8ff; color: #9333ea; }

        .stat-info .label {
            font-size: 13px;
            color: var(--text-secondary);
            margin-bottom: 4px;
        }
        .stat-info .value {
            font-size: 20px;
            font-weight: 700;
            color: var(--text-primary);
        }

        .filter-panel {
            background: #ffffff;
            border-radius: var(--radius-md);
            padding: 16px 20px;
            margin-bottom: 20px;
            border: 1px solid var(--border-subtle);
        }
        .filter-row {
            display: flex;
            flex-wrap: wrap;
            gap: 12px;
            align-items: flex-end;
        }
        .filter-item {
            display: flex;
            flex-direction: column;
            gap: 6px;
            flex: 1;
            min-width: 150px;
        }
        .filter-item label {
            font-size: 12px;
            font-weight: 600;
            color: var(--text-secondary);
        }
        .filter-input {
            height: 38px;
            padding: 0 12px;
            border: 1px solid var(--border-strong);
            border-radius: var(--radius-sm);
            background: var(--bg-input);
            font-size: 13px;
            color: var(--text-primary);
            outline: none;
            transition: border-color var(--transition);
        }
        .filter-input:focus {
            border-color: var(--pink);
            background: #fff;
        }

        .table-panel {
            background: #ffffff;
            border-radius: var(--radius-md);
            border: 1px solid var(--border-subtle);
            overflow: hidden;
            box-shadow: 0 1px 3px rgba(0,0,0,0.03);
        }

        /* PHÂN TRANG HÓA ĐƠN */
        .pagination-container {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 14px 20px;
            background: #ffffff;
            border-top: 1px solid var(--border-subtle);
            flex-wrap: wrap;
            gap: 12px;
        }
        .pagination-info {
            font-size: 13px;
            color: var(--text-secondary);
        }
        .pagination-controls {
            display: flex;
            align-items: center;
            gap: 6px;
        }
        .page-chip {
            min-width: 34px;
            height: 34px;
            padding: 0 8px;
            border-radius: 8px;
            border: 1px solid #e2e8f0;
            background: #ffffff;
            color: #475569;
            font-size: 13px;
            font-weight: 600;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            text-decoration: none;
            cursor: pointer;
            transition: all 0.2s ease;
        }
        .page-chip:hover {
            border-color: var(--pink);
            color: var(--pink);
            background: #fff1f2;
        }
        .page-chip.active {
            background: var(--pink);
            border-color: var(--pink);
            color: #ffffff;
            font-weight: 700;
            pointer-events: none;
        }
        .page-chip.disabled {
            opacity: 0.4;
            cursor: not-allowed;
            pointer-events: none;
            background: #f8fafc;
        }
        .custom-table {
            width: 100%;
            border-collapse: collapse;
            text-align: left;
        }
        .custom-table th {
            background: #f8fafc;
            padding: 12px 16px;
            font-size: 12px;
            font-weight: 700;
            color: var(--text-secondary);
            text-transform: uppercase;
            border-bottom: 1px solid var(--border-subtle);
        }
        .custom-table td {
            padding: 14px 16px;
            border-bottom: 1px solid var(--border-subtle);
            font-size: 13px;
            vertical-align: middle;
        }
        .custom-table tr:hover {
            background: #fafaf9;
        }

        .badge-pt {
            display: inline-flex;
            align-items: center;
            gap: 5px;
            padding: 4px 10px;
            border-radius: 20px;
            font-size: 11px;
            font-weight: 600;
        }
        .badge-cash { background: #dcfce7; color: #15803d; }
        .badge-qr { background: #e0f2fe; color: #0369a1; }
        .badge-card { background: #f3e8ff; color: #7e22ce; }

        /* MODAL HÓA ĐƠN K80 */
        .modal-overlay {
            display: none;
            position: fixed;
            top: 0; left: 0; right: 0; bottom: 0;
            background: rgba(15, 23, 42, 0.6);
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
            max-width: 440px;
            max-height: 90vh;
            border-radius: 16px;
            overflow-y: auto;
            box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.25);
            display: flex;
            flex-direction: column;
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
        .receipt-row.bold {
            font-weight: 700;
            font-size: 13px;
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
            padding: 14px 24px;
            border-top: 1px solid var(--border-subtle);
            display: flex;
            justify-content: flex-end;
            gap: 10px;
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
            .modal-actions, .app-shell, .filter-panel, .stats-grid, .table-panel {
                display: none !important;
            }
            #receiptModal.modal-overlay {
                display: block !important;
                position: static !important;
                background: none !important;
                backdrop-filter: none !important;
                padding: 0 !important;
                margin: 0 !important;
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

        /* CSS MODAL THU TIỀN CHI TIẾT GIỐNG POS */
        .pay-tabs {
            display: flex;
            gap: 8px;
            margin-bottom: 14px;
        }
        .pay-tab-btn {
            flex: 1;
            padding: 10px 8px;
            border: 1.5px solid #cbd5e1;
            border-radius: 10px;
            background: #ffffff;
            cursor: pointer;
            text-align: center;
            font-size: 12.5px;
            font-weight: 700;
            color: #475569;
            transition: all 0.2s ease;
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 5px;
        }
        .pay-tab-btn i {
            font-size: 16px;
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
        .pay-input {
            width: 100%;
            box-sizing: border-box;
            padding: 0 12px;
            border: 1px solid #cbd5e1;
            border-radius: 8px;
            outline: none;
        }
        .pay-input:focus {
            border-color: #e11d48;
            box-shadow: 0 0 0 3px rgba(225, 29, 72, 0.1);
        }
        .quick-cash-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 8px;
            margin: 10px 0;
        }
        .quick-cash-btn {
            background: #f1f5f9;
            border: 1px solid #cbd5e1;
            border-radius: 8px;
            padding: 8px 4px;
            font-size: 12.5px;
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
            padding: 12px 14px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-top: 12px;
        }
        .change-return-box .val {
            font-size: 18px;
            font-weight: 800;
            color: #16a34a;
        }
        .qr-display-box {
            background: #ffffff;
            border: 1px dashed #cbd5e1;
            border-radius: 12px;
            padding: 14px;
            text-align: center;
        }
        .qr-img {
            width: 180px;
            height: 180px;
            object-fit: contain;
            border-radius: 8px;
            border: 1px solid #e2e8f0;
            margin: 0 auto 10px auto;
            display: block;
        }
    </style>
</head>
<body>
<div class="app-shell">
    <!-- MENU BÊN TRÁI -->
    <c:choose>
        <c:when test="${!sessionScope.currentUser.quanLyCa}">
            <jsp:include page="/menunv.jsp" />
        </c:when>
        <c:otherwise>
            <jsp:include page="/menuadmin.jsp" />
        </c:otherwise>
    </c:choose>

    <!-- NỘI DUNG CHÍNH -->
    <main class="main-content">
        <!-- TOPBAR -->
        <header class="topbar" style="margin-bottom:20px; display:flex; justify-content:space-between; align-items:center;">
            <div>
                <h2 style="font-size:22px; font-weight:800; color:var(--text-primary); margin:0;">
                    QUẢN LÝ HÓA ĐƠN & GIAO DỊCH
                </h2>
                <span style="font-size:13px; color:var(--text-secondary);">
                    Tra cứu toàn bộ lịch sử thanh toán vé, combo và in lại phiếu K80 rạp chiếu
                </span>
            </div>
            <div>
                <a href="${pageContext.request.contextPath}/ban-ve" class="btn btn-pink">
                    <i class="fa-solid fa-plus" style="margin-right:6px;"></i> Bán vé đơn mới
                </a>
            </div>
        </header>

        <!-- BỘ LỌC TÌM KIẾM -->
        <div class="filter-panel">
            <form action="${pageContext.request.contextPath}/hoa-don" method="get" class="filter-row" id="invoiceFilterForm" onsubmit="document.getElementById('pageNumberInput').value = 1;">
                <input type="hidden" name="page" id="pageNumberInput" value="${currentPage != null ? currentPage : 1}">
                <input type="hidden" name="pageSize" id="pageSizeInput" value="${pageSize != null ? pageSize : 10}">
                <div class="filter-item" style="flex:2;">
                    <label>Tìm kiếm từ khóa</label>
                    <input type="text" name="keyword" value="<c:out value='${keyword}'/>"
                           class="filter-input" placeholder="Nhập Mã HĐ, Tên thu ngân...">
                </div>

                <div class="filter-item">
                    <label>Từ ngày</label>
                    <input type="date" name="fromDate" value="${fromDate}" class="filter-input">
                </div>

                <div class="filter-item">
                    <label>Đến ngày</label>
                    <input type="date" name="toDate" value="${toDate}" class="filter-input">
                </div>

                <div class="filter-item">
                    <label>Phương thức</label>
                    <select name="phuongThuc" class="filter-input select2-invoice">
                        <option value="">-- Tất cả --</option>
                        <option value="Tiền mặt" ${phuongThuc == 'Tiền mặt' ? 'selected' : ''}>Tiền mặt</option>
                        <option value="Chuyển khoản (VietQR)" ${phuongThuc == 'Chuyển khoản (VietQR)' ? 'selected' : ''}>Chuyển khoản (VietQR)</option>
                        <option value="Thẻ ngân hàng" ${phuongThuc == 'Thẻ ngân hàng' ? 'selected' : ''}>Thẻ ngân hàng</option>
                    </select>
                </div>

                <div class="filter-item">
                    <label>Trạng thái</label>
                    <select name="trangThai" class="filter-input select2-invoice">
                        <option value="">-- Tất cả --</option>
                        <option value="Đã hoàn tất" ${trangThai == 'Đã hoàn tất' ? 'selected' : ''}>Đã hoàn tất</option>
                        <option value="Chờ thanh toán" ${trangThai == 'Chờ thanh toán' ? 'selected' : ''}>Chờ thanh toán</option>
                        <option value="Đã hủy" ${trangThai == 'Đã hủy' ? 'selected' : ''}>Đã hủy</option>
                    </select>
                </div>

                <div style="display:flex; gap:8px;">
                    <button type="submit" class="btn btn-pink" style="height:38px;">
                        <i class="fa-solid fa-filter" style="margin-right:6px;"></i> Lọc
                    </button>
                    <a href="${pageContext.request.contextPath}/hoa-don" class="btn btn-ghost" style="height:38px;">
                        ↺ Đặt lại
                    </a>
                </div>
            </form>
        </div>

        <!-- BẢNG DANH SÁCH HÓA ĐƠN -->
        <div class="table-panel">
            <div style="overflow-x: auto; width: 100%;">
                <table class="custom-table" style="min-width: 700px;">
                <thead>
                <tr>
                    <th style="width:155px; white-space:nowrap;">Mã HĐ</th>
                    <th>Thời gian lập</th>
                    <th>Khách hàng</th>
                    <th>Nhân viên</th>
                    <th>Phương thức</th>
                    <th>Tổng tiền</th>
                    <th>Trạng thái</th>
                    <th style="text-align:center; width:220px;">Thao tác</th>
                </tr>
                </thead>
                <tbody>
                <c:choose>
                    <c:when test="${empty danhSachHoaDon}">
                        <tr>
                            <td colspan="8" style="text-align:center; padding:40px; color:#94a3b8;">
                                <i class="fa-solid fa-inbox" style="font-size:32px; margin-bottom:10px; display:block;"></i>
                                Không tìm thấy hóa đơn nào phù hợp với điều kiện tìm kiếm.
                            </td>
                        </tr>
                    </c:when>
                    <c:otherwise>
                        <c:forEach items="${danhSachHoaDon}" var="hd">
                            <tr>
                                <td style="white-space:nowrap;">
                                    <span style="display:inline-block; font-weight:700; color:#e11d48; background:#ffe4e6; padding:3px 8px; border-radius:6px;">
                                        #HD${hd.maDatVe}
                                    </span>
                                    <div style="margin-top:4px;">
                                        <c:choose>
                                            <c:when test="${hd.soVe > 0 && hd.soMonFnb > 0}">
                                                <span style="display:inline-flex; align-items:center; gap:3px; white-space:nowrap; font-size:10.5px; font-weight:700; color:#0369a1; background:#e0f2fe; padding:2px 7px; border-radius:4px;">🎟️ ${hd.soVe} vé + ${hd.soMonFnb} F&amp;B</span>
                                            </c:when>
                                            <c:when test="${hd.soVe > 0}">
                                                <span style="display:inline-flex; align-items:center; gap:3px; white-space:nowrap; font-size:10.5px; font-weight:700; color:#475569; background:#f1f5f9; padding:2px 7px; border-radius:4px;">🎟️ ${hd.soVe} vé</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span style="display:inline-flex; align-items:center; gap:3px; white-space:nowrap; font-size:10.5px; font-weight:700; color:#c2410c; background:#fff7ed; border:1px solid #fed7aa; padding:2px 7px; border-radius:4px;">🍿 Chỉ Bắp nước (${hd.soMonFnb})</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                </td>
                                <td>${hd.ngayDatFormatted}</td>
                                <td>
                                    <div style="font-weight:600; color:#0f172a;"><c:out value="${hd.tenKhachHang}"/></div>
                                    <c:if test="${not empty hd.sdtKhachHang}">
                                        <div style="font-size:11.5px; color:#64748b;"><i class="fa-solid fa-phone" style="font-size:10px; margin-right:3px;"></i><c:out value="${hd.sdtKhachHang}"/></div>
                                    </c:if>
                                </td>
                                <td>
                                    <i class="fa-solid fa-user-tie" style="color:#64748b; margin-right:4px;"></i>
                                    <strong><c:out value="${hd.tenThuNgan}"/></strong>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${hd.phuongThuc.contains('Chuyển khoản') || hd.phuongThuc.contains('VNPay') || hd.phuongThuc.contains('QR')}">
                                            <span class="badge-pt badge-qr"><i class="fa-solid fa-qrcode"></i> ${hd.phuongThuc}</span>
                                        </c:when>
                                        <c:when test="${hd.phuongThuc.contains('Thẻ')}">
                                            <span class="badge-pt badge-card"><i class="fa-solid fa-credit-card"></i> ${hd.phuongThuc}</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge-pt badge-cash"><i class="fa-solid fa-money-bill-wave"></i> Tiền mặt</span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <strong style="color:#0f172a; font-size:14px;">${hd.tongTienFormatted}</strong>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${hd.trangThai == 'Chờ thanh toán'}">
                                            <span style="background:#fef3c7; color:#b45309; border:1px solid #fde68a; font-size:11px; padding:3px 8px; border-radius:12px; font-weight:700;">
                                                ⏳ Chờ thanh toán
                                            </span>
                                        </c:when>
                                        <c:when test="${hd.trangThai == 'Đã hủy'}">
                                            <span style="background:#fee2e2; color:#b91c1c; border:1px solid #fecaca; font-size:11px; padding:3px 8px; border-radius:12px; font-weight:600;">
                                                ✖ Đã hủy
                                            </span>
                                        </c:when>
                                        <c:otherwise>
                                            <span style="background:#dcfce7; color:#15803d; border:1px solid #bbf7d0; font-size:11px; padding:3px 8px; border-radius:12px; font-weight:600;">
                                                ● <c:out value="${not empty hd.trangThai ? hd.trangThai : 'Đã hoàn tất'}"/>
                                            </span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td style="text-align:center;">
                                    <div style="display:inline-flex; gap:6px; align-items:center;">
                                        <c:if test="${hd.trangThai == 'Chờ thanh toán' && (caDangMo != null || isManager)}">
                                            <button type="button" class="btn btn-sm" style="background:#16a34a; color:#fff; border:none; padding:4px 8px; border-radius:6px; font-size:12px; font-weight:600;"
                                                    onclick="openPayModal(${hd.maDatVe}, ${hd.tongTien != null ? hd.tongTien : 0}, '${hd.tongTienFormatted}')" title="Thu tiền khách hàng & In hóa đơn">
                                                <i class="fa-solid fa-money-bill-wave"></i> Thu tiền
                                            </button>
                                            <button type="button" class="btn btn-sm" style="background:#fee2e2; color:#dc2626; border:1px solid #fca5a5; padding:4px 8px; border-radius:6px; font-size:12px; font-weight:600;"
                                                    onclick="cancelInvoice(${hd.maDatVe})" title="Hủy hóa đơn này">
                                                <i class="fa-solid fa-xmark"></i> Hủy
                                            </button>
                                        </c:if>
                                        <button type="button" class="btn btn-outline btn-sm" style="padding:4px 8px; border-radius:6px; font-size:12px;"
                                                onclick="viewInvoiceDetail(${hd.maDatVe})" title="Xem chi tiết & In phiếu">
                                            <i class="fa-solid fa-receipt" style="margin-right:4px;"></i> Chi tiết
                                        </button>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                    </c:otherwise>
                </c:choose>
                </tbody>
            </table>
            </div>

            <!-- KHỐI PHÂN TRANG (PAGINATION) -->
            <c:if test="${totalPages > 0}">
                <div class="pagination-container">
                    <div class="pagination-info">
                        Hiển thị từ <strong>${fromIndex}</strong> đến <strong>${toIndex}</strong> trong tổng số <strong>${totalItems}</strong> hóa đơn
                    </div>

                    <div class="pagination-controls">
                        <div style="display:flex; align-items:center; gap:6px; margin-right:12px;">
                            <span style="font-size:12px; color:var(--text-secondary);">Hiển thị:</span>
                            <select onchange="changePageSize(this.value)" style="height:32px; border-radius:6px; border:1px solid #cbd5e1; font-size:12px; padding:0 6px;">
                                <option value="5" ${pageSize == 5 ? 'selected' : ''}>5 / trang</option>
                                <option value="10" ${pageSize == 10 ? 'selected' : ''}>10 / trang</option>
                                <option value="20" ${pageSize == 20 ? 'selected' : ''}>20 / trang</option>
                                <option value="50" ${pageSize == 50 ? 'selected' : ''}>50 / trang</option>
                            </select>
                        </div>

                        <!-- Nút trang trước -->
                        <c:choose>
                            <c:when test="${currentPage > 1}">
                                <a href="javascript:void(0)" onclick="changePage(${currentPage - 1})" class="page-chip" title="Trang trước">
                                    <i class="fa-solid fa-angle-left"></i>
                                </a>
                            </c:when>
                            <c:otherwise>
                                <span class="page-chip disabled"><i class="fa-solid fa-angle-left"></i></span>
                            </c:otherwise>
                        </c:choose>

                        <!-- Danh sách các số trang -->
                        <c:forEach begin="1" end="${totalPages}" var="p">
                            <c:if test="${p == 1 || p == totalPages || (p >= currentPage - 2 && p <= currentPage + 2)}">
                                <a href="javascript:void(0)" onclick="changePage(${p})" class="page-chip ${p == currentPage ? 'active' : ''}">
                                    ${p}
                                </a>
                            </c:if>
                        </c:forEach>

                        <!-- Nút trang sau -->
                        <c:choose>
                            <c:when test="${currentPage < totalPages}">
                                <a href="javascript:void(0)" onclick="changePage(${currentPage + 1})" class="page-chip" title="Trang sau">
                                    <i class="fa-solid fa-angle-right"></i>
                                </a>
                            </c:when>
                            <c:otherwise>
                                <span class="page-chip disabled"><i class="fa-solid fa-angle-right"></i></span>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </c:if>
        </div>
    </main>
</div>

<!-- MODAL POPUP XEM CHI TIẾT & IN VÉ K80 -->
<div class="modal-overlay" id="receiptModal">
    <div class="modal-receipt">
        <div class="receipt-body" id="printableReceipt">
            <div class="receipt-cinema-name">CINEMAX CINEMA</div>
            <div class="receipt-sub">Tầng 5, TTTM Vincom Center • Hotline: 1900 6868</div>
            <div class="receipt-sub" style="margin-bottom:8px;">--- PHIẾU VÉ & HÓA ĐƠN K80 ---</div>

            <div class="receipt-divider"></div>

            <div class="receipt-row">
                <span>Số HĐ:</span>
                <strong id="rcCode">HD00</strong>
            </div>
            <div class="receipt-row">
                <span>Ngày in:</span>
                <span id="rcDate">--/--/---- --:--</span>
            </div>
            <div class="receipt-row">
                <span>Nhân viên:</span>
                <span id="rcCashier">Nhân viên</span>
            </div>
            <div class="receipt-row">
                <span>Khách hàng:</span>
                <span id="rcCustomer">Khách vãng lai</span>
            </div>
            <div class="receipt-row">
                <span>Hình thức:</span>
                <span id="rcPaymentMethod">Tiền mặt</span>
            </div>

            <div class="receipt-divider"></div>

            <!-- PHẦN TÓM TẮT VÉ TRONG HÓA ĐƠN -->
            <div style="font-weight:700; margin-bottom:6px; font-size:12px; text-transform:uppercase;">
                🎬 CHI TIẾT VÉ XEM PHIM
            </div>
            <div id="rcTicketsContainer">
                <!-- Sẽ được fill bằng JavaScript -->
            </div>

            <!-- PHẦN COMBO BẮP NƯỚC -->
            <div id="rcComboWrapper" style="margin-top:10px;">
                <div style="font-weight:700; margin-bottom:6px; font-size:12px; text-transform:uppercase;">
                    🍿 COMBO BẮP NƯỚC (F&B)
                </div>
                <div id="rcCombosContainer">
                    <!-- Sẽ được fill bằng JavaScript -->
                </div>
            </div>

            <div class="receipt-divider"></div>

            <div class="receipt-row">
                <span>Tạm tính:</span>
                <span id="rcSubtotal">0 đ</span>
            </div>
            <div class="receipt-row" id="rcDiscountRow" style="display:none; color:#16a34a;">
                <span>Giảm giá:</span>
                <span id="rcDiscount">-0 đ</span>
            </div>
            <div class="receipt-row grand-total">
                <span>TỔNG CỘNG:</span>
                <span id="rcTotalAmount">0 đ</span>
            </div>
            <div class="receipt-row" id="rcCashGivenRow" style="display:none; margin-top:4px;">
                <span>Tiền khách đưa:</span>
                <span id="rcCashGiven">0 đ</span>
            </div>
            <div class="receipt-row bold" id="rcCashChangeRow" style="display:none; color:#16a34a;">
                <span>Tiền trả lại:</span>
                <span id="rcCashChange">0 đ</span>
            </div>

            <div class="receipt-barcode">
                <div style="text-align:center; margin:6px 0;">
                    <!-- Mã vạch Code 128 vẽ bằng SVG vector, máy quét và camera quét phát ăn ngay -->
                    <svg id="rcBarcodeSvg" style="max-width:100%; height:42px; margin:2px auto; display:block;"></svg>
                </div>
                <div style="font-size:11px; margin-top:2px; font-weight:700; color:#334155; font-family:monospace;" id="rcBarcodeText">CINEMAX-HD00</div>
                <div style="font-size:10.5px; font-weight:700; color:#475569; margin-top:2px;">MÃ HÓA ĐƠN (Tra cứu &amp; nhận bắp nước tại quầy)</div>
                <div style="font-size:11.5px; font-weight:700; margin-top:6px;">
                    Cảm ơn quý khách &amp; Hẹn gặp lại!
                </div>
            </div>

            <!-- PHẦN MÔ PHỎNG CUỐNG VÉ RỜI CHO TỪNG KHÁCH -->
            <div id="rcTicketStubsSection" style="margin-top:14px;">
                <div style="text-align:center; font-size:10.5px; color:#64748b; border-top:1.5px dashed #64748b; padding-top:8px; margin-bottom:10px; font-weight:700; letter-spacing:0.5px;">
                    ✂ -------- PHẦN VÉ VÀO RẠP (TÁCH RỜI TỪNG VÉ) --------
                </div>
                <div id="rcTicketStubsContainer"></div>
            </div>
        </div>

        <div class="modal-actions">
            <button type="button" class="btn btn-ghost" onclick="closeReceiptModal()">
                ✕ Đóng
            </button>
            <button type="button" class="btn btn-pink" onclick="window.print()">
                <i class="fa-solid fa-print" style="margin-right:6px;"></i> In hóa đơn (K80)
            </button>
        </div>
    </div>
</div>

<!-- MODAL THU TIỀN CHI TIẾT CHO HÓA ĐƠN CHỜ THANH TOÁN -->
<div class="modal-overlay" id="payModal">
    <div style="background:#ffffff; border-radius:16px; width:100%; max-width:500px; max-height:92vh; overflow-y:auto; padding:24px; box-shadow:0 20px 25px -5px rgba(0,0,0,0.2);">
        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:12px;">
            <h3 style="font-size:18px; font-weight:800; color:#0f172a; margin:0; display:flex; align-items:center; gap:8px;">
                <i class="fa-solid fa-money-bill-wave" style="color:#16a34a;"></i> Thu tiền hóa đơn <span id="payModalTitleCode" style="color:#e11d48;"></span>
            </h3>
            <button type="button" onclick="closePayModal()" style="border:none; background:#f1f5f9; width:30px; height:30px; border-radius:50%; cursor:pointer; font-size:16px; color:#64748b;">&times;</button>
        </div>

        <!-- Tóm tắt số tiền cần thu của hóa đơn -->
        <div style="background:#f8fafc; border:1px solid #e2e8f0; border-radius:12px; padding:12px 16px; margin-bottom:16px;">
            <div style="display:flex; justify-content:space-between; font-size:12.5px; color:#475569; margin-bottom:4px;">
                <span>Khách hàng:</span>
                <strong id="payModalCustomer" style="color:#0f172a;">Khách vãng lai</strong>
            </div>
            <div id="payModalItemsSummary" style="font-size:12px; color:#64748b; margin-bottom:6px; line-height:1.4;"></div>
            <div id="payModalSubtotalRow" style="display:none; justify-content:space-between; font-size:12.5px; color:#475569; margin-bottom:4px;">
                <span>Tạm tính:</span>
                <span id="payModalSubtotal">0 đ</span>
            </div>
            <div id="payModalDiscountRow" style="display:none; justify-content:space-between; font-size:12.5px; color:#16a34a; margin-bottom:4px;">
                <span>Giảm giá:</span>
                <span id="payModalDiscount">-0 đ</span>
            </div>
            <div style="display:flex; justify-content:space-between; align-items:center; padding-top:8px; margin-top:4px; border-top:2px dashed #cbd5e1;">
                <span style="font-size:13.5px; font-weight:800; color:#0f172a;">TỔNG CẦN THU:</span>
                <span id="payModalAmount" style="font-size:20px; font-weight:800; color:#e11d48;">0 đ</span>
            </div>
        </div>

        <!-- Phương thức thanh toán (giống trang Bán hàng / Thanh toán) -->
        <div style="margin-bottom:16px;">
            <label style="font-size:12px; font-weight:700; color:#334155; display:block; margin-bottom:8px;">PHƯƠNG THỨC THANH TOÁN:</label>
            <div class="pay-tabs">
                <button type="button" class="pay-tab-btn active" id="payTabBtn_cash" onclick="switchPayModalTab('cash')">
                    <i class="fa-solid fa-money-bill-wave"></i>
                    <span>Tiền mặt</span>
                </button>
                <button type="button" class="pay-tab-btn" id="payTabBtn_vietqr" onclick="switchPayModalTab('vietqr')">
                    <i class="fa-solid fa-qrcode"></i>
                    <span>Chuyển khoản QR</span>
                </button>
                <button type="button" class="pay-tab-btn" id="payTabBtn_card" onclick="switchPayModalTab('card')">
                    <i class="fa-solid fa-credit-card"></i>
                    <span>Thẻ POS</span>
                </button>
            </div>

            <!-- TAB 1: TIỀN MẶT -->
            <div class="pay-tab-content active" id="payTabContent_cash">
                <label style="font-size:12px; font-weight:700; color:#475569; display:block; margin-bottom:6px;">
                    TIỀN KHÁCH ĐƯA (VND)
                </label>
                <input type="text" id="payCashGiven" class="pay-input"
                       style="font-size:18px; font-weight:700; color:#0f172a; height:44px;"
                       placeholder="Nhập số tiền khách đưa..."
                       oninput="handlePayModalCashInput(this.value)">

                <div class="quick-cash-grid">
                    <button type="button" class="quick-cash-btn" onclick="setPayModalExactCash()">Đúng số tiền</button>
                    <button type="button" class="quick-cash-btn" onclick="setPayModalCash(100000)">100.000 đ</button>
                    <button type="button" class="quick-cash-btn" onclick="setPayModalCash(200000)">200.000 đ</button>
                    <button type="button" class="quick-cash-btn" onclick="setPayModalCash(300000)">300.000 đ</button>
                    <button type="button" class="quick-cash-btn" onclick="setPayModalCash(500000)">500.000 đ</button>
                    <button type="button" class="quick-cash-btn" onclick="setPayModalCash(1000000)">1.000.000 đ</button>
                </div>

                <div class="change-return-box">
                    <span style="font-size:13px; font-weight:700; color:#166534;">TIỀN TRẢ LẠI:</span>
                    <span class="val" id="payModalChangeReturn">Chưa nhập tiền khách đưa</span>
                </div>
            </div>

            <!-- TAB 2: CHUYỂN KHOẢN VIETQR -->
            <div class="pay-tab-content" id="payTabContent_vietqr">
                <div class="qr-display-box">
                    <img id="payModalVietQrImg" src="" alt="Mã VietQR" class="qr-img">
                    <div style="font-size:13px; font-weight:700; color:#0f172a;">QUÉT MÃ ĐỂ THANH TOÁN</div>
                    <div style="font-size:12px; color:#64748b; margin-top:2px;">
                        Ngân hàng: <strong>MBBank</strong> • STK: <strong>0912345678</strong>
                    </div>
                    <div style="font-size:12px; color:#e11d48; margin-top:2px;">
                        Nội dung CK: <strong id="payModalQrMemo">CINEMAX</strong>
                    </div>
                </div>
                <div style="margin-top:12px; padding:10px 12px; background:#fff1f2; border:1px solid #fecdd3; border-radius:10px; text-align:left;">
                    <label style="display:flex; align-items:center; gap:8px; cursor:pointer; font-size:12.5px; font-weight:700; color:#9f1239;">
                        <input type="checkbox" id="payChkQrReceived" style="width:17px; height:17px; accent-color:#e11d48; cursor:pointer;">
                        <span>Xác nhận đã nhận đủ tiền chuyển khoản trong tài khoản</span>
                    </label>
                </div>
            </div>

            <!-- TAB 3: THẺ NGÂN HÀNG -->
            <div class="pay-tab-content" id="payTabContent_card">
                <div style="background:#f8fafc; border:1px solid #e2e8f0; border-radius:10px; padding:14px;">
                    <label style="font-size:12px; font-weight:700; color:#475569; display:block; margin-bottom:6px;">
                        MÃ CHUẨN CHI / GIAO DỊCH POS
                    </label>
                    <input type="text" id="payCardAuthCode" class="pay-input" style="height:38px; background:#fff; font-size:13px;"
                           placeholder="Nhập mã chuẩn chi từ bill POS (VD: 048291)...">
                    <div style="font-size:11px; color:#64748b; margin-top:6px;">
                        Vui lòng quẹt thẻ khách trên thiết bị POS của ngân hàng trước khi xác nhận.
                    </div>
                </div>
                <div style="margin-top:12px; padding:10px 12px; background:#eff6ff; border:1px solid #bfdbfe; border-radius:10px; text-align:left;">
                    <label style="display:flex; align-items:center; gap:8px; cursor:pointer; font-size:12.5px; font-weight:700; color:#1e40af;">
                        <input type="checkbox" id="payChkCardReceived" style="width:17px; height:17px; accent-color:#2563eb; cursor:pointer;">
                        <span>Xác nhận giao dịch quẹt thẻ trên máy POS đã thành công</span>
                    </label>
                </div>
            </div>
        </div>

        <div style="display:flex; gap:10px; justify-content:flex-end; padding-top:10px; border-top:1px solid #e2e8f0;">
            <button type="button" class="btn btn-ghost" onclick="closePayModal()">Đóng</button>
            <button type="button" class="btn btn-pink" id="btnConfirmPay" onclick="submitPayNow()">
                <i class="fa-solid fa-check" style="margin-right:6px;"></i> Xác nhận đã thu tiền
            </button>
        </div>
    </div>
</div>

<script>
    function viewInvoiceDetail(id) {
        fetch('${pageContext.request.contextPath}/hoa-don?action=detail&id=' + id)
            .then(res => res.json())
            .then(data => {
                if (!data.success) {
                    alert(data.message || 'Không thể tải chi tiết hóa đơn!');
                    return;
                }

                document.getElementById('rcCode').textContent = '#' + data.maHienThi;
                document.getElementById('rcDate').textContent = data.ngayDat;
                document.getElementById('rcCashier').textContent = data.tenThuNgan;
                const rcCust = document.getElementById('rcCustomer');
                if (rcCust) {
                    rcCust.textContent = (data.tenKhachHang || 'Khách vãng lai') + (data.sdtKhachHang ? (' (' + data.sdtKhachHang + ')') : '');
                }
                document.getElementById('rcPaymentMethod').textContent = data.phuongThuc;
                const rcSub = document.getElementById('rcSubtotal');
                if (rcSub) rcSub.textContent = data.tamTinhFormatted || data.tongTienFormatted;
                const rcDiscRow = document.getElementById('rcDiscountRow');
                const rcDisc = document.getElementById('rcDiscount');
                if (rcDiscRow && rcDisc) {
                    if (data.tienGiam && parseFloat(data.tienGiam) > 0) {
                        rcDiscRow.style.display = 'flex';
                        rcDisc.textContent = '-' + (data.tienGiamFormatted || '0 đ');
                    } else {
                        rcDiscRow.style.display = 'none';
                    }
                }
                document.getElementById('rcTotalAmount').textContent = data.tongTienFormatted;
                const cashGivenRow = document.getElementById('rcCashGivenRow');
                const cashChangeRow = document.getElementById('rcCashChangeRow');
                if (cashGivenRow && cashChangeRow) {
                    if (window.lastPaidCashInfo && window.lastPaidCashInfo.maDatVe === data.maDatVe && window.lastPaidCashInfo.method === 'Tiền mặt') {
                        document.getElementById('rcCashGiven').textContent = formatPayVND(window.lastPaidCashInfo.cashGiven);
                        document.getElementById('rcCashChange').textContent = formatPayVND(window.lastPaidCashInfo.cashChange);
                        cashGivenRow.style.display = 'flex';
                        cashChangeRow.style.display = 'flex';
                    } else {
                        cashGivenRow.style.display = 'none';
                        cashChangeRow.style.display = 'none';
                    }
                }
                const barcodeValue = 'HD' + data.maDatVe;
                document.getElementById('rcBarcodeText').textContent = 'CINEMAX-' + barcodeValue;

                // Vẽ mã vạch chuẩn Code 128 bằng JsBarcode
                if (window.JsBarcode) {
                    try {
                        JsBarcode("#rcBarcodeSvg", barcodeValue, {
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

                // 1. Tóm tắt vé trong phần Hóa đơn
                const ticketsContainer = document.getElementById('rcTicketsContainer');
                const stubsSection = document.getElementById('rcTicketStubsSection');
                const stubsContainer = document.getElementById('rcTicketStubsContainer');
                ticketsContainer.innerHTML = '';
                if (stubsContainer) stubsContainer.innerHTML = '';

                const veList = data.veList || [];
                const hasCombo = data.comboList && data.comboList.length > 0;

                if (veList.length > 0) {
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
                    ticketsContainer.appendChild(summaryDiv);

                    // 2. Render từng cuống vé rời thông minh (1 vé gọn / nhóm nhiều vé tách Vé 1/N...)
                    if (stubsSection && stubsContainer) {
                        stubsSection.style.display = 'block';
                        const totalTickets = veList.length;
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
                                    <span>Số HĐ: <strong>#\${data.maHienThi || ('HD' + data.maDatVe)}</strong></span>
                                </div>
                                <div class="receipt-row" style="align-items:center; margin-top:4px; padding-top:4px; border-top:1px dotted #e2e8f0;">
                                    <span>Ghế: <strong style="font-size:16px; color:#e11d48;">\${v.tenGhe}</strong></span>
                                    <span>Giá: <strong>\${v.giaVeFormatted}</strong></span>
                                </div>
                                <div style="text-align:center; margin-top:6px; padding-top:6px; border-top:1px dotted #cbd5e1;">
                                    <svg class="rc-ticket-barcode" data-code="\${ticketBarcode}" style="max-width:100%; height:34px; margin:0 auto; display:block;"></svg>
                                    <div style="font-size:10.5px; font-family:monospace; font-weight:700; color:#334155;">\${ticketBarcode}</div>
                                </div>
                                \${hasCombo ? '<div style="font-size:10px; color:#b45309; text-align:center; margin-top:4px; font-weight:700;">* Nhận bắp nước theo Hóa đơn #' + (data.maHienThi || ('HD' + data.maDatVe)) + '</div>' : ''}
                                <div style="font-size:9.5px; color:#64748b; text-align:center; margin-top:3px;">
                                    Có mặt trước giờ chiếu 15-30p • Chỉ có giá trị cho 01 khách
                                </div>
                            `;
                            stubsContainer.appendChild(stub);
                        });
                        if (window.JsBarcode) {
                            stubsContainer.querySelectorAll('.rc-ticket-barcode').forEach(svg => {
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
                    }
                } else {
                    ticketsContainer.innerHTML = '<div style="font-style:italic; font-size:11px; color:#94a3b8;">Không có thông tin vé</div>';
                    if (stubsSection) stubsSection.style.display = 'none';
                }

                // Render combo
                const comboWrapper = document.getElementById('rcComboWrapper');
                const combosContainer = document.getElementById('rcCombosContainer');
                combosContainer.innerHTML = '';
                if (data.comboList && data.comboList.length > 0) {
                    comboWrapper.style.display = 'block';
                    data.comboList.forEach(c => {
                        const div = document.createElement('div');
                        div.className = 'receipt-row';
                        div.innerHTML = `
                            <span><strong>\${c.soLuong}x</strong> \${c.tenCombo}</span>
                            <span>\${c.thanhTienFormatted}</span>
                        `;
                        combosContainer.appendChild(div);
                    });
                } else {
                    comboWrapper.style.display = 'none';
                }

                document.getElementById('receiptModal').classList.add('active');
            })
            .catch(err => {
                console.error(err);
                alert('Có lỗi khi kết nối tới máy chủ!');
            });
    }

    function closeReceiptModal() {
        document.getElementById('receiptModal').classList.remove('active');
        // Nếu vừa in xong đơn vừa thu tiền thì reload để cập nhật bảng
        if (window.needsReloadAfterPrint) {
            window.location.reload();
        }
    }

    let currentPayingId = null;
    let currentPayingTotal = 0;
    let currentPayModalMethod = 'Tiền mặt';

    function formatPayVND(num) {
        return new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(num || 0);
    }

    function openPayModal(maDatVe, tongTien, tongTienFormatted) {
        currentPayingId = maDatVe;
        currentPayingTotal = parseFloat(tongTien) || 0;
        currentPayModalMethod = 'Tiền mặt';

        document.getElementById('payModalTitleCode').textContent = '#HD' + maDatVe;
        document.getElementById('payModalAmount').textContent = tongTienFormatted || formatPayVND(currentPayingTotal);
        document.getElementById('payModalCustomer').textContent = 'Đang tải...';
        document.getElementById('payModalItemsSummary').textContent = '';
        document.getElementById('payModalSubtotalRow').style.display = 'none';
        document.getElementById('payModalDiscountRow').style.display = 'none';

        const cashInput = document.getElementById('payCashGiven');
        if (cashInput) cashInput.value = '';
        const chkQr = document.getElementById('payChkQrReceived');
        if (chkQr) chkQr.checked = false;
        const cardCode = document.getElementById('payCardAuthCode');
        if (cardCode) cardCode.value = '';
        const chkCard = document.getElementById('payChkCardReceived');
        if (chkCard) chkCard.checked = false;

        const btn = document.getElementById('btnConfirmPay');
        if (btn) {
            btn.disabled = false;
            btn.innerHTML = '<i class="fa-solid fa-check" style="margin-right:6px;"></i> Xác nhận đã thu tiền';
        }

        switchPayModalTab('cash');
        calculatePayModalChange();
        updatePayModalVietQr();

        document.getElementById('payModal').classList.add('active');

        // Tải thêm thông tin chi tiết hóa đơn (khách hàng, tạm tính, giảm giá, vé & combo)
        fetch('${pageContext.request.contextPath}/hoa-don?action=detail&id=' + maDatVe)
            .then(res => res.json())
            .then(data => {
                if (!data || !data.success || currentPayingId !== maDatVe) return;
                if (data.tongTien !== undefined && data.tongTien !== null) {
                    currentPayingTotal = parseFloat(data.tongTien) || currentPayingTotal;
                    document.getElementById('payModalAmount').textContent = data.tongTienFormatted || formatPayVND(currentPayingTotal);
                }
                const custText = (data.tenKhachHang || 'Khách vãng lai') + (data.sdtKhachHang ? (' (' + data.sdtKhachHang + ')') : '');
                document.getElementById('payModalCustomer').textContent = custText;

                const subRow = document.getElementById('payModalSubtotalRow');
                const discRow = document.getElementById('payModalDiscountRow');
                if (data.tienGiam && parseFloat(data.tienGiam) > 0) {
                    subRow.style.display = 'flex';
                    document.getElementById('payModalSubtotal').textContent = data.tamTinhFormatted || '';
                    discRow.style.display = 'flex';
                    document.getElementById('payModalDiscount').textContent = '-' + (data.tienGiamFormatted || '0 đ');
                }

                const parts = [];
                if (data.veList && data.veList.length > 0) {
                    const seats = data.veList.map(v => v.tenGhe).join(', ');
                    const movie = data.veList[0].tenPhim || 'Vé phim';
                    parts.push(data.veList.length + ' vé ' + movie + ' (' + seats + ')');
                }
                if (data.comboList && data.comboList.length > 0) {
                    const combos = data.comboList.map(c => c.soLuong + 'x ' + c.tenCombo).join(', ');
                    parts.push(combos);
                }
                document.getElementById('payModalItemsSummary').textContent = parts.join(' • ');

                calculatePayModalChange();
                updatePayModalVietQr();
            })
            .catch(() => {});
    }

    function switchPayModalTab(tabKey) {
        document.querySelectorAll('#payModal .pay-tab-btn').forEach(b => b.classList.remove('active'));
        document.querySelectorAll('#payModal .pay-tab-content').forEach(c => c.classList.remove('active'));

        if (tabKey === 'cash') {
            document.getElementById('payTabBtn_cash').classList.add('active');
            document.getElementById('payTabContent_cash').classList.add('active');
            currentPayModalMethod = 'Tiền mặt';
        } else if (tabKey === 'vietqr') {
            document.getElementById('payTabBtn_vietqr').classList.add('active');
            document.getElementById('payTabContent_vietqr').classList.add('active');
            currentPayModalMethod = 'Chuyển khoản (VietQR)';
            updatePayModalVietQr();
        } else if (tabKey === 'card') {
            document.getElementById('payTabBtn_card').classList.add('active');
            document.getElementById('payTabContent_card').classList.add('active');
            currentPayModalMethod = 'Thẻ ngân hàng';
        }
    }

    function handlePayModalCashInput() {
        calculatePayModalChange();
    }

    function setPayModalCash(amt) {
        const cashInput = document.getElementById('payCashGiven');
        if (cashInput) {
            cashInput.value = new Intl.NumberFormat('vi-VN').format(amt);
        }
        calculatePayModalChange();
    }

    function setPayModalExactCash() {
        setPayModalCash(currentPayingTotal);
    }

    function calculatePayModalChange() {
        const cashInput = document.getElementById('payCashGiven');
        const el = document.getElementById('payModalChangeReturn');
        if (!cashInput || !el) return;

        const raw = cashInput.value.replace(/[^0-9]/g, '');
        if (!raw || raw.trim() === '') {
            el.textContent = 'Chưa nhập tiền khách đưa';
            el.style.color = '#64748b';
            return;
        }
        const given = parseFloat(raw) || 0;
        const change = given - currentPayingTotal;
        if (change >= 0) {
            el.textContent = formatPayVND(change);
            el.style.color = '#16a34a';
        } else {
            el.textContent = 'Còn thiếu ' + formatPayVND(Math.abs(change));
            el.style.color = '#dc2626';
        }
    }

    function updatePayModalVietQr() {
        if (!currentPayingId) return;
        const memo = 'CINEMAX HD' + currentPayingId;
        const qrUrl = 'https://api.vietqr.io/image/970422-0912345678-compact.png?amount=' + Math.round(currentPayingTotal)
            + '&addInfo=' + encodeURIComponent(memo)
            + '&accountName=RAP%20PHIM%20CINEMAX';
        const img = document.getElementById('payModalVietQrImg');
        if (img) img.src = qrUrl;
        const memoEl = document.getElementById('payModalQrMemo');
        if (memoEl) memoEl.textContent = memo;
    }

    function closePayModal() {
        document.getElementById('payModal').classList.remove('active');
        currentPayingId = null;
    }

    function submitPayNow() {
        if (!currentPayingId) return;

        let cashGiven = 0;
        let cashChange = 0;

        if (currentPayModalMethod === 'Tiền mặt') {
            const cashInput = document.getElementById('payCashGiven');
            const raw = cashInput ? cashInput.value.replace(/[^0-9]/g, '') : '';
            if (!raw || raw.trim() === '') {
                alert('Vui lòng nhập số tiền khách đưa (hoặc bấm "Đúng số tiền") trước khi xác nhận!');
                if (cashInput) cashInput.focus();
                return;
            }
            cashGiven = parseFloat(raw) || 0;
            if (cashGiven < currentPayingTotal) {
                const missing = currentPayingTotal - cashGiven;
                alert('Số tiền khách đưa chưa đủ để thanh toán! Còn thiếu ' + formatPayVND(missing) + '.');
                if (cashInput) cashInput.focus();
                return;
            }
            cashChange = cashGiven - currentPayingTotal;
        } else if (currentPayModalMethod === 'Chuyển khoản (VietQR)') {
            const chk = document.getElementById('payChkQrReceived');
            if (!chk || !chk.checked) {
                alert('Vui lòng kiểm tra tài khoản ngân hàng và tích xác nhận "Đã nhận đủ tiền chuyển khoản"!');
                if (chk) chk.focus();
                return;
            }
        } else if (currentPayModalMethod === 'Thẻ ngân hàng') {
            const chk = document.getElementById('payChkCardReceived');
            if (!chk || !chk.checked) {
                alert('Vui lòng quẹt thẻ khách trên máy POS và tích xác nhận giao dịch thành công!');
                if (chk) chk.focus();
                return;
            }
        }

        let confirmMsg = 'XÁC NHẬN THU TIỀN HÓA ĐƠN #HD' + currentPayingId + ':\n'
            + '• Tổng tiền cần thu: ' + formatPayVND(currentPayingTotal) + '\n'
            + '• Hình thức: ' + currentPayModalMethod;
        if (currentPayModalMethod === 'Tiền mặt') {
            confirmMsg += '\n• Tiền khách đưa: ' + formatPayVND(cashGiven)
                + '\n• Tiền trả lại khách: ' + formatPayVND(cashChange);
        }
        confirmMsg += '\n\nBạn có chắc chắn muốn hoàn tất hóa đơn này?';
        if (!confirm(confirmMsg)) {
            return;
        }

        const payingId = currentPayingId;
        const payingMethod = currentPayModalMethod;

        const btn = document.getElementById('btnConfirmPay');
        btn.disabled = true;
        btn.innerHTML = '<i class="fa-solid fa-spinner fa-spin"></i> Đang xử lý...';

        fetch('${pageContext.request.contextPath}/hoa-don?action=payNow&maCa=${caDangMo != null ? caDangMo.maCa : 0}&id=' + payingId + '&phuongThuc=' + encodeURIComponent(payingMethod), {method: 'POST'})
            .then(res => res.json())
            .then(data => {
                if (data.success) {
                    window.needsReloadAfterPrint = true;
                    window.lastPaidCashInfo = {
                        maDatVe: data.maDatVe,
                        method: payingMethod,
                        cashGiven: cashGiven,
                        cashChange: cashChange
                    };
                    closePayModal();
                    alert(data.message || 'Đã thu tiền và hoàn tất hóa đơn thành công!');
                    // Mở modal in vé ngay lập tức
                    viewInvoiceDetail(data.maDatVe);
                } else {
                    alert(data.message || 'Không thể cập nhật thu tiền!');
                    btn.disabled = false;
                    btn.innerHTML = '<i class="fa-solid fa-check" style="margin-right:6px;"></i> Xác nhận đã thu tiền';
                }
            })
            .catch(err => {
                console.error(err);
                alert('Lỗi kết nối tới máy chủ!');
                btn.disabled = false;
                btn.innerHTML = '<i class="fa-solid fa-check" style="margin-right:6px;"></i> Xác nhận đã thu tiền';
            });
    }

    function cancelInvoice(maDatVe) {
        if (!confirm('Bạn có chắc chắn muốn HỦY hóa đơn #HD' + maDatVe + ' không?\nCác ghế đã giữ sẽ được giải phóng lại cho phòng chiếu.')) {
            return;
        }

        fetch('${pageContext.request.contextPath}/hoa-don?action=cancel&maCa=${caDangMo != null ? caDangMo.maCa : 0}&id=' + maDatVe, {method: 'POST'})
            .then(res => res.json())
            .then(data => {
                if (data.success) {
                    alert(data.message || 'Đã hủy hóa đơn thành công!');
                    window.location.reload();
                } else {
                    alert(data.message || 'Không thể hủy hóa đơn!');
                }
            })
            .catch(err => {
                console.error(err);
                alert('Lỗi kết nối tới máy chủ khi hủy hóa đơn!');
            });
    }

    // Đóng khi click ngoài modal
    document.getElementById('receiptModal').addEventListener('click', function(e) {
        if (e.target === this) {
            closeReceiptModal();
        }
    });
    document.getElementById('payModal').addEventListener('click', function(e) {
        if (e.target === this) {
            closePayModal();
        }
    });

    function toggleSubmenu(button) {
        const parent = button.parentElement;
        parent.classList.toggle('open');
    }

    // Điều khiển phân trang
    function changePage(pageNum) {
        if (!pageNum || pageNum < 1) pageNum = 1;
        document.getElementById('pageNumberInput').value = pageNum;
        document.getElementById('invoiceFilterForm').submit();
    }

    function changePageSize(size) {
        document.getElementById('pageSizeInput').value = size;
        document.getElementById('pageNumberInput').value = 1;
        document.getElementById('invoiceFilterForm').submit();
    }

</script>
<script>
    window.addEventListener('DOMContentLoaded', function() {
        if (typeof jQuery !== 'undefined' && jQuery.fn.select2) {
            jQuery('.select2-invoice').select2({ width: '100%' });
        }
    });
</script>
</body>
</html>
