<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản Lý Ca Bán Hàng - Rạp Chiếu Phim CINEMAX</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/cinema-theme.css?v=13">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        .shift-content { padding: 16px 20px; min-width: 0; }
        .ca-card {
            background: #fff;
            border: 1px solid #e2e8f0;
            border-radius: 14px;
            padding: 16px 18px;
            box-shadow: 0 2px 8px rgba(15, 23, 42, 0.03);
            min-width: 0;
        }
        .ca-card-title {
            font-size: 14px;
            font-weight: 800;
            color: #0f172a;
            margin: 0 0 12px 0;
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 8px;
        }
        .open-shift-grid {
            display: grid;
            grid-template-columns: 1.5fr 1fr;
            gap: 16px;
            align-items: start;
        }
        @media (max-width: 960px) {
            .open-shift-grid { grid-template-columns: 1fr; }
        }
        .nv-list-box {
            border: 1px solid #cbd5e1;
            border-radius: 10px;
            max-height: 210px;
            overflow-y: auto;
            background: #fff;
            margin-top: 6px;
        }
        .nv-row-item {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            padding: 8px 11px;
            border-bottom: 1px solid #f1f5f9;
            font-size: 12.5px;
            cursor: pointer;
            transition: background 0.12s;
        }
        .nv-row-item:last-child { border-bottom: none; }
        .nv-row-item:hover:not(.disabled) { background: #fff1f2; }
        .nv-row-item.selected { background: #fef2f2; }
        .nv-row-item.disabled {
            background: #f8fafc;
            color: #94a3b8;
            cursor: not-allowed;
            opacity: 0.85;
        }
        .nv-chips {
            display: flex;
            flex-wrap: wrap;
            gap: 6px;
            margin-top: 6px;
            min-height: 22px;
        }
        .nv-chip {
            display: inline-flex;
            align-items: center;
            gap: 5px;
            background: #fff1f2;
            border: 1px solid #fecdd3;
            color: #be123c;
            padding: 2px 8px;
            border-radius: 999px;
            font-size: 11.5px;
            font-weight: 700;
        }
        .rpt-section-title {
            font-size: 11.5px;
            font-weight: 800;
            text-transform: uppercase;
            color: #0f172a;
            letter-spacing: 0.3px;
            margin: 8px 0 4px 0;
        }
        .kpi-row {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 14px;
            margin-bottom: 16px;
        }
        @media (max-width: 1050px) {
            .kpi-row { grid-template-columns: repeat(2, 1fr); }
        }
        .kpi-card {
            background: #fff;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            padding: 13px 15px;
            box-shadow: 0 1px 4px rgba(15, 23, 42, 0.03);
        }
        .kpi-label {
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
            color: #64748b;
            margin-bottom: 4px;
        }
        .kpi-val {
            font-size: 19px;
            font-weight: 800;
            color: #0f172a;
        }
        .kpi-sub {
            font-size: 11.5px;
            color: #64748b;
            margin-top: 4px;
            line-height: 1.4;
        }
        .shift-two-col {
            display: grid;
            grid-template-columns: 380px 1fr;
            gap: 16px;
            align-items: start;
        }
        @media (max-width: 1024px) {
            .shift-two-col { grid-template-columns: 1fr; }
        }
        .rpt-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            font-size: 12.8px;
            color: #334155;
            padding: 4px 0;
        }
        .rpt-row.sub { font-size: 12px; color: #64748b; padding-left: 10px; }
        .rpt-divider { border-top: 1px dashed #e2e8f0; margin: 8px 0; }
        .ipos-tabs {
            display: flex;
            gap: 4px;
            border-bottom: 2px solid #e2e8f0;
            margin-bottom: 12px;
            flex-wrap: wrap;
        }
        .ipos-tab-btn {
            border: none;
            background: transparent;
            padding: 8px 14px;
            font-size: 12.8px;
            font-weight: 700;
            color: #64748b;
            cursor: pointer;
            border-bottom: 2.5px solid transparent;
            margin-bottom: -2px;
        }
        .ipos-tab-btn.active { color: #e11d48; border-bottom-color: #e11d48; }
        .ipos-tab-panel { display: none; }
        .ipos-tab-panel.active { display: block; }
        .badge-loai {
            display: inline-flex;
            align-items: center;
            gap: 4px;
            padding: 3px 9px;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 700;
            white-space: nowrap;
        }
        .badge-thu { background: #dcfce7; color: #15803d; border: 1px solid #86efac; }
        .badge-chi { background: #fee2e2; color: #b91c1c; border: 1px solid #fecaca; }
        .badge-wait { background: #fef3c7; color: #b45309; border: 1px solid #fde68a; }
        .badge-info { background: #e0f2fe; color: #0369a1; border: 1px solid #bae6fd; }
        .preset-row { display: flex; flex-wrap: wrap; gap: 6px; margin-top: 6px; }
        .preset-btn {
            border: 1px solid #cbd5e1;
            background: #f8fafc;
            color: #334155;
            font-size: 11.5px;
            font-weight: 700;
            padding: 3px 9px;
            border-radius: 7px;
            cursor: pointer;
        }
        .preset-btn:hover { border-color: #e11d48; color: #e11d48; background: #fff1f2; }
        .close-actions { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; margin-top: 10px; }
        .btn-orange {
            background: #ea580c;
            color: #fff;
            border: none;
            border-radius: 8px;
            padding: 9px 10px;
            font-weight: 700;
            font-size: 12px;
            cursor: pointer;
        }
        .btn-orange:hover { background: #c2410c; }
        .shift-history th, .shift-history td { white-space: nowrap; }
        .nv-picker { position: relative; }
        .nv-dropdown {
            display: none;
            position: absolute;
            left: 0;
            right: 0;
            top: calc(100% + 4px);
            background: #fff;
            border: 1px solid #cbd5e1;
            border-radius: 10px;
            box-shadow: 0 12px 24px rgba(15, 23, 42, 0.14);
            max-height: 230px;
            overflow-y: auto;
            z-index: 500;
        }
        .nv-dropdown.open { display: block; }
        .nv-option {
            padding: 8px 12px;
            cursor: pointer;
            border-bottom: 1px solid #f1f5f9;
            font-size: 12.5px;
        }
        .nv-option:last-child { border-bottom: none; }
        .nv-option:hover { background: #fff1f2; }
        .nv-option-sub { font-size: 11px; color: #64748b; margin-top: 2px; }

        /* Modal In Báo Cáo Chốt Ca */
        .print-modal-overlay {
            display: none;
            position: fixed;
            inset: 0;
            background: rgba(15, 23, 42, 0.55);
            z-index: 9999;
            align-items: center;
            justify-content: center;
            padding: 16px;
        }
        .print-modal-overlay.active { display: flex; }
        .print-modal-box {
            background: #fff;
            border-radius: 14px;
            width: 100%;
            max-width: 400px;
            max-height: 90vh;
            overflow-y: auto;
            box-shadow: 0 20px 40px rgba(15, 23, 42, 0.25);
        }
        #printableShiftReport { padding: 18px 20px; color: #0f172a; }
        @media print {
            @page { size: 80mm auto; margin: 2mm; }
            body { background: #fff !important; margin: 0 !important; padding: 0 !important; }
            .app-shell, .print-modal-actions { display: none !important; }
            .print-modal-overlay { display: block !important; position: static !important; background: none !important; padding: 0 !important; }
            .print-modal-box { display: block !important; max-width: 80mm !important; width: 80mm !important; max-height: none !important; overflow: visible !important; box-shadow: none !important; border-radius: 0 !important; margin: 0 auto !important; }
            #printableShiftReport { padding: 2mm !important; }
        }
    </style>
</head>
<body>
<div class="app-shell">
    <c:choose>
        <c:when test="${!isManager}">
            <jsp:include page="/menunv.jsp" />
        </c:when>
        <c:otherwise>
            <jsp:include page="/menuadmin.jsp" />
        </c:otherwise>
    </c:choose>

    <div class="main-wrapper" style="background:#f8fafc;">
        <header class="topbar" style="display:flex; justify-content:space-between; align-items:center;">
            <div class="topbar-left" style="display:flex; align-items:center; gap:12px;">
                <button type="button" class="mobile-menu-btn" onclick="toggleSidebar()">☰</button>
                <div>
                    <h2 style="margin:0; font-size:19px; font-weight:800; color:#0f172a;">QUẢN LÝ CA BÁN HÀNG</h2>
                    <span style="font-size:12px; color:#64748b;">Mở ca, phân công nhân viên đứng quầy, theo dõi thu chi &amp; chốt ca</span>
                </div>
            </div>
            <div style="display:flex; align-items:center; gap:8px;">
                <c:if test="${caDangMo != null}">
                    <span class="badge-loai badge-thu">● ${caDangMo.tenCa} (#Ca${caDangMo.maCa})</span>
                    <c:if test="${duocBanTrongCa}">
                        <a href="${pageContext.request.contextPath}/ban-ve" class="btn btn-pink btn-sm" style="text-decoration:none;">
                            <i class="fa-solid fa-ticket" style="margin-right:5px;"></i> Vào quầy POS
                        </a>
                    </c:if>
                </c:if>
            </div>
        </header>

        <main class="content-area shift-content">
            <c:if test="${not empty flashSuccess}">
                <div style="background:#dcfce7; border:1px solid #86efac; color:#166534; padding:10px 14px; border-radius:10px; margin-bottom:14px; font-weight:600; font-size:13px;">
                    <i class="fa-solid fa-circle-check" style="margin-right:6px;"></i> <c:out value="${flashSuccess}"/>
                </div>
            </c:if>
            <c:if test="${not empty flashError}">
                <div style="background:#fee2e2; border:1px solid #fecaca; color:#991b1b; padding:10px 14px; border-radius:10px; margin-bottom:14px; font-weight:600; font-size:13px;">
                    <i class="fa-solid fa-triangle-exclamation" style="margin-right:6px;"></i> <c:out value="${flashError}"/>
                </div>
            </c:if>

            <c:choose>
                <c:when test="${!migrationReady}">
                    <div class="ca-card" style="border-left:5px solid #e11d48;">
                        <h3 style="margin:0 0 8px 0; color:#9f1239;">Chưa cài đặt bảng Ca Bán Hàng trong SQL Server</h3>
                        <p style="margin:0; color:#475569; font-size:13.5px;">
                            Mở SSMS, chọn database <strong>QuanLyDatVeRapPhim</strong> và chạy file
                            <code>database/ca_ban_hang_migration.sql</code> rồi tải lại trang.
                        </p>
                    </div>
                </c:when>

                <%-- GIAO DIỆN GỌN CHO NHÂN VIÊN XEM TRẠNG THÁI CA ĐƯỢC PHÂN CÔNG --%>
                <c:when test="${!isManager}">
                    <div class="ca-card" style="border-top:4px solid ${duocBanTrongCa ? '#16a34a' : '#f59e0b'};">
                        <c:choose>
                            <c:when test="${caDangMo == null}">
                                <h3 style="margin:0 0 6px 0; color:#92400e;">⏳ Hiện chưa có ca bán hàng nào đang mở</h3>
                                <p style="margin:0; color:#475569; font-size:13.5px;">
                                    Vui lòng báo <strong>Quản lý</strong> mở ca và phân công bạn đứng quầy để bắt đầu bán vé.
                                </p>
                            </c:when>
                            <c:when test="${duocBanTrongCa}">
                                <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:12px;">
                                    <div>
                                        <span class="badge-loai badge-thu" style="margin-bottom:6px;">● Đang được phân công đứng ca</span>
                                        <h3 style="margin:0 0 4px 0; color:#0f172a;">${caDangMo.tenCa} (#Ca${caDangMo.maCa}) — Ngày ${caDangMo.ngayKinhDoanhFormatted}</h3>
                                        <div style="font-size:13px; color:#475569;">
                                            Mở lúc: <strong>${caDangMo.moLucVnFormatted}</strong> &bull;
                                            Quản lý mở: <strong><c:out value="${caDangMo.tenNguoiMo}"/></strong> &bull;
                                            NV đứng ca: <strong><c:out value="${caDangMo.tenNhanVien}"/></strong>
                                        </div>
                                    </div>
                                    <a href="${pageContext.request.contextPath}/ban-ve" class="btn btn-pink" style="text-decoration:none; font-weight:700;">
                                        <i class="fa-solid fa-ticket" style="margin-right:6px;"></i> Vào quầy bán vé (POS) →
                                    </a>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <h3 style="margin:0 0 6px 0; color:#9f1239;">Ca hiện tại (#Ca${caDangMo.maCa}) đang phân công cho nhân viên khác</h3>
                                <p style="margin:0; color:#475569; font-size:13.5px;">
                                    Nhân viên đang đứng ca: <strong><c:out value="${caDangMo.tenNhanVien}"/></strong>.
                                    Bạn vẫn có thể dùng màn hình <strong>Soát vé (Check-in)</strong> bình thường.
                                </p>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </c:when>

                <%-- GIAO DIỆN ĐẦY ĐỦ, GỌN ĐẸP CHO QUẢN LÝ (ADMIN) --%>
                <c:otherwise>
                    <!-- 1. THANH MỞ CA & PHÂN CÔNG NHÂN VIÊN (FULL-WIDTH KHI CHƯA CÓ CA MỞ) -->
                    <c:if test="${caDangMo == null}">
                        <div class="ca-card" style="margin-bottom:16px; border-top:4px solid #e11d48;">
                            <div class="ca-card-title" style="margin-bottom:10px;">
                                <span><i class="fa-solid fa-door-open" style="color:#e11d48; margin-right:6px;"></i> Mở ca bán hàng &amp; Phân công nhân viên đứng quầy</span>
                                <div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap;">
                                    <span class="badge-loai badge-thu">Sẵn sàng: ${soNvSanSang}/${listNhanVien.size()} NV</span>
                                    <span class="badge-loai badge-wait">${khungCa != null ? khungCa.ten : 'Ca hiện tại'}</span>
                                </div>
                            </div>
                            <form id="openShiftForm" action="${pageContext.request.contextPath}/ca-ban-hang" method="post" onsubmit="return validateOpenShiftForm()">
                                <input type="hidden" name="action" value="moCa">
                                <div class="open-shift-grid">
                                    <!-- CỘT CHỌN NHIỀU NHÂN VIÊN + XEM TRẠNG THÁI LÀM VIỆC HÔM NAY -->
                                    <div>
                                        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:5px; gap:8px;">
                                            <label for="nvSearchInput" style="font-size:12px; font-weight:700; color:#334155; margin:0;">
                                                CHỌN NHÂN VIÊN ĐỨNG QUẦY * <span style="font-weight:500; color:#64748b;">(1 – 5 người/ca)</span>
                                            </label>
                                            <span id="nvSelectedCount" class="badge-loai badge-info">Đã chọn: 0 / 5 NV</span>
                                        </div>
                                        <input type="text" id="nvSearchInput" class="form-control" autocomplete="off"
                                               style="height:38px; font-size:13px;"
                                               placeholder="🔍 Tìm nhanh theo tên, email, SĐT hoặc username..."
                                               oninput="filterNvRows(this.value)">
                                        <div class="nv-list-box" id="nvListBox">
                                            <c:choose>
                                                <c:when test="${empty listNhanVien}">
                                                    <div style="padding:14px; text-align:center; font-size:12.5px; color:#94a3b8;">
                                                        Chưa có tài khoản nhân viên nào đang hoạt động (Quản lý sẽ trực tiếp đứng ca).
                                                    </div>
                                                </c:when>
                                                <c:otherwise>
                                                    <c:forEach items="${listNhanVien}" var="nv">
                                                        <c:set var="stHomNay" value="${trangThaiNvHomNay[nv.maTK]}" />
                                                        <c:set var="isBusy" value="${not empty stHomNay}" />
                                                        <label class="nv-row-item ${isBusy ? 'disabled' : ''}"
                                                               data-search="<c:out value='${nv.hoTen}'/> <c:out value='${nv.email}'/> <c:out value='${nv.soDienThoai}'/> <c:out value='${nv.username}'/>">
                                                            <div style="display:flex; align-items:center; gap:9px; min-width:0;">
                                                                <input type="checkbox" name="maNhanVienIds" value="${nv.maTK}"
                                                                       data-name="<c:out value='${nv.hoTen}'/>"
                                                                       ${isBusy ? 'disabled' : ''}
                                                                       onchange="onToggleNvCheckbox(this)"
                                                                       style="width:16px; height:16px; accent-color:#e11d48; cursor:${isBusy ? 'not-allowed' : 'pointer'};">
                                                                <div style="min-width:0;">
                                                                    <div style="font-weight:700; color:${isBusy ? '#64748b' : '#0f172a'};">
                                                                        <c:out value="${nv.hoTen}"/>
                                                                        <span style="font-weight:500; color:#94a3b8;">(@<c:out value="${nv.username}"/>)</span>
                                                                    </div>
                                                                    <div style="font-size:11px; color:#64748b; white-space:nowrap; overflow:hidden; text-overflow:ellipsis;">
                                                                        <c:if test="${not empty nv.email}"><i class="fa-regular fa-envelope"></i> <c:out value="${nv.email}"/></c:if>
                                                                        <c:if test="${not empty nv.soDienThoai}"> &bull; <i class="fa-solid fa-phone" style="font-size:10px;"></i> <c:out value="${nv.soDienThoai}"/></c:if>
                                                                    </div>
                                                                </div>
                                                            </div>
                                                            <c:choose>
                                                                <c:when test="${isBusy}">
                                                                    <span class="badge-loai badge-chi" title="Mỗi nhân viên chỉ làm tối đa 1 ca/ngày">
                                                                        <i class="fa-solid fa-ban"></i> <c:out value="${stHomNay}"/>
                                                                    </span>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <span class="badge-loai badge-thu">● Sẵn sàng</span>
                                                                </c:otherwise>
                                                            </c:choose>
                                                        </label>
                                                    </c:forEach>
                                                    <div id="nvNoMatch" style="display:none; padding:12px; text-align:center; font-size:12px; color:#94a3b8;">
                                                        Không tìm thấy nhân viên nào khớp từ khóa.
                                                    </div>
                                                </c:otherwise>
                                            </c:choose>
                                        </div>
                                        <div class="nv-chips" id="nvSelectedChips"></div>
                                        <div style="font-size:11px; color:#64748b; margin-top:3px;">
                                            <i class="fa-solid fa-circle-info" style="color:#0284c7;"></i>
                                            Quy định ca: Nhân viên đã đứng 1 ca trong hôm nay sẽ bị khóa không chọn trùng ca sau.
                                        </div>
                                    </div>

                                    <!-- CỘT TIỀN MẶT ĐẦU CA & NÚT MỞ CA -->
                                    <div style="background:#f8fafc; border:1px solid #e2e8f0; border-radius:12px; padding:14px;">
                                        <label for="inputTienDauCa" style="font-size:12px; font-weight:700; color:#334155; display:block; margin-bottom:5px;">
                                            TIỀN MẶT ĐẦU CA (VND) *
                                        </label>
                                        <c:if test="${lastClosedCa != null && lastClosedCa.tienThucDem != null}">
                                            <div style="font-size:11.5px; color:#0369a1; background:#e0f2fe; padding:5px 9px; border-radius:7px; margin-bottom:8px;">
                                                💡 Tiền bàn giao ca trước (#Ca${lastClosedCa.maCa}): <strong>${lastClosedCa.tienThucDemFormatted}</strong>
                                            </div>
                                        </c:if>
                                        <input type="number" id="inputTienDauCa" name="tienDauCa" min="0" step="1000" required
                                               class="form-control" style="font-size:17px; font-weight:800; height:42px;"
                                               value="${lastClosedCa != null && lastClosedCa.tienThucDem != null ? lastClosedCa.tienThucDem.longValue() : 1000000}">
                                        <div class="preset-row" style="margin-bottom:14px;">
                                            <button type="button" class="preset-btn" onclick="document.getElementById('inputTienDauCa').value=0">0 đ</button>
                                            <button type="button" class="preset-btn" onclick="document.getElementById('inputTienDauCa').value=500000">500.000 đ</button>
                                            <button type="button" class="preset-btn" onclick="document.getElementById('inputTienDauCa').value=1000000">1.000.000 đ</button>
                                            <button type="button" class="preset-btn" onclick="document.getElementById('inputTienDauCa').value=2000000">2.000.000 đ</button>
                                        </div>
                                        <button type="submit" class="btn btn-pink" style="width:100%; height:44px; font-weight:800; font-size:14px;">
                                            <i class="fa-solid fa-play" style="margin-right:6px;"></i> MỞ CA BÁN HÀNG NGAY
                                        </button>
                                    </div>
                                </div>
                            </form>
                        </div>
                    </c:if>

                    <!-- 2. CHI TIẾT CA ĐANG MỞ HOẶC CA ĐANG XEM -->
                    <c:if test="${caDangXem != null}">
                        <!-- THANH THÔNG TIN CA NGANG GỌN -->
                        <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px; background:${caDangXem.dangMo ? '#ecfdf5' : '#f1f5f9'}; border:1px solid ${caDangXem.dangMo ? '#86efac' : '#cbd5e1'}; padding:10px 16px; border-radius:12px; margin-bottom:14px;">
                            <div style="display:flex; align-items:center; gap:10px; flex-wrap:wrap; font-size:13px; color:#0f172a;">
                                <span class="badge-loai ${caDangXem.dangMo ? 'badge-thu' : 'badge-info'}">
                                    ${caDangXem.dangMo ? '● Đang mở' : 'Đã chốt'} • #Ca${caDangXem.maCa} (${caDangXem.tenCa})
                                </span>
                                <span>Ngày: <strong>${caDangXem.ngayKinhDoanhFormatted}</strong></span>
                                <span>&bull; Mở: <strong>${caDangXem.moLucVnFormatted}</strong></span>
                                <c:if test="${!caDangXem.dangMo}">
                                    <span>&bull; Đóng: <strong>${caDangXem.chotLucVnFormatted}</strong></span>
                                </c:if>
                                <span>&bull; QL mở: <strong><c:out value="${caDangXem.tenNguoiMo}"/></strong></span>
                                <span>&bull; NV đứng ca: <strong style="color:#0369a1;"><c:out value="${caDangXem.danhSachNhanVienLabel}"/></strong></span>
                            </div>
                            <div style="display:flex; align-items:center; gap:8px;">
                                <c:if test="${caDangMo != null && caDangXem.maCa != caDangMo.maCa}">
                                    <a href="${pageContext.request.contextPath}/ca-ban-hang" class="btn btn-pink btn-sm" style="text-decoration:none; font-weight:700;">
                                        ← Quay lại ca đang mở (#Ca${caDangMo.maCa})
                                    </a>
                                </c:if>
                                <c:if test="${caDangMo == null}">
                                    <a href="${pageContext.request.contextPath}/ca-ban-hang" class="btn btn-outline btn-sm" style="text-decoration:none; background:#fff; font-weight:700;">
                                        ← Đóng xem chi tiết
                                    </a>
                                </c:if>
                                <button type="button" class="btn btn-outline btn-sm" onclick="openShiftPrintModal()" style="background:#fff; font-weight:700;">
                                    <i class="fa-solid fa-print" style="margin-right:5px;"></i> In báo cáo ca
                                </button>
                            </div>
                        </div>

                        <!-- 4 THẺ KPI NẰM NGANG 100% -->
                        <div class="kpi-row">
                            <div class="kpi-card">
                                <div class="kpi-label">Tiền đầu ca</div>
                                <div class="kpi-val">${caDangXem.tienDauCaFormatted}</div>
                                <div class="kpi-sub">Tiền mặt bàn giao đầu ca</div>
                            </div>
                            <div class="kpi-card">
                                <div class="kpi-label">Doanh thu NET (${caDangXem.soHoaDonDaThu} đơn)</div>
                                <div class="kpi-val" style="color:#0369a1;">${caDangXem.tongHoaDonDaThuFormatted}</div>
                                <div class="kpi-sub">Gross: ${caDangXem.doanhThuGrossFormatted} • Giảm: -${caDangXem.tongGiamGiaFormatted}</div>
                            </div>
                            <div class="kpi-card">
                                <div class="kpi-label">Thu / Chi phát sinh</div>
                                <div class="kpi-val" style="font-size:16px;">
                                    <span style="color:#15803d;">+${caDangXem.tongPhieuThuFormatted}</span>
                                    <span style="color:#94a3b8; margin:0 4px;">/</span>
                                    <span style="color:#b91c1c;">-${caDangXem.tongPhieuChiFormatted}</span>
                                </div>
                                <div class="kpi-sub">Phiếu thu &amp; chi tiền mặt trong két</div>
                            </div>
                            <div class="kpi-card" style="background:linear-gradient(135deg,#fff1f2,#ffe4e6); border-color:#fecdd3;">
                                <div class="kpi-label" style="color:#9f1239;">Tiền mặt bàn giao (Dự kiến)</div>
                                <div class="kpi-val" style="color:#e11d48;">${caDangXem.tienKetDuKienFormatted}</div>
                                <div class="kpi-sub" style="color:#881337;">Đầu ca + Mặt bán + Thu − Chi</div>
                            </div>
                        </div>

                        <!-- 2 CỘT CÂN ĐỐI: ĐÓNG CA (TRÁI) | 3 TAB THÔNG TIN CA (PHẢI) -->
                        <div class="shift-two-col">
                            <!-- CỘT TRÁI: BÁO CÁO TỔNG HỢP TRỰC TIẾP + ĐÓNG CA (KHÔNG CẦN IN MỚI XEM ĐƯỢC) -->
                            <div class="ca-card">
                                <div class="ca-card-title">
                                    <span><i class="fa-solid fa-file-invoice-dollar" style="color:#e11d48; margin-right:6px;"></i> Báo cáo tổng hợp &amp; Chốt ca #${caDangXem.maCa}</span>
                                </div>

                                <div class="rpt-section-title">I. Doanh thu bán hàng</div>
                                <div class="rpt-row"><span>Số hóa đơn đã thu:</span><strong>${caDangXem.soHoaDonDaThu} đơn</strong></div>
                                <div class="rpt-row"><span>Doanh thu trước giảm (Gross):</span><span>${caDangXem.doanhThuGrossFormatted}</span></div>
                                <div class="rpt-row"><span>Tổng giảm giá:</span><span style="color:#15803d;">-${caDangXem.tongGiamGiaFormatted}</span></div>
                                <div class="rpt-row"><strong>Doanh thu thực thu (NET):</strong><strong style="color:#0369a1;">${caDangXem.tongHoaDonDaThuFormatted}</strong></div>
                                <div class="rpt-row sub"><span>+ Tiền mặt (vào két):</span><strong>${caDangXem.tienMatHoaDonFormatted}</strong></div>
                                <div class="rpt-row sub"><span>+ Chuyển khoản QR (không vào két):</span><span>${caDangXem.thuChuyenKhoanFormatted}</span></div>
                                <div class="rpt-row sub"><span>+ Thẻ POS (không vào két):</span><span>${caDangXem.thuThePOSFormatted}</span></div>

                                <div class="rpt-divider"></div>
                                <div class="rpt-section-title">II. Thu / Chi &amp; Két tiền mặt</div>
                                <div class="rpt-row"><span>Tiền đầu ca:</span><span>${caDangXem.tienDauCaFormatted}</span></div>
                                <div class="rpt-row"><span>+ Tiền mặt bán hàng:</span><span style="color:#0369a1;">+${caDangXem.tienMatHoaDonFormatted}</span></div>
                                <div class="rpt-row"><span>+ Tổng phiếu Thu:</span><span style="color:#15803d;">+${caDangXem.tongPhieuThuFormatted}</span></div>
                                <div class="rpt-row"><span>− Tổng phiếu Chi:</span><span style="color:#b91c1c;">-${caDangXem.tongPhieuChiFormatted}</span></div>
                                <div class="rpt-row" style="font-weight:800; color:#e11d48; border-top:1px dotted #cbd5e1; margin-top:4px; padding-top:6px;">
                                    <span>= Tiền két dự kiến:</span><span>${caDangXem.tienKetDuKienFormatted}</span>
                                </div>
                                <div class="rpt-divider"></div>

                                <c:choose>
                                    <c:when test="${caDangXem.dangMo}">
                                        <c:if test="${not empty donCho}">
                                            <div style="background:#fffbeb; border:1px solid #fde68a; color:#92400e; font-size:12px; padding:8px 10px; border-radius:8px; margin-bottom:10px;">
                                                ⚠️ Còn <strong>${donCho.size()} đơn chờ thanh toán</strong>
                                                (<c:forEach items="${donCho}" var="id" varStatus="st">#HD${id}${st.last ? '' : ', '}</c:forEach>).
                                                Đóng ca sẽ chuyển đơn sang ca sau.
                                            </div>
                                        </c:if>
                                        <form id="closeShiftForm" method="post" action="${pageContext.request.contextPath}/ca-ban-hang">
                                            <input type="hidden" name="maCa" value="${caDangXem.maCa}">
                                            <input type="hidden" name="action" id="closeShiftAction" value="chot">
                                            <div style="margin-bottom:8px;">
                                                <label for="tienThucDem" style="font-size:12px; font-weight:700; color:#475569; display:block; margin-bottom:4px;">Tiền mặt thực đếm (VND) *</label>
                                                <input id="tienThucDem" class="form-control" type="number" name="tienThucDem" min="0" step="1000" required
                                                       style="font-size:16px; font-weight:800;"
                                                       value="${caDangXem.tienKetDuKien != null ? caDangXem.tienKetDuKien.longValue() : 0}"
                                                       oninput="calcShiftDiff()">
                                                <div style="display:flex; justify-content:space-between; font-size:12px; margin-top:4px;">
                                                    <span style="color:#64748b;">Chênh lệch két:</span>
                                                    <strong id="previewChenhLech" style="color:#15803d;">0 đ (Khớp két)</strong>
                                                </div>
                                            </div>
                                            <div style="margin-bottom:10px;">
                                                <label for="ghiChuChot" style="font-size:12px; font-weight:700; color:#475569; display:block; margin-bottom:4px;">Lý do chênh lệch / Ghi chú</label>
                                                <input id="ghiChuChot" class="form-control" name="ghiChu" maxlength="500" placeholder="Bắt buộc nhập nếu lệch két...">
                                            </div>
                                            <label style="display:flex; align-items:center; gap:6px; font-size:12.5px; font-weight:600; color:#334155; cursor:pointer; margin-bottom:8px;">
                                                <input type="checkbox" name="inBaoCao" value="1" checked>
                                                In báo cáo chốt ca sau khi đóng
                                            </label>
                                            <div class="close-actions">
                                                <button type="button" class="btn btn-pink" style="font-weight:700;" onclick="submitCloseShift('chot')">
                                                    <i class="fa-solid fa-lock" style="margin-right:4px;"></i> Đóng ca
                                                </button>
                                                <button type="button" class="btn-orange" onclick="submitCloseShift('chotVaDangXuat')">
                                                    <i class="fa-solid fa-right-from-bracket" style="margin-right:4px;"></i> Đóng &amp; Đăng xuất
                                                </button>
                                            </div>
                                        </form>
                                    </c:when>
                                    <c:otherwise>
                                        <div class="rpt-row"><span>Giờ đóng ca:</span><strong>${caDangXem.chotLucVnFormatted}</strong></div>
                                        <div class="rpt-row"><span>Tiền thực đếm:</span><strong>${caDangXem.tienThucDemFormatted}</strong></div>
                                        <div class="rpt-row">
                                            <span>Chênh lệch:</span>
                                            <strong style="color:${caDangXem.chenhLech != null && caDangXem.chenhLech.signum() < 0 ? '#b91c1c' : '#15803d'};">${caDangXem.chenhLechFormatted}</strong>
                                        </div>
                                        <c:if test="${not empty caDangXem.ghiChuChot}">
                                            <div class="rpt-row"><span>Ghi chú:</span><span><c:out value="${caDangXem.ghiChuChot}"/></span></div>
                                        </c:if>
                                    </c:otherwise>
                                </c:choose>
                            </div>

                            <!-- CỘT PHẢI: 3 TAB GỌN GÀNG (ĐƠN HÀNG | THU CHI | LỊCH SỬ CA) -->
                            <div class="ca-card">
                                <div class="ipos-tabs">
                                    <button type="button" class="ipos-tab-btn active" id="tabBtnOrders" onclick="switchIposTab('orders')">
                                        Đơn hàng trong ca (${hoaDonTrongCa.size()})
                                    </button>
                                    <button type="button" class="ipos-tab-btn" id="tabBtnThuChi" onclick="switchIposTab('thuchi')">
                                        Thu / Chi (${thuChiList.size()})
                                    </button>
                                    <button type="button" class="ipos-tab-btn" id="tabBtnHistory" onclick="switchIposTab('history')">
                                        Lịch sử ca (${lichSuCa.size()})
                                    </button>
                                </div>

                                <!-- TAB 1: ĐƠN HÀNG -->
                                <div class="ipos-tab-panel active" id="tabPanelOrders">
                                    <div style="overflow-x:auto;">
                                        <table class="custom-table" style="width:100%;">
                                            <thead>
                                            <tr>
                                                <th>Mã HĐ</th>
                                                <th>Thời gian</th>
                                                <th>Thu ngân</th>
                                                <th>Phương thức</th>
                                                <th style="text-align:right;">Tổng tiền</th>
                                                <th>Trạng thái</th>
                                            </tr>
                                            </thead>
                                            <tbody>
                                            <c:choose>
                                                <c:when test="${empty hoaDonTrongCa}">
                                                    <tr><td colspan="6" style="text-align:center; padding:24px; color:#94a3b8;">Chưa có hóa đơn nào trong ca này.</td></tr>
                                                </c:when>
                                                <c:otherwise>
                                                    <c:forEach items="${hoaDonTrongCa}" var="hd">
                                                        <tr>
                                                            <td style="white-space:nowrap;">
                                                                <a href="${pageContext.request.contextPath}/hoa-don?keyword=${hd.maDatVe}" style="font-weight:800; color:#e11d48; text-decoration:none;">#HD${hd.maDatVe}</a>
                                                                <div style="font-size:10.5px; color:#64748b;">
                                                                    <c:choose>
                                                                        <c:when test="${hd.soVe > 0 && hd.soMonFnb > 0}">🎟️ ${hd.soVe} vé + ${hd.soMonFnb} F&amp;B</c:when>
                                                                        <c:when test="${hd.soVe > 0}">🎟️ ${hd.soVe} vé</c:when>
                                                                        <c:otherwise>🍿 Bắp nước (${hd.soMonFnb})</c:otherwise>
                                                                    </c:choose>
                                                                </div>
                                                            </td>
                                                            <td style="font-size:12px; color:#475569; white-space:nowrap;">${hd.ngayDatFormatted}</td>
                                                            <td style="font-size:12px;"><c:out value="${hd.tenThuNgan}"/></td>
                                                            <td style="font-size:12px;"><c:out value="${hd.phuongThuc}"/></td>
                                                            <td style="text-align:right; font-weight:800; white-space:nowrap;">${hd.tongTienFormatted}</td>
                                                            <td>
                                                                <c:choose>
                                                                    <c:when test="${hd.trangThai == 'Chờ thanh toán'}"><span class="badge-loai badge-wait">Chờ TT</span></c:when>
                                                                    <c:when test="${hd.trangThai == 'Đã hủy'}"><span class="badge-loai badge-chi">Đã hủy</span></c:when>
                                                                    <c:otherwise><span class="badge-loai badge-thu">Hoàn tất</span></c:otherwise>
                                                                </c:choose>
                                                            </td>
                                                        </tr>
                                                    </c:forEach>
                                                </c:otherwise>
                                            </c:choose>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>

                                <!-- TAB 2: THU / CHI -->
                                <div class="ipos-tab-panel" id="tabPanelThuChi">
                                    <c:if test="${caDangXem.dangMo}">
                                        <form action="${pageContext.request.contextPath}/ca-ban-hang" method="post" onsubmit="return validatePhieuForm()"
                                              style="background:#f8fafc; border:1px solid #e2e8f0; border-radius:10px; padding:10px 12px; margin-bottom:12px;">
                                            <input type="hidden" name="action" value="lapPhieu">
                                            <input type="hidden" name="maCa" value="${caDangXem.maCa}">
                                            <input type="hidden" name="maYeuCau" value="${requestUuid}">
                                            <div style="display:grid; grid-template-columns:150px 140px 1fr auto; gap:8px; align-items:center;">
                                                <select name="loai" id="phieuLoai" class="form-control" style="height:36px; font-size:12.5px;">
                                                    <option value="THU">PHIẾU THU (+)</option>
                                                    <option value="CHI">PHIẾU CHI (−)</option>
                                                </select>
                                                <input type="number" name="soTien" id="phieuSoTien" min="1000" step="1000" required class="form-control" style="height:36px; font-size:12.5px;" placeholder="Số tiền">
                                                <input type="text" name="noiDung" id="phieuNoiDung" required maxlength="280" class="form-control" style="height:36px; font-size:12.5px;" placeholder="Nội dung thu / chi...">
                                                <button type="submit" class="btn btn-pink btn-sm" style="height:36px; white-space:nowrap; font-weight:700;">+ Ghi phiếu</button>
                                            </div>
                                        </form>
                                    </c:if>
                                    <div style="overflow-x:auto;">
                                        <table class="custom-table" style="width:100%;">
                                            <thead>
                                            <tr>
                                                <th>Mã</th>
                                                <th>Thời gian</th>
                                                <th>Loại</th>
                                                <th>Nội dung</th>
                                                <th style="text-align:right;">Số tiền</th>
                                            </tr>
                                            </thead>
                                            <tbody>
                                            <c:choose>
                                                <c:when test="${empty thuChiList}">
                                                    <tr><td colspan="5" style="text-align:center; padding:22px; color:#94a3b8;">Chưa có phiếu thu / chi nào.</td></tr>
                                                </c:when>
                                                <c:otherwise>
                                                    <c:forEach items="${thuChiList}" var="gd">
                                                        <tr>
                                                            <td><strong>#GD${gd.maGiaoDich}</strong></td>
                                                            <td style="font-size:12px; color:#475569; white-space:nowrap;">${gd.ghiLucVnFormatted}</td>
                                                            <td>
                                                                <c:choose>
                                                                    <c:when test="${gd.loai == 'THU'}"><span class="badge-loai badge-thu">+ Thu</span></c:when>
                                                                    <c:otherwise><span class="badge-loai badge-chi">− Chi</span></c:otherwise>
                                                                </c:choose>
                                                            </td>
                                                            <td><c:out value="${gd.noiDung}"/></td>
                                                            <td style="text-align:right; font-weight:800; color:${gd.loai == 'CHI' ? '#b91c1c' : '#15803d'}; white-space:nowrap;">
                                                                ${gd.loai == 'CHI' ? '-' : '+'}${gd.soTienFormatted}
                                                            </td>
                                                        </tr>
                                                    </c:forEach>
                                                </c:otherwise>
                                            </c:choose>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>

                                <!-- TAB 3: LỊCH SỬ CÁC CA -->
                                <div class="ipos-tab-panel" id="tabPanelHistory">
                                    <div class="shift-history" style="overflow-x:auto;">
                                        <table class="custom-table" style="width:100%;">
                                            <thead>
                                            <tr>
                                                <th>Ca</th>
                                                <th>NV đứng ca</th>
                                                <th>Mở / Đóng</th>
                                                <th>Doanh thu NET</th>
                                                <th>Két dự kiến</th>
                                                <th>Chênh lệch</th>
                                                <th>Trạng thái</th>
                                                <th>Chi tiết</th>
                                            </tr>
                                            </thead>
                                            <tbody>
                                            <c:forEach items="${lichSuCa}" var="c">
                                                <tr style="${caDangXem != null && caDangXem.maCa == c.maCa ? 'background:#fff1f2;' : ''}">
                                                    <td>
                                                        <a href="${pageContext.request.contextPath}/ca-ban-hang?maCa=${c.maCa}" style="font-weight:800; color:#0284c7; text-decoration:none;">#Ca${c.maCa}</a>
                                                        <div style="font-size:11px; color:#64748b;">${c.tenCa}</div>
                                                    </td>
                                                    <td style="font-size:12px;"><c:out value="${c.danhSachNhanVienLabel}"/></td>
                                                    <td style="font-size:11.5px; color:#475569;">
                                                        <div>${c.moLucVnFormatted}</div>
                                                        <div>${c.dangMo ? '--' : c.chotLucVnFormatted}</div>
                                                    </td>
                                                    <td><strong>${c.tongHoaDonDaThuFormatted}</strong></td>
                                                    <td>${c.tienKetDuKienFormatted}</td>
                                                    <td>
                                                        <c:choose>
                                                            <c:when test="${c.chenhLech == null}">-</c:when>
                                                            <c:when test="${c.chenhLech.signum() == 0}"><span style="color:#15803d; font-weight:700;">0 đ</span></c:when>
                                                            <c:when test="${c.chenhLech.signum() > 0}"><span style="color:#0284c7; font-weight:700;">+${c.chenhLechFormatted}</span></c:when>
                                                            <c:otherwise><span style="color:#b91c1c; font-weight:700;">${c.chenhLechFormatted}</span></c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                    <td>
                                                        <c:choose>
                                                            <c:when test="${c.dangMo}"><span class="badge-loai badge-thu">Đang mở</span></c:when>
                                                            <c:otherwise><span class="badge-loai" style="background:#f1f5f9; color:#475569; border:1px solid #cbd5e1;">Đã chốt</span></c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                    <td>
                                                        <a href="${pageContext.request.contextPath}/ca-ban-hang?maCa=${c.maCa}" class="btn btn-outline btn-sm" style="text-decoration:none; padding:4px 9px; font-size:11.5px; font-weight:700;">
                                                            <i class="fa-regular fa-eye"></i> Xem chi tiết
                                                        </a>
                                                    </td>
                                                </tr>
                                            </c:forEach>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </c:if>

                    <!-- KHI CHƯA CÓ CA ĐANG XEM (CHƯA MỞ CA): HIỂN THỊ BẢNG LỊCH SỬ FULL-WIDTH NGAY DƯỚI -->
                    <c:if test="${caDangXem == null}">
                        <div class="ca-card">
                            <div class="ca-card-title">
                                <span><i class="fa-solid fa-clock-rotate-left" style="color:#64748b; margin-right:6px;"></i> Lịch sử ca bán hàng gần nhất</span>
                                <span style="font-size:12px; color:#64748b; font-weight:500;">Bấm vào mã #Ca để xem báo cáo &amp; in lại</span>
                            </div>
                            <c:choose>
                                <c:when test="${empty lichSuCa}">
                                    <p style="text-align:center; padding:24px; color:#94a3b8; margin:0;">Chưa có ca bán hàng nào.</p>
                                </c:when>
                                <c:otherwise>
                                    <div class="shift-history" style="overflow-x:auto;">
                                        <table class="custom-table" style="width:100%;">
                                            <thead>
                                            <tr>
                                                <th>Ca</th>
                                                <th>Ngày KD</th>
                                                <th>NV đứng ca</th>
                                                <th>Mở ca</th>
                                                <th>Đóng ca</th>
                                                <th>Đầu ca</th>
                                                <th>Doanh thu NET</th>
                                                <th>Két dự kiến</th>
                                                <th>Thực đếm</th>
                                                <th>Chênh lệch</th>
                                                <th>Trạng thái</th>
                                                <th>Chi tiết</th>
                                            </tr>
                                            </thead>
                                            <tbody>
                                            <c:forEach items="${lichSuCa}" var="c">
                                                <tr>
                                                    <td>
                                                        <a href="${pageContext.request.contextPath}/ca-ban-hang?maCa=${c.maCa}" style="font-weight:800; color:#0284c7; text-decoration:none;">#Ca${c.maCa}</a>
                                                        <div style="font-size:11px; color:#64748b;">${c.tenCa}</div>
                                                    </td>
                                                    <td>${c.ngayKinhDoanhFormatted}</td>
                                                    <td style="font-size:12.5px; font-weight:600; color:#0369a1;"><c:out value="${c.danhSachNhanVienLabel}"/></td>
                                                    <td style="font-size:12px;">${c.moLucVnFormatted}</td>
                                                    <td style="font-size:12px;">${c.dangMo ? '--' : c.chotLucVnFormatted}</td>
                                                    <td>${c.tienDauCaFormatted}</td>
                                                    <td><strong>${c.tongHoaDonDaThuFormatted}</strong></td>
                                                    <td><strong>${c.tienKetDuKienFormatted}</strong></td>
                                                    <td>${c.tienThucDemFormatted}</td>
                                                    <td>
                                                        <c:choose>
                                                            <c:when test="${c.chenhLech == null}">-</c:when>
                                                            <c:when test="${c.chenhLech.signum() == 0}"><span style="color:#15803d; font-weight:700;">0 đ</span></c:when>
                                                            <c:when test="${c.chenhLech.signum() > 0}"><span style="color:#0284c7; font-weight:700;">+${c.chenhLechFormatted}</span></c:when>
                                                            <c:otherwise><span style="color:#b91c1c; font-weight:700;">${c.chenhLechFormatted}</span></c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                    <td>
                                                        <c:choose>
                                                            <c:when test="${c.dangMo}"><span class="badge-loai badge-thu">Đang mở</span></c:when>
                                                            <c:otherwise><span class="badge-loai" style="background:#f1f5f9; color:#475569; border:1px solid #cbd5e1;">Đã chốt</span></c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                    <td>
                                                        <a href="${pageContext.request.contextPath}/ca-ban-hang?maCa=${c.maCa}" class="btn btn-outline btn-sm" style="text-decoration:none; padding:4px 9px; font-size:11.5px; font-weight:700;">
                                                            <i class="fa-regular fa-eye"></i> Xem chi tiết
                                                        </a>
                                                    </td>
                                                </tr>
                                            </c:forEach>
                                            </tbody>
                                        </table>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </c:if>
                </c:otherwise>
            </c:choose>
        </main>
    </div>
</div>

<!-- MODAL MÔ PHỎNG & IN BÁO CÁO CHỐT CA -->
<c:if test="${caDangXem != null}">
    <div class="print-modal-overlay" id="shiftPrintModal" onclick="if(event.target===this) closeShiftPrintModal()">
        <div class="print-modal-box">
            <div id="printableShiftReport">
                <div style="text-align:center; border-bottom:1.5px dashed #64748b; padding-bottom:10px; margin-bottom:10px;">
                    <div style="font-size:16px; font-weight:900;">RẠP CHIẾU PHIM CINEMAX</div>
                    <div style="font-size:12px; font-weight:700; color:#475569; margin-top:2px;">BÁO CÁO CHỐT CA BÁN HÀNG</div>
                </div>
                <div class="rpt-row"><span>Mã ca:</span><strong>#Ca${caDangXem.maCa} (${caDangXem.tenCa})</strong></div>
                <div class="rpt-row"><span>Ngày kinh doanh:</span><strong>${caDangXem.ngayKinhDoanhFormatted}</strong></div>
                <div class="rpt-row"><span>Giờ mở / đóng:</span><span>${caDangXem.moLucVnFormatted} → ${caDangXem.dangMo ? 'Đang mở' : caDangXem.chotLucVnFormatted}</span></div>
                <div class="rpt-row"><span>Quản lý mở:</span><strong><c:out value="${caDangXem.tenNguoiMo}"/></strong></div>
                <div class="rpt-row"><span>NV đứng ca:</span><strong><c:out value="${caDangXem.danhSachNhanVienLabel}"/></strong></div>

                <div class="rpt-divider"></div>
                <div class="rpt-row"><span>Số hóa đơn đã thu:</span><strong>${caDangXem.soHoaDonDaThu}</strong></div>
                <div class="rpt-row"><span>Doanh thu (Gross):</span><span>${caDangXem.doanhThuGrossFormatted}</span></div>
                <div class="rpt-row"><span>Tổng giảm giá:</span><span>-${caDangXem.tongGiamGiaFormatted}</span></div>
                <div class="rpt-row"><span><strong>Doanh thu (NET):</strong></span><strong>${caDangXem.tongHoaDonDaThuFormatted}</strong></div>
                <div class="rpt-row sub"><span>+ Tiền mặt:</span><span>${caDangXem.tienMatHoaDonFormatted}</span></div>
                <div class="rpt-row sub"><span>+ Chuyển khoản QR:</span><span>${caDangXem.thuChuyenKhoanFormatted}</span></div>
                <div class="rpt-row sub"><span>+ Thẻ POS:</span><span>${caDangXem.thuThePOSFormatted}</span></div>

                <div class="rpt-divider"></div>
                <div class="rpt-row"><span>Tiền đầu ca:</span><span>${caDangXem.tienDauCaFormatted}</span></div>
                <div class="rpt-row"><span>+ Tiền mặt bán hàng:</span><span>+${caDangXem.tienMatHoaDonFormatted}</span></div>
                <div class="rpt-row"><span>+ Phiếu Thu / − Phiếu Chi:</span><span>+${caDangXem.tongPhieuThuFormatted} / -${caDangXem.tongPhieuChiFormatted}</span></div>
                <div class="rpt-row" style="font-weight:800; border-top:1px dotted #94a3b8; margin-top:4px; padding-top:6px;">
                    <span>Tiền két dự kiến:</span><span>${caDangXem.tienKetDuKienFormatted}</span>
                </div>
                <div class="rpt-row"><span>Tiền thực đếm:</span><strong>${caDangXem.tienThucDemFormatted}</strong></div>
                <div class="rpt-row"><span>Chênh lệch:</span><strong>${caDangXem.chenhLechFormatted}</strong></div>
                <c:if test="${not empty caDangXem.ghiChuChot}">
                    <div style="font-size:11.5px; color:#475569; margin-top:6px;">Ghi chú: <c:out value="${caDangXem.ghiChuChot}"/></div>
                </c:if>
            </div>
            <div class="print-modal-actions" style="display:flex; justify-content:flex-end; gap:8px; padding:12px 16px; border-top:1px solid #e2e8f0; background:#f8fafc;">
                <button type="button" class="btn btn-ghost btn-sm" onclick="closeShiftPrintModal()">Đóng</button>
                <button type="button" class="btn btn-pink btn-sm" onclick="window.print()">
                    <i class="fa-solid fa-print" style="margin-right:5px;"></i> In phiếu chốt ca
                </button>
            </div>
        </div>
    </div>
</c:if>

<script>
    const EXPECTED_CASH = ${caDangXem != null && caDangXem.tienKetDuKien != null ? caDangXem.tienKetDuKien : 0};
    const PENDING_ORDER_COUNT = ${not empty donCho ? donCho.size() : 0};

    function switchIposTab(tab) {
        const tabs = { orders: ['tabBtnOrders', 'tabPanelOrders'], thuchi: ['tabBtnThuChi', 'tabPanelThuChi'], history: ['tabBtnHistory', 'tabPanelHistory'] };
        Object.keys(tabs).forEach(k => {
            const btn = document.getElementById(tabs[k][0]);
            const panel = document.getElementById(tabs[k][1]);
            if (btn) btn.classList.toggle('active', k === tab);
            if (panel) panel.classList.toggle('active', k === tab);
        });
    }

    function calcShiftDiff() {
        const inp = document.getElementById('tienThucDem');
        const out = document.getElementById('previewChenhLech');
        if (!inp || !out) return;
        const val = parseFloat(inp.value) || 0;
        const diff = val - EXPECTED_CASH;
        const fmt = new Intl.NumberFormat('vi-VN').format(Math.abs(diff)) + ' đ';
        if (diff === 0) {
            out.style.color = '#15803d';
            out.textContent = '0 đ (Khớp két)';
        } else if (diff > 0) {
            out.style.color = '#0284c7';
            out.textContent = '+' + fmt + ' (Thừa)';
        } else {
            out.style.color = '#b91c1c';
            out.textContent = '-' + fmt + ' (Thiếu)';
        }
    }

    function submitCloseShift(actionType) {
        const form = document.getElementById('closeShiftForm');
        const inp = document.getElementById('tienThucDem');
        const note = document.getElementById('ghiChuChot');
        if (!form || !inp) return;
        const val = parseFloat(inp.value);
        if (isNaN(val) || val < 0) {
            alert('Vui lòng nhập số tiền mặt thực đếm >= 0!');
            inp.focus();
            return;
        }
        const diff = val - EXPECTED_CASH;
        if (diff !== 0 && (!note || !note.value.trim())) {
            alert('Tiền thực đếm đang chênh lệch so với két dự kiến! Vui lòng nhập lý do chênh lệch.');
            if (note) note.focus();
            return;
        }
        let confirmMsg = actionType === 'chotVaDangXuat'
            ? 'Xác nhận ĐÓNG CA và ĐĂNG XUẤT khỏi hệ thống?'
            : 'Xác nhận ĐÓNG CA bán hàng hiện tại?';
        if (PENDING_ORDER_COUNT > 0) {
            confirmMsg = 'CẢNH BÁO: Hiện vẫn còn ' + PENDING_ORDER_COUNT + ' hóa đơn CHỜ THANH TOÁN trong ca!\n'
                + 'Các hóa đơn này sẽ chuyển sang ca tiếp theo.\n\n' + confirmMsg;
        }
        if (!confirm(confirmMsg)) return;
        document.getElementById('closeShiftAction').value = actionType;
        form.submit();
    }

    function validatePhieuForm() {
        const tien = parseFloat(document.getElementById('phieuSoTien').value);
        const nd = (document.getElementById('phieuNoiDung').value || '').trim();
        if (!tien || tien <= 0) { alert('Số tiền phải lớn hơn 0!'); return false; }
        if (!nd) { alert('Vui lòng nhập nội dung phiếu thu/chi!'); return false; }
        return true;
    }

    function openShiftPrintModal() {
        const m = document.getElementById('shiftPrintModal');
        if (m) m.classList.add('active');
    }

    function closeShiftPrintModal() {
        const m = document.getElementById('shiftPrintModal');
        if (m) m.classList.remove('active');
    }

    const HAS_ACTIVE_STAFF = ${not empty listNhanVien ? 'true' : 'false'};
    const MAX_STAFF_PER_SHIFT = 5;

    function filterNvRows(query) {
        const q = (query || '').toLowerCase().trim();
        const rows = document.querySelectorAll('#nvListBox .nv-row-item');
        let matched = 0;
        rows.forEach(row => {
            const text = (row.getAttribute('data-search') || '').toLowerCase();
            const ok = !q || text.includes(q);
            row.style.display = ok ? 'flex' : 'none';
            if (ok) matched++;
        });
        const noMatch = document.getElementById('nvNoMatch');
        if (noMatch) noMatch.style.display = (q && matched === 0) ? 'block' : 'none';
    }

    function onToggleNvCheckbox(cb) {
        const checked = document.querySelectorAll('#nvListBox input[name="maNhanVienIds"]:checked');
        if (checked.length > MAX_STAFF_PER_SHIFT) {
            cb.checked = false;
            alert('Mỗi ca chỉ phân công tối đa ' + MAX_STAFF_PER_SHIFT + ' nhân viên đứng quầy!');
            return;
        }
        const row = cb.closest('.nv-row-item');
        if (row) row.classList.toggle('selected', cb.checked);
        renderSelectedNvChips();
    }

    function renderSelectedNvChips() {
        const checked = document.querySelectorAll('#nvListBox input[name="maNhanVienIds"]:checked');
        const counter = document.getElementById('nvSelectedCount');
        const chipsBox = document.getElementById('nvSelectedChips');
        if (counter) {
            counter.textContent = 'Đã chọn: ' + checked.length + ' / ' + MAX_STAFF_PER_SHIFT + ' NV';
        }
        if (!chipsBox) return;
        chipsBox.innerHTML = '';
        checked.forEach(cb => {
            const chip = document.createElement('span');
            chip.className = 'nv-chip';
            chip.textContent = cb.getAttribute('data-name') || ('NV #' + cb.value);
            chipsBox.appendChild(chip);
        });
    }

    function validateOpenShiftForm() {
        const tienInp = document.getElementById('inputTienDauCa');
        const tien = parseFloat(tienInp ? tienInp.value : '');
        if (isNaN(tien) || tien < 0) {
            alert('Vui lòng nhập số tiền mặt đầu ca hợp lệ (>= 0)! ');
            if (tienInp) tienInp.focus();
            return false;
        }
        if (HAS_ACTIVE_STAFF) {
            const checked = document.querySelectorAll('#nvListBox input[name="maNhanVienIds"]:checked');
            if (checked.length === 0) {
                alert('Vui lòng chọn ít nhất 1 nhân viên đang ở trạng thái Sẵn sàng để đứng quầy!');
                const search = document.getElementById('nvSearchInput');
                if (search) search.focus();
                return false;
            }
            if (checked.length > MAX_STAFF_PER_SHIFT) {
                alert('Chỉ được chọn tối đa ' + MAX_STAFF_PER_SHIFT + ' nhân viên cho 1 ca!');
                return false;
            }
        }
        return true;
    }

    document.addEventListener('DOMContentLoaded', function () {
        calcShiftDiff();
        if (${autoPrintReport == true ? 'true' : 'false'}) {
            openShiftPrintModal();
        }
    });
</script>
</body>
</html>
