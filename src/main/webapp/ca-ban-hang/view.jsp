<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản Lý Ca Bán Hàng - Rạp Chiếu Phim CINEMAX</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/cinema-theme.css?v=14">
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
            grid-template-columns: 1.55fr 1fr;
            gap: 16px;
            align-items: start;
        }
        @media (max-width: 960px) {
            .open-shift-grid { grid-template-columns: 1fr; }
        }
        .mode-switch-row {
            display: flex;
            gap: 8px;
            margin-bottom: 10px;
            flex-wrap: wrap;
        }
        .mode-pill {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 6px 12px;
            border-radius: 9px;
            border: 1.5px solid #cbd5e1;
            background: #f8fafc;
            font-size: 12.5px;
            font-weight: 700;
            color: #334155;
            cursor: pointer;
            transition: all 0.12s;
        }
        .mode-pill.active {
            border-color: #e11d48;
            background: #fff1f2;
            color: #be123c;
        }
        .nv-list-box {
            border: 1px solid #cbd5e1;
            border-radius: 10px;
            max-height: 215px;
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
        .nv-row-item:hover { background: #fff1f2; }
        .nv-row-item.selected { background: #fef2f2; }
        .nv-chips {
            display: flex;
            flex-wrap: wrap;
            gap: 6px;
            margin-top: 6px;
            min-height: 20px;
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
            grid-template-columns: 360px minmax(0, 1fr);
            gap: 16px;
            align-items: start;
        }
        @media (max-width: 1080px) {
            .shift-two-col { grid-template-columns: 1fr; }
        }
        .rpt-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            font-size: 12.8px;
            color: #334155;
            padding: 3.5px 0;
            gap: 8px;
        }
        .rpt-row.sub { font-size: 12px; color: #64748b; padding-left: 10px; }
        .rpt-divider { border-top: 1px dashed #e2e8f0; margin: 8px 0; }
        .rpt-section-title {
            font-size: 11.5px;
            font-weight: 800;
            text-transform: uppercase;
            color: #0f172a;
            letter-spacing: 0.3px;
            margin: 8px 0 4px 0;
        }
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
            padding: 8px 13px;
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
        .filter-bar {
            display: flex;
            flex-wrap: wrap;
            gap: 6px;
            align-items: center;
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 10px;
            padding: 8px 10px;
            margin-bottom: 10px;
        }
        .filter-bar .form-control { height: 34px; font-size: 12px; padding: 4px 8px; }
        .phieu-form-grid {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
            align-items: center;
        }
        .phieu-form-grid #phieuLoai { flex: 0 0 130px; max-width: 100%; }
        .phieu-form-grid #phieuSoTien { flex: 0 0 120px; max-width: 100%; }
        .phieu-form-grid #phieuNoiDung { flex: 1 1 180px; min-width: 0; }
        .phieu-form-grid button[type="submit"] { flex: 0 0 auto; white-space: nowrap; }
        @media (max-width: 780px) {
            .phieu-form-grid { flex-direction: column; align-items: stretch; }
            .phieu-form-grid #phieuLoai,
            .phieu-form-grid #phieuSoTien,
            .phieu-form-grid #phieuNoiDung { flex: 1 1 auto; width: 100%; }
        }

        /* Modal In Báo Cáo Chốt Ca & Đổi NV */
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
            max-width: 420px;
            max-height: 90vh;
            display: flex;
            flex-direction: column;
            overflow: hidden;
            box-shadow: 0 20px 40px rgba(15, 23, 42, 0.25);
        }
        #printableShiftReport {
            padding: 16px 18px;
            color: #0f172a;
            overflow-y: auto;
            flex: 1;
        }
        .print-modal-actions {
            display: flex;
            justify-content: flex-end;
            gap: 8px;
            padding: 11px 16px;
            border-top: 1px solid #e2e8f0;
            background: #f8fafc;
            flex-shrink: 0;
        }
        @media print {
            @page { size: 80mm auto; margin: 2mm; }
            body { background: #fff !important; margin: 0 !important; padding: 0 !important; }
            .app-shell, .print-modal-actions { display: none !important; }
            .print-modal-overlay { display: block !important; position: static !important; background: none !important; padding: 0 !important; }
            .print-modal-box { display: block !important; max-width: 80mm !important; width: 80mm !important; max-height: none !important; overflow: visible !important; box-shadow: none !important; border-radius: 0 !important; margin: 0 auto !important; }
            #printableShiftReport { padding: 2mm !important; overflow: visible !important; }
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
                    <span style="font-size:12px; color:#64748b;">Mở ca, phân công nhân viên, theo dõi thu chi két &amp; bàn giao chốt ca</span>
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

                <c:otherwise>
                    <%-- 1. PHẦN ĐẦU TRANG: MỞ CA (QUẢN LÝ) HOẶC TRẠNG THÁI CA (NHÂN VIÊN) --%>
                    <c:choose>
                        <c:when test="${!isManager}">
                            <div class="ca-card" style="margin-bottom:16px; border-top:4px solid ${duocBanTrongCa ? '#16a34a' : '#f59e0b'};">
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
                                                    Phân công: <strong><c:out value="${caDangMo.danhSachNhanVienLabel}"/></strong>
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
                                            Nhân viên đang đứng ca: <strong><c:out value="${caDangMo.danhSachNhanVienLabel}"/></strong>.
                                            Bạn vẫn có thể dùng màn hình <strong>Soát vé (Check-in)</strong> bình thường.
                                        </p>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </c:when>

                        <c:when test="${caDangMo == null}">
                            <!-- THANH MỞ CA & PHÂN CÔNG NHÂN VIÊN CHO QUẢN LÝ -->
                            <div class="ca-card" style="margin-bottom:16px; border-top:4px solid #e11d48;">
                                <div class="ca-card-title" style="margin-bottom:10px;">
                                    <span><i class="fa-solid fa-door-open" style="color:#e11d48; margin-right:6px;"></i> Mở ca bán hàng &amp; Phân công nhân viên đứng quầy</span>
                                    <div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap;">
                                        <span class="badge-loai ${soNvSanSang > 0 ? 'badge-thu' : 'badge-wait'}">
                                            Chưa trực hôm nay: ${soNvSanSang}/${listNhanVien.size()} NV
                                        </span>
                                    </div>
                                </div>
                                <form id="openShiftForm" action="${pageContext.request.contextPath}/ca-ban-hang" method="post" onsubmit="return validateOpenShiftForm()">
                                    <input type="hidden" name="action" value="moCa">
                                    <input type="hidden" name="cheDoPhanCong" id="cheDoPhanCongInput" value="${not empty listNhanVien ? 'assign' : 'self'}">

                                    <div class="open-shift-grid">
                                        <!-- CỘT TRÁI: CHỌN CHẾ ĐỘ & CHỌN NHÂN VIÊN -->
                                        <div>
                                            <div class="mode-switch-row">
                                                <button type="button" id="btnModeAssign"
                                                        class="mode-pill ${not empty listNhanVien ? 'active' : ''}"
                                                        onclick="setOpenMode('assign')"
                                                        ${empty listNhanVien ? 'disabled' : ''}>
                                                    👥 Phân công nhân viên (1–5 NV)
                                                </button>
                                                <button type="button" id="btnModeSelf"
                                                        class="mode-pill ${empty listNhanVien ? 'active' : ''}"
                                                        onclick="setOpenMode('self')">
                                                    🧑‍💼 Quản lý tự đứng quầy
                                                </button>
                                            </div>

                                            <div id="assignNvArea" style="${empty listNhanVien ? 'display:none;' : ''}">
                                                <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:5px; gap:8px;">
                                                    <label for="nvSearchInput" style="font-size:12px; font-weight:700; color:#334155; margin:0;">
                                                        CHỌN NHÂN VIÊN ĐỨNG QUẦY * <span style="font-weight:500; color:#64748b;">(có thể chọn tăng ca)</span>
                                                    </label>
                                                    <span id="nvSelectedCount" class="badge-loai badge-info">Đã chọn: 0 / 5 NV</span>
                                                </div>
                                                <input type="text" id="nvSearchInput" class="form-control" autocomplete="off"
                                                       style="height:38px; font-size:13px;"
                                                       placeholder="Tìm theo tên, email, SĐT hoặc username..."
                                                       oninput="filterNvRows(this.value)">
                                                <div class="nv-list-box" id="nvListBox">
                                                    <c:forEach items="${listNhanVien}" var="nv">
                                                        <c:set var="stHomNay" value="${trangThaiNvHomNay[nv.maTK]}" />
                                                        <label class="nv-row-item"
                                                               data-search="<c:out value='${nv.hoTen}'/> <c:out value='${nv.email}'/> <c:out value='${nv.soDienThoai}'/> <c:out value='${nv.username}'/>">
                                                            <div style="display:flex; align-items:center; gap:9px; min-width:0;">
                                                                <input type="checkbox" name="maNhanVienIds" value="${nv.maTK}"
                                                                       data-name="<c:out value='${nv.hoTen}'/>"
                                                                       onchange="onToggleNvCheckbox(this)"
                                                                       style="width:16px; height:16px; accent-color:#e11d48; cursor:pointer;">
                                                                <div style="min-width:0;">
                                                                    <div style="font-weight:700; color:#0f172a;">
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
                                                                <c:when test="${not empty stHomNay}">
                                                                    <span class="badge-loai badge-wait" title="Nhân viên đã đứng ca trước trong hôm nay — vẫn có thể chọn tăng ca">
                                                                        <i class="fa-solid fa-clock-rotate-left"></i> <c:out value="${stHomNay}"/>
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
                                                </div>
                                                <div class="nv-chips" id="nvSelectedChips"></div>
                                                <div style="font-size:11px; color:#64748b; margin-top:3px;">
                                                    <i class="fa-solid fa-circle-info" style="color:#0284c7;"></i>
                                                    Nhân viên có nhãn vàng đã trực ca trước trong ngày; vẫn chọn được nếu xếp tăng ca / đổi ca.
                                                </div>
                                            </div>

                                            <div id="selfNvArea" style="${empty listNhanVien ? '' : 'display:none;'} background:#f8fafc; border:1px dashed #cbd5e1; border-radius:10px; padding:14px; font-size:13px; color:#334155;">
                                                <strong>🧑‍💼 Chế độ Quản lý tự đứng quầy:</strong>
                                                Ca mới sẽ không gán riêng cho nhân viên nào; Quản lý trực tiếp bán vé &amp; đối soát tiền két cuối ca (nếu cần phân công nhân viên sau vẫn có thể bấm <em>Đổi NV đứng ca</em> khi ca đang mở).
                                            </div>
                                        </div>

                                        <!-- CỘT PHẢI: KHUNG CA + TIỀN MẶT ĐẦU CA + NÚT MỞ CA -->
                                        <div style="background:#f8fafc; border:1px solid #e2e8f0; border-radius:12px; padding:14px;">
                                            <div style="margin-bottom:10px;">
                                                <label for="selectTenCa" style="font-size:12px; font-weight:700; color:#334155; display:block; margin-bottom:4px;">
                                                    KHUNG CA LÀM VIỆC *
                                                </label>
                                                <select id="selectTenCa" name="tenCa" class="form-control" style="height:38px; font-weight:700;">
                                                    <option value="Ca Sáng" ${khungCa != null && khungCa.ten == 'Ca Sáng' ? 'selected' : ''}>Ca Sáng (08:00 – 13:00)</option>
                                                    <option value="Ca Chiều" ${khungCa != null && khungCa.ten == 'Ca Chiều' ? 'selected' : ''}>Ca Chiều (13:00 – 18:00)</option>
                                                    <option value="Ca Tối" ${khungCa != null && khungCa.ten == 'Ca Tối' ? 'selected' : ''}>Ca Tối (18:00 – 23:30)</option>
                                                </select>
                                                <div style="font-size:11px; color:#64748b; margin-top:4px;">Giờ mở cửa rạp: 08:00 – 23:30 (không chạy ca 24h)</div>
                                            </div>
                                            <label for="inputTienDauCa" style="font-size:12px; font-weight:700; color:#334155; display:block; margin-bottom:5px;">
                                                TIỀN MẶT ĐẦU CA (VND) *
                                            </label>
                                            <c:if test="${lastClosedCa != null}">
                                                <div style="font-size:11.5px; color:#0369a1; background:#e0f2fe; padding:5px 9px; border-radius:7px; margin-bottom:8px;">
                                                    💡 Tiền giữ lại két từ #Ca${lastClosedCa.maCa}: <strong>${lastClosedCa.tienGiuLaiFormatted}</strong>
                                                    <c:if test="${lastClosedCa.tienNop != null}"> (Đã nộp: ${lastClosedCa.tienNopFormatted})</c:if>
                                                </div>
                                            </c:if>
                                            <input type="number" id="inputTienDauCa" name="tienDauCa" min="0" step="1000" required
                                                   class="form-control" style="font-size:17px; font-weight:800; height:42px;"
                                                   value="${suggestedTienDauCa != null ? suggestedTienDauCa : 1000000}">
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
                        </c:when>
                    </c:choose>

                    <%-- 2. CHI TIẾT CA ĐANG MỞ HOẶC CA ĐANG XEM (DÙNG CHUNG CHO QUẢN LÝ & NHÂN VIÊN ĐƯỢC PHÂN CÔNG) --%>
                    <c:if test="${caDangXem != null}">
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
                            <div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap;">
                                <c:if test="${isManager && caDangXem.dangMo}">
                                    <button type="button" class="btn btn-outline btn-sm" onclick="openEditNvModal()" style="background:#fff; font-weight:700; border-color:#93c5fd; color:#1d4ed8;">
                                        <i class="fa-solid fa-user-pen" style="margin-right:4px;"></i> Đổi NV đứng ca
                                    </button>
                                </c:if>
                                <c:if test="${caDangMo != null && caDangXem.maCa != caDangMo.maCa && (isManager || duocBanTrongCa)}">
                                    <a href="${pageContext.request.contextPath}/ca-ban-hang" class="btn btn-pink btn-sm" style="text-decoration:none; font-weight:700;">
                                        ← Quay lại ca đang mở (#Ca${caDangMo.maCa})
                                    </a>
                                </c:if>
                                <c:if test="${caDangMo == null || (!isManager && !duocBanTrongCa)}">
                                    <a href="${pageContext.request.contextPath}/ca-ban-hang" class="btn btn-outline btn-sm" style="text-decoration:none; background:#fff; font-weight:700;">
                                        ← Đóng xem chi tiết
                                    </a>
                                </c:if>
                                <button type="button" class="btn btn-outline btn-sm" onclick="openShiftPrintModal()" style="background:#fff; font-weight:700;">
                                    <i class="fa-solid fa-print" style="margin-right:5px;"></i> In báo cáo ca
                                </button>
                            </div>
                        </div>

                        <!-- 4 THẺ KPI -->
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
                            <c:choose>
                                <c:when test="${caDangXem.dangMo}">
                                    <div class="kpi-card" style="background:linear-gradient(135deg,#fff1f2,#ffe4e6); border-color:#fecdd3;">
                                        <div class="kpi-label" style="color:#9f1239;">Tiền két dự kiến</div>
                                        <div class="kpi-val" style="color:#e11d48;">${caDangXem.tienKetDuKienFormatted}</div>
                                        <div class="kpi-sub" style="color:#881337;">Đầu ca + Mặt bán + Thu − Chi</div>
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <div class="kpi-card" style="background:linear-gradient(135deg,#f0fdf4,#dcfce7); border-color:#bbf7d0;">
                                        <div class="kpi-label" style="color:#166534;">Tiền thực đếm (Đã chốt)</div>
                                        <div class="kpi-val" style="color:#15803d;">${caDangXem.tienThucDemFormatted}</div>
                                        <div class="kpi-sub" style="color:#166534;">
                                            Giữ lại: ${caDangXem.tienGiuLaiFormatted}
                                            <c:if test="${caDangXem.tienNop != null}"> • Nộp: ${caDangXem.tienNopFormatted}</c:if>
                                        </div>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </div>

                        <!-- 2 CỘT CÂN ĐỐI -->
                        <div class="shift-two-col">
                            <!-- CỘT TRÁI: BÁO CÁO TỔNG HỢP + ĐÓNG CA -->
                            <div class="ca-card">
                                <div class="ca-card-title">
                                    <span><i class="fa-solid fa-file-invoice-dollar" style="color:#e11d48; margin-right:6px;"></i> Báo cáo tổng hợp ca #${caDangXem.maCa}</span>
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
                                    <c:when test="${caDangXem.dangMo && isManager}">
                                        <c:if test="${not empty donCho}">
                                            <div style="background:#fffbeb; border:1px solid #fde68a; color:#92400e; font-size:12px; padding:8px 10px; border-radius:8px; margin-bottom:10px;">
                                                ⚠️ Còn <strong>${donCho.size()} đơn chờ thanh toán</strong>
                                                (<c:forEach items="${donCho}" var="id" varStatus="st">#HD${id}${st.last ? '' : ', '}</c:forEach>).
                                                Đóng ca sẽ chuyển đơn sang ca sau.
                                            </div>
                                        </c:if>
                                        <c:if test="${soDeNghiCho > 0}">
                                            <div style="background:#fff1f2; border:1px solid #fecdd3; color:#9f1239; font-size:12px; padding:8px 10px; border-radius:8px; margin-bottom:10px;">
                                                ⚠️ Đang có <strong>${soDeNghiCho} đề nghị Thu/Chi</strong> chờ duyệt ở tab <em>Thu / Chi</em>. Hãy duyệt hoặc từ chối trước khi đóng ca.
                                            </div>
                                        </c:if>
                                        <form id="closeShiftForm" method="post" action="${pageContext.request.contextPath}/ca-ban-hang">
                                            <input type="hidden" name="maCa" value="${caDangXem.maCa}">
                                            <input type="hidden" name="action" id="closeShiftAction" value="chot">
                                            <div style="margin-bottom:8px;">
                                                <label for="tienThucDem" style="font-size:12px; font-weight:700; color:#475569; display:block; margin-bottom:4px;">Tiền mặt thực đếm trong két (VND) *</label>
                                                <input id="tienThucDem" class="form-control" type="number" name="tienThucDem" min="0" step="1000" required
                                                       style="font-size:16px; font-weight:800;"
                                                       value="${caDangXem.tienKetDuKien != null ? caDangXem.tienKetDuKien.longValue() : 0}"
                                                       oninput="calcShiftDiff()">
                                                <div style="display:flex; justify-content:space-between; font-size:12px; margin-top:4px;">
                                                    <span style="color:#64748b;">Chênh lệch két:</span>
                                                    <strong id="previewChenhLech" style="color:#15803d;">0 đ (Khớp két)</strong>
                                                </div>
                                            </div>
                                            <div style="margin-bottom:8px;">
                                                <label for="tienGiuLai" style="font-size:12px; font-weight:700; color:#475569; display:block; margin-bottom:4px;">Tiền giữ lại két cho ca sau (VND) *</label>
                                                <input id="tienGiuLai" class="form-control" type="number" name="tienGiuLai" min="0" step="1000" required
                                                       style="font-size:14.5px; font-weight:700;"
                                                       value="${caDangXem.tienKetDuKien != null && caDangXem.tienKetDuKien.longValue() < 1000000 ? caDangXem.tienKetDuKien.longValue() : 1000000}"
                                                       oninput="calcShiftDiff()">
                                                <div class="preset-row">
                                                    <button type="button" class="preset-btn" onclick="setGiuLai(0)">0 đ (Nộp hết)</button>
                                                    <button type="button" class="preset-btn" onclick="setGiuLai(1000000)">1.000.000 đ</button>
                                                    <button type="button" class="preset-btn" onclick="setGiuLai(2000000)">2.000.000 đ</button>
                                                </div>
                                                <div style="display:flex; justify-content:space-between; font-size:12.5px; margin-top:6px; padding:6px 9px; background:#eff6ff; border-radius:8px;">
                                                    <span style="color:#1e3a8a; font-weight:600;">Tiền nộp về Quản lý / Két tổng:</span>
                                                    <strong id="previewTienNop" style="color:#1d4ed8;">0 đ</strong>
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
                                    <c:when test="${caDangXem.dangMo}">
                                        <div style="background:#f8fafc; border:1px dashed #cbd5e1; border-radius:8px; padding:10px 12px; font-size:12.5px; color:#475569;">
                                            <i class="fa-solid fa-lock" style="color:#64748b; margin-right:5px;"></i>
                                            Khi kết thúc ca, vui lòng kiểm đếm tiền mặt thực tế để <strong>Quản lý</strong> chốt ca và nhận tiền nộp.
                                        </div>
                                    </c:when>
                                    <c:otherwise>
                                        <div class="rpt-row"><span>Giờ đóng ca:</span><strong>${caDangXem.chotLucVnFormatted}</strong></div>
                                        <div class="rpt-row"><span>Tiền thực đếm:</span><strong>${caDangXem.tienThucDemFormatted}</strong></div>
                                        <div class="rpt-row"><span>Tiền giữ lại cho ca sau:</span><strong>${caDangXem.tienGiuLaiFormatted}</strong></div>
                                        <div class="rpt-row"><span>Tiền nộp về két tổng:</span><strong style="color:#1d4ed8;">${caDangXem.tienNopFormatted}</strong></div>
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

                            <!-- CỘT PHẢI: 3 TAB (ĐƠN HÀNG | THU CHI & ĐỀ NGHỊ | LỊCH SỬ CA) -->
                            <div class="ca-card">
                                <div class="ipos-tabs">
                                    <button type="button" class="ipos-tab-btn ${activeTab == 'orders' ? 'active' : ''}" id="tabBtnOrders" onclick="switchIposTab('orders')">
                                        Đơn hàng trong ca (${hoaDonTrongCa.size()})
                                    </button>
                                    <button type="button" class="ipos-tab-btn ${activeTab == 'thuchi' ? 'active' : ''}" id="tabBtnThuChi" onclick="switchIposTab('thuchi')">
                                        Thu / Chi (${thuChiList.size()})
                                        <c:if test="${soDeNghiCho > 0}">
                                            <span class="badge-loai badge-wait" style="margin-left:4px; padding:1px 6px;">${soDeNghiCho} chờ</span>
                                        </c:if>
                                    </button>
                                    <button type="button" class="ipos-tab-btn ${activeTab == 'history' ? 'active' : ''}" id="tabBtnHistory" onclick="switchIposTab('history')">
                                        ${isManager ? 'Lịch sử ca' : 'Lịch sử ca của tôi'} (${lichSuCa.size()})
                                    </button>
                                </div>

                                <!-- TAB 1: ĐƠN HÀNG -->
                                <div class="ipos-tab-panel ${activeTab == 'orders' ? 'active' : ''}" id="tabPanelOrders">
                                    <c:if test="${not empty hoaDonTrongCa}">
                                        <div style="display:flex; gap:8px; flex-wrap:wrap; font-size:12px; color:#475569; margin-bottom:8px;">
                                            <span class="badge-loai badge-thu">Hoàn tất: ${soDonHoanTat}</span>
                                            <c:if test="${soDonChoTT > 0}"><span class="badge-loai badge-wait">Chờ TT: ${soDonChoTT}</span></c:if>
                                            <c:if test="${soDonHuy > 0}"><span class="badge-loai badge-chi">Đã hủy: ${soDonHuy}</span></c:if>
                                        </div>
                                    </c:if>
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

                                <!-- TAB 2: THU / CHI & ĐỀ NGHỊ THU / CHI -->
                                <div class="ipos-tab-panel ${activeTab == 'thuchi' ? 'active' : ''}" id="tabPanelThuChi">
                                    <c:if test="${caDangXem.dangMo}">
                                        <form action="${pageContext.request.contextPath}/ca-ban-hang" method="post" onsubmit="return validatePhieuForm()"
                                              style="background:#f8fafc; border:1px solid #e2e8f0; border-radius:10px; padding:10px 12px; margin-bottom:12px;">
                                            <input type="hidden" name="action" value="${isManager ? 'lapPhieu' : 'deNghiPhieu'}">
                                            <input type="hidden" name="maCa" value="${caDangXem.maCa}">
                                            <input type="hidden" name="maYeuCau" value="${requestUuid}">
                                            <div style="font-size:11.5px; font-weight:700; color:#475569; margin-bottom:6px;">
                                                ${isManager ? 'Lập phiếu Thu / Chi tiền mặt trực tiếp vào sổ két:' : 'Gửi đề nghị Thu / Chi tiền mặt (chờ Quản lý duyệt):'}
                                            </div>
                                            <div class="phieu-form-grid">
                                                <select name="loai" id="phieuLoai" class="form-control" style="height:36px; font-size:12.5px;">
                                                    <option value="THU">PHIẾU THU (+)</option>
                                                    <option value="CHI">PHIẾU CHI (−)</option>
                                                </select>
                                                <input type="number" name="soTien" id="phieuSoTien" min="1000" step="1000" required class="form-control" style="height:36px; font-size:12.5px;" placeholder="Số tiền (đ)">
                                                <input type="text" name="noiDung" id="phieuNoiDung" required maxlength="280" class="form-control" style="height:36px; font-size:12.5px;" placeholder="Nhập lý do thu / chi...">
                                                <button type="submit" class="btn btn-pink btn-sm" style="height:36px; white-space:nowrap; font-weight:700;">
                                                    ${isManager ? '+ Ghi phiếu' : '+ Gửi đề nghị'}
                                                </button>
                                            </div>
                                        </form>
                                    </c:if>

                                    <c:if test="${not empty deNghiList}">
                                        <div style="margin-bottom:14px;">
                                            <div style="font-size:12px; font-weight:800; color:#334155; margin-bottom:6px;">
                                                ĐỀ NGHỊ THU / CHI TỪ NHÂN VIÊN (${deNghiList.size()})
                                            </div>
                                            <div style="overflow-x:auto;">
                                                <table class="custom-table" style="width:100%;">
                                                    <thead>
                                                    <tr>
                                                        <th>Người đề nghị</th>
                                                        <th>Loại</th>
                                                        <th>Lý do</th>
                                                        <th style="text-align:right;">Số tiền</th>
                                                        <th>Trạng thái</th>
                                                        <c:if test="${isManager && caDangXem.dangMo}"><th>Duyệt</th></c:if>
                                                    </tr>
                                                    </thead>
                                                    <tbody>
                                                    <c:forEach items="${deNghiList}" var="dn">
                                                        <tr>
                                                            <td style="font-size:12px; font-weight:600;"><c:out value="${dn.TenNhanVien}"/></td>
                                                            <td>
                                                                <c:choose>
                                                                    <c:when test="${dn.Loai == 'THU'}"><span class="badge-loai badge-thu">+ Thu</span></c:when>
                                                                    <c:otherwise><span class="badge-loai badge-chi">− Chi</span></c:otherwise>
                                                                </c:choose>
                                                            </td>
                                                            <td style="font-size:12px;"><c:out value="${dn.NoiDung}"/></td>
                                                            <td style="text-align:right; font-weight:700; white-space:nowrap;"><c:out value="${dn.SoTienFormatted}"/></td>
                                                            <td>
                                                                <c:choose>
                                                                    <c:when test="${dn.TrangThai == 'CHO'}"><span class="badge-loai badge-wait">Chờ duyệt</span></c:when>
                                                                    <c:when test="${dn.TrangThai == 'DUYET'}"><span class="badge-loai badge-thu">Đã duyệt</span></c:when>
                                                                    <c:otherwise><span class="badge-loai badge-chi">Từ chối</span></c:otherwise>
                                                                </c:choose>
                                                            </td>
                                                            <c:if test="${isManager && caDangXem.dangMo}">
                                                                <td style="white-space:nowrap;">
                                                                    <c:if test="${dn.TrangThai == 'CHO'}">
                                                                        <form action="${pageContext.request.contextPath}/ca-ban-hang" method="post" style="display:inline;">
                                                                            <input type="hidden" name="action" value="duyetPhieu">
                                                                            <input type="hidden" name="maCa" value="${caDangXem.maCa}">
                                                                            <input type="hidden" name="maYeuCau" value="${dn.MaYeuCau}">
                                                                            <input type="hidden" name="chapNhan" value="1">
                                                                            <button type="submit" class="btn btn-sm" style="background:#16a34a; color:#fff; border:none; padding:3px 8px; font-size:11px; font-weight:700; border-radius:6px;">Duyệt</button>
                                                                        </form>
                                                                        <form action="${pageContext.request.contextPath}/ca-ban-hang" method="post" style="display:inline;">
                                                                            <input type="hidden" name="action" value="duyetPhieu">
                                                                            <input type="hidden" name="maCa" value="${caDangXem.maCa}">
                                                                            <input type="hidden" name="maYeuCau" value="${dn.MaYeuCau}">
                                                                            <input type="hidden" name="chapNhan" value="0">
                                                                            <button type="submit" class="btn btn-sm" style="background:#fee2e2; color:#b91c1c; border:1px solid #fecaca; padding:3px 8px; font-size:11px; font-weight:700; border-radius:6px;">Từ chối</button>
                                                                        </form>
                                                                    </c:if>
                                                                </td>
                                                            </c:if>
                                                        </tr>
                                                    </c:forEach>
                                                    </tbody>
                                                </table>
                                            </div>
                                        </div>
                                    </c:if>

                                    <div style="overflow-x:auto;">
                                        <table class="custom-table" style="width:100%;">
                                            <thead>
                                            <tr>
                                                <th>Mã</th>
                                                <th>Thời gian</th>
                                                <th>Người lập</th>
                                                <th>Loại</th>
                                                <th>Nội dung</th>
                                                <th style="text-align:right;">Số tiền</th>
                                            </tr>
                                            </thead>
                                            <tbody>
                                            <c:choose>
                                                <c:when test="${empty thuChiList}">
                                                    <tr><td colspan="6" style="text-align:center; padding:22px; color:#94a3b8;">Chưa có phiếu thu / chi nào.</td></tr>
                                                </c:when>
                                                <c:otherwise>
                                                    <c:forEach items="${thuChiList}" var="gd">
                                                        <tr>
                                                            <td><strong>#GD${gd.maGiaoDich}</strong></td>
                                                            <td style="font-size:12px; color:#475569; white-space:nowrap;">${gd.ghiLucVnFormatted}</td>
                                                            <td style="font-size:12px;"><c:out value="${not empty gd.tenNhanVien ? gd.tenNhanVien : 'Quản lý'}"/></td>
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

                                <!-- TAB 3: LỊCH SỬ CÁC CA (GỌN VỪA KHUNG) -->
                                <div class="ipos-tab-panel ${activeTab == 'history' ? 'active' : ''}" id="tabPanelHistory">
                                    <form action="${pageContext.request.contextPath}/ca-ban-hang" method="get" class="filter-bar">
                                        <input type="hidden" name="tab" value="history">
                                        <c:if test="${caDangXem != null}">
                                            <input type="hidden" name="maCa" value="${caDangXem.maCa}">
                                        </c:if>
                                        <input type="date" name="filterNgay" value="${filterNgay}" class="form-control" style="flex:0 1 124px; min-width:110px;" title="Lọc theo ngày kinh doanh">
                                        <c:if test="${isManager}">
                                            <select name="filterNv" class="form-control" style="flex:1 1 130px; min-width:110px;">
                                                <option value="">-- Tất cả NV --</option>
                                                <c:forEach items="${listNhanVien}" var="nv">
                                                    <option value="${nv.maTK}" ${filterNv == nv.maTK.toString() ? 'selected' : ''}><c:out value="${nv.hoTen}"/> (@<c:out value="${nv.username}"/>)</option>
                                                </c:forEach>
                                            </select>
                                        </c:if>
                                        <select name="filterTrangThai" class="form-control" style="flex:0 1 108px; min-width:95px;">
                                            <option value="">-- Trạng thái --</option>
                                            <option value="MO" ${filterTrangThai == 'MO' ? 'selected' : ''}>Đang mở</option>
                                            <option value="CHOT" ${filterTrangThai == 'CHOT' ? 'selected' : ''}>Đã chốt</option>
                                        </select>
                                        <button type="submit" class="btn btn-pink btn-sm" style="height:34px; font-weight:700; white-space:nowrap;">Lọc</button>
                                        <a href="${pageContext.request.contextPath}/ca-ban-hang?tab=history${caDangXem != null ? '&maCa='.concat(caDangXem.maCa) : ''}" class="btn btn-outline btn-sm" style="height:34px; display:inline-flex; align-items:center; text-decoration:none; background:#fff; white-space:nowrap;">Xóa lọc</a>
                                    </form>
                                    <div style="overflow-x:auto;">
                                        <table class="custom-table" style="width:100%;">
                                            <thead>
                                            <tr>
                                                <th>Ca &amp; NV đứng ca</th>
                                                <th>Thời gian</th>
                                                <th>Doanh thu / Thực đếm</th>
                                                <th style="text-align:right;">Chi tiết</th>
                                            </tr>
                                            </thead>
                                            <tbody>
                                            <c:choose>
                                                <c:when test="${empty lichSuCa}">
                                                    <tr><td colspan="4" style="text-align:center; padding:22px; color:#94a3b8;">Không tìm thấy ca bán hàng nào phù hợp.</td></tr>
                                                </c:when>
                                                <c:otherwise>
                                                    <c:forEach items="${lichSuCa}" var="c">
                                                        <tr style="${caDangXem != null && caDangXem.maCa == c.maCa ? 'background:#fff1f2;' : ''}">
                                                            <td>
                                                                <div style="display:flex; align-items:center; gap:5px; flex-wrap:wrap;">
                                                                    <a href="${pageContext.request.contextPath}/ca-ban-hang?maCa=${c.maCa}" style="font-weight:800; color:#0284c7; text-decoration:none;">#Ca${c.maCa}</a>
                                                                    <span style="font-size:11px; color:#64748b;">${c.tenCa}</span>
                                                                    <c:choose>
                                                                        <c:when test="${c.dangMo}"><span class="badge-loai badge-thu">Đang mở</span></c:when>
                                                                        <c:otherwise><span class="badge-loai" style="background:#f1f5f9; color:#475569; border:1px solid #cbd5e1;">Đã chốt</span></c:otherwise>
                                                                    </c:choose>
                                                                </div>
                                                                <div style="font-size:11.5px; color:#334155; margin-top:3px;"><c:out value="${c.danhSachNhanVienLabel}"/></div>
                                                            </td>
                                                            <td style="font-size:11.5px; color:#475569; white-space:nowrap;">
                                                                <div>Mở: ${c.moLucVnFormatted}</div>
                                                                <div>Đóng: ${c.dangMo ? '--' : c.chotLucVnFormatted}</div>
                                                            </td>
                                                            <td style="font-size:11.5px; white-space:nowrap;">
                                                                <div>NET: <strong style="color:#0369a1;">${c.tongHoaDonDaThuFormatted}</strong> • Két: ${c.tienKetDuKienFormatted}</div>
                                                                <div>
                                                                    Đếm: <strong>${c.tienThucDemFormatted}</strong>
                                                                    <c:if test="${c.tienNop != null}"> • <span style="color:#1d4ed8;">Nộp: ${c.tienNopFormatted}</span></c:if>
                                                                    <c:if test="${c.chenhLech != null}">
                                                                        •
                                                                        <c:choose>
                                                                            <c:when test="${c.chenhLech.signum() == 0}"><span style="color:#15803d; font-weight:700;">Khớp</span></c:when>
                                                                            <c:when test="${c.chenhLech.signum() > 0}"><span style="color:#0284c7; font-weight:700;">+${c.chenhLechFormatted}</span></c:when>
                                                                            <c:otherwise><span style="color:#b91c1c; font-weight:700;">${c.chenhLechFormatted}</span></c:otherwise>
                                                                        </c:choose>
                                                                    </c:if>
                                                                </div>
                                                            </td>
                                                            <td style="text-align:right; white-space:nowrap;">
                                                                <a href="${pageContext.request.contextPath}/ca-ban-hang?maCa=${c.maCa}" class="btn btn-outline btn-sm" style="text-decoration:none; padding:4px 8px; font-size:11.5px; font-weight:700;">
                                                                    <i class="fa-regular fa-eye"></i> Xem
                                                                </a>
                                                            </td>
                                                        </tr>
                                                    </c:forEach>
                                                </c:otherwise>
                                            </c:choose>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </c:if>

                    <%-- 3. KHI CHƯA CÓ CA ĐANG XEM: HIỂN THỊ BẢNG LỊCH SỬ FULL-WIDTH VỚI CỘT GỌN & BỘ LỌC --%>
                    <c:if test="${caDangXem == null}">
                        <div class="ca-card">
                            <div class="ca-card-title">
                                <span><i class="fa-solid fa-clock-rotate-left" style="color:#64748b; margin-right:6px;"></i> ${isManager ? 'Lịch sử ca bán hàng gần nhất' : 'Lịch sử ca bán hàng của tôi'}</span>
                                <span style="font-size:12px; color:#64748b; font-weight:500;">Bấm vào mã #Ca hoặc Xem chi tiết để xem báo cáo &amp; in lại</span>
                            </div>
                            <form action="${pageContext.request.contextPath}/ca-ban-hang" method="get" class="filter-bar">
                                <input type="date" name="filterNgay" value="${filterNgay}" class="form-control" style="width:142px;" title="Lọc theo ngày kinh doanh">
                                <c:if test="${isManager}">
                                    <select name="filterNv" class="form-control" style="width:185px;">
                                        <option value="">-- Tất cả nhân viên --</option>
                                        <c:forEach items="${listNhanVien}" var="nv">
                                            <option value="${nv.maTK}" ${filterNv == nv.maTK.toString() ? 'selected' : ''}><c:out value="${nv.hoTen}"/> (@<c:out value="${nv.username}"/>)</option>
                                        </c:forEach>
                                    </select>
                                </c:if>
                                <select name="filterTrangThai" class="form-control" style="width:130px;">
                                    <option value="">-- Trạng thái --</option>
                                    <option value="MO" ${filterTrangThai == 'MO' ? 'selected' : ''}>Đang mở</option>
                                    <option value="CHOT" ${filterTrangThai == 'CHOT' ? 'selected' : ''}>Đã chốt</option>
                                </select>
                                <button type="submit" class="btn btn-pink btn-sm" style="height:34px; font-weight:700;">Lọc lịch sử</button>
                                <a href="${pageContext.request.contextPath}/ca-ban-hang" class="btn btn-outline btn-sm" style="height:34px; display:inline-flex; align-items:center; text-decoration:none; background:#fff;">Xóa lọc</a>
                            </form>
                            <c:choose>
                                <c:when test="${empty lichSuCa}">
                                    <p style="text-align:center; padding:24px; color:#94a3b8; margin:0;">Chưa có ca bán hàng nào phù hợp.</p>
                                </c:when>
                                <c:otherwise>
                                    <div style="overflow-x:auto;">
                                        <table class="custom-table" style="width:100%;">
                                            <thead>
                                            <tr>
                                                <th>Ca &amp; Ngày KD</th>
                                                <th>NV đứng ca</th>
                                                <th>Mở / Đóng ca</th>
                                                <th>Đầu ca / Dự kiến</th>
                                                <th>Doanh thu NET</th>
                                                <th>Thực đếm / Nộp &amp; Lệch</th>
                                                <th>Trạng thái</th>
                                                <th>Chi tiết</th>
                                            </tr>
                                            </thead>
                                            <tbody>
                                            <c:forEach items="${lichSuCa}" var="c">
                                                <tr>
                                                    <td style="white-space:nowrap;">
                                                        <a href="${pageContext.request.contextPath}/ca-ban-hang?maCa=${c.maCa}" style="font-weight:800; color:#0284c7; text-decoration:none;">#Ca${c.maCa} • ${c.tenCa}</a>
                                                        <div style="font-size:11.5px; color:#64748b;">${c.ngayKinhDoanhFormatted}</div>
                                                    </td>
                                                    <td style="font-size:12.5px; font-weight:600; color:#0369a1; max-width:200px;"><c:out value="${c.danhSachNhanVienLabel}"/></td>
                                                    <td style="font-size:11.5px; white-space:nowrap;">
                                                        <div>Mở: ${c.moLucVnFormatted}</div>
                                                        <div style="color:#64748b;">Đóng: ${c.dangMo ? '--' : c.chotLucVnFormatted}</div>
                                                    </td>
                                                    <td style="font-size:12px; white-space:nowrap;">
                                                        <div>Đầu ca: ${c.tienDauCaFormatted}</div>
                                                        <div><strong>Dự kiến: ${c.tienKetDuKienFormatted}</strong></div>
                                                    </td>
                                                    <td style="white-space:nowrap;">
                                                        <strong style="color:#0369a1;">${c.tongHoaDonDaThuFormatted}</strong>
                                                        <div style="font-size:11px; color:#64748b;">${c.soHoaDonDaThu} đơn</div>
                                                    </td>
                                                    <td style="font-size:12px; white-space:nowrap;">
                                                        <div>Thực đếm: <strong>${c.tienThucDemFormatted}</strong></div>
                                                        <div>
                                                            <c:if test="${c.tienNop != null}"><span style="color:#1d4ed8;">Nộp: ${c.tienNopFormatted}</span> &bull; </c:if>
                                                            <c:choose>
                                                                <c:when test="${c.chenhLech == null}">-</c:when>
                                                                <c:when test="${c.chenhLech.signum() == 0}"><span style="color:#15803d; font-weight:700;">Lệch: 0 đ</span></c:when>
                                                                <c:when test="${c.chenhLech.signum() > 0}"><span style="color:#0284c7; font-weight:700;">+${c.chenhLechFormatted}</span></c:when>
                                                                <c:otherwise><span style="color:#b91c1c; font-weight:700;">${c.chenhLechFormatted}</span></c:otherwise>
                                                            </c:choose>
                                                        </div>
                                                    </td>
                                                    <td style="white-space:nowrap;">
                                                        <c:choose>
                                                            <c:when test="${c.dangMo}"><span class="badge-loai badge-thu">Đang mở</span></c:when>
                                                            <c:otherwise><span class="badge-loai" style="background:#f1f5f9; color:#475569; border:1px solid #cbd5e1;">Đã chốt</span></c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                    <td style="white-space:nowrap;">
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
                    <div style="font-size:12px; font-weight:700; color:#475569; margin-top:2px;">
                        ${caDangXem.dangMo ? 'BÁO CÁO CA ĐANG MỞ (TẠM TÍNH)' : 'BÁO CÁO CHỐT CA BÁN HÀNG'}
                    </div>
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
                <div class="rpt-row"><span>Tiền giữ lại két ca sau:</span><strong>${caDangXem.tienGiuLaiFormatted}</strong></div>
                <div class="rpt-row"><span>Tiền nộp về két tổng:</span><strong>${caDangXem.tienNopFormatted}</strong></div>
                <div class="rpt-row"><span>Chênh lệch:</span><strong>${caDangXem.chenhLechFormatted}</strong></div>
                <c:if test="${not empty caDangXem.ghiChuChot}">
                    <div style="font-size:11.5px; color:#475569; margin-top:6px;">Ghi chú: <c:out value="${caDangXem.ghiChuChot}"/></div>
                </c:if>
            </div>
            <div class="print-modal-actions">
                <button type="button" class="btn btn-ghost btn-sm" onclick="closeShiftPrintModal()">Đóng</button>
                <button type="button" class="btn btn-pink btn-sm" onclick="window.print()">
                    <i class="fa-solid fa-print" style="margin-right:5px;"></i> ${caDangXem.dangMo ? 'In báo cáo ca' : 'In phiếu chốt ca'}
                </button>
            </div>
        </div>
    </div>
</c:if>

<!-- MODAL ĐỔI NHÂN VIÊN ĐỨNG CA ĐANG MỞ (CHỈ QUẢN LÝ) -->
<c:if test="${isManager && caDangXem != null && caDangXem.dangMo}">
    <div class="print-modal-overlay" id="editNvModal" onclick="if(event.target===this) closeEditNvModal()">
        <div class="print-modal-box" style="max-width:480px;">
            <form action="${pageContext.request.contextPath}/ca-ban-hang" method="post" onsubmit="return validateEditNvForm()" style="display:flex; flex-direction:column; max-height:90vh;">
                <input type="hidden" name="action" value="capNhatNhanVien">
                <input type="hidden" name="maCa" value="${caDangXem.maCa}">
                <input type="hidden" name="cheDoPhanCong" id="editCheDoInput" value="${not empty caDangXem.dsMaNhanVien ? 'assign' : 'self'}">
                <div style="padding:14px 18px; border-bottom:1px solid #e2e8f0; display:flex; justify-content:space-between; align-items:center;">
                    <strong style="font-size:15px;">Đổi nhân viên đứng quầy — #Ca${caDangXem.maCa}</strong>
                    <button type="button" onclick="closeEditNvModal()" style="border:none; background:#f1f5f9; width:28px; height:28px; border-radius:50%; cursor:pointer; font-weight:700;">✕</button>
                </div>
                <div style="padding:14px 18px; overflow-y:auto;">
                    <div class="mode-switch-row">
                        <button type="button" id="editBtnAssign" class="mode-pill ${not empty caDangXem.dsMaNhanVien ? 'active' : ''}" onclick="setEditMode('assign')" ${empty listNhanVien ? 'disabled' : ''}>
                            👥 Phân công nhân viên (1–5 NV)
                        </button>
                        <button type="button" id="editBtnSelf" class="mode-pill ${empty caDangXem.dsMaNhanVien ? 'active' : ''}" onclick="setEditMode('self')">
                            🧑‍💼 Quản lý tự đứng quầy
                        </button>
                    </div>
                    <div id="editNvArea" style="${empty caDangXem.dsMaNhanVien ? 'display:none;' : ''}">
                        <div class="nv-list-box" id="editNvListBox" style="max-height:240px;">
                            <c:forEach items="${listNhanVien}" var="nv">
                                <c:set var="isCheckedNv" value="${caDangXem.dsMaNhanVien.contains(nv.maTK)}" />
                                <label class="nv-row-item ${isCheckedNv ? 'selected' : ''}">
                                    <div style="display:flex; align-items:center; gap:9px;">
                                        <input type="checkbox" name="maNhanVienIds" value="${nv.maTK}" ${isCheckedNv ? 'checked' : ''}
                                               onchange="onToggleEditNvCheckbox(this)"
                                               style="width:16px; height:16px; accent-color:#e11d48;">
                                        <div>
                                            <div style="font-weight:700;"><c:out value="${nv.hoTen}"/> <span style="color:#94a3b8; font-weight:500;">(@<c:out value="${nv.username}"/>)</span></div>
                                            <div style="font-size:11px; color:#64748b;"><c:out value="${nv.email}"/></div>
                                        </div>
                                    </div>
                                </label>
                            </c:forEach>
                        </div>
                    </div>
                    <div id="editSelfArea" style="${empty caDangXem.dsMaNhanVien ? '' : 'display:none;'} background:#f8fafc; border:1px dashed #cbd5e1; border-radius:10px; padding:12px; font-size:12.5px; color:#475569;">
                        Chuyển ca về chế độ <strong>Quản lý tự đứng quầy</strong> (gỡ phân công nhân viên hiện tại).
                    </div>
                </div>
                <div class="print-modal-actions">
                    <button type="button" class="btn btn-ghost btn-sm" onclick="closeEditNvModal()">Hủy</button>
                    <button type="submit" class="btn btn-pink btn-sm" style="font-weight:700;">Lưu thay đổi</button>
                </div>
            </form>
        </div>
    </div>
</c:if>

<script>
    const EXPECTED_CASH = ${caDangXem != null && caDangXem.tienKetDuKien != null ? caDangXem.tienKetDuKien : 0};
    const PENDING_ORDER_COUNT = ${not empty donCho ? donCho.size() : 0};
    const PENDING_REQUEST_COUNT = ${soDeNghiCho != null ? soDeNghiCho : 0};
    const MAX_STAFF_PER_SHIFT = 5;

    function switchIposTab(tab) {
        const tabs = { orders: ['tabBtnOrders', 'tabPanelOrders'], thuchi: ['tabBtnThuChi', 'tabPanelThuChi'], history: ['tabBtnHistory', 'tabPanelHistory'] };
        Object.keys(tabs).forEach(k => {
            const btn = document.getElementById(tabs[k][0]);
            const panel = document.getElementById(tabs[k][1]);
            if (btn) btn.classList.toggle('active', k === tab);
            if (panel) panel.classList.toggle('active', k === tab);
        });
    }

    function setOpenMode(mode) {
        const hidden = document.getElementById('cheDoPhanCongInput');
        const btnAssign = document.getElementById('btnModeAssign');
        const btnSelf = document.getElementById('btnModeSelf');
        const assignArea = document.getElementById('assignNvArea');
        const selfArea = document.getElementById('selfNvArea');
        if (hidden) hidden.value = mode;
        if (btnAssign) btnAssign.classList.toggle('active', mode === 'assign');
        if (btnSelf) btnSelf.classList.toggle('active', mode === 'self');
        if (assignArea) assignArea.style.display = mode === 'assign' ? 'block' : 'none';
        if (selfArea) selfArea.style.display = mode === 'self' ? 'block' : 'none';
    }

    function setEditMode(mode) {
        const hidden = document.getElementById('editCheDoInput');
        const btnAssign = document.getElementById('editBtnAssign');
        const btnSelf = document.getElementById('editBtnSelf');
        const assignArea = document.getElementById('editNvArea');
        const selfArea = document.getElementById('editSelfArea');
        if (hidden) hidden.value = mode;
        if (btnAssign) btnAssign.classList.toggle('active', mode === 'assign');
        if (btnSelf) btnSelf.classList.toggle('active', mode === 'self');
        if (assignArea) assignArea.style.display = mode === 'assign' ? 'block' : 'none';
        if (selfArea) selfArea.style.display = mode === 'self' ? 'block' : 'none';
    }

    function setGiuLai(val) {
        const giuInp = document.getElementById('tienGiuLai');
        if (giuInp) {
            giuInp.value = val;
            calcShiftDiff();
        }
    }

    function calcShiftDiff() {
        const inp = document.getElementById('tienThucDem');
        const out = document.getElementById('previewChenhLech');
        const giuInp = document.getElementById('tienGiuLai');
        const nopOut = document.getElementById('previewTienNop');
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
        if (giuInp && nopOut) {
            const giu = parseFloat(giuInp.value) || 0;
            const nop = val - giu;
            if (giu < 0 || giu > val) {
                nopOut.style.color = '#b91c1c';
                nopOut.textContent = 'Vượt tiền thực đếm!';
            } else {
                nopOut.style.color = '#1d4ed8';
                nopOut.textContent = new Intl.NumberFormat('vi-VN').format(nop) + ' đ';
            }
        }
    }

    function submitCloseShift(actionType) {
        const form = document.getElementById('closeShiftForm');
        const inp = document.getElementById('tienThucDem');
        const giuInp = document.getElementById('tienGiuLai');
        const note = document.getElementById('ghiChuChot');
        if (!form || !inp) return;
        if (PENDING_REQUEST_COUNT > 0) {
            alert('Vui lòng duyệt hoặc từ chối ' + PENDING_REQUEST_COUNT + ' đề nghị Thu/Chi đang chờ ở tab Thu / Chi trước khi đóng ca!');
            switchIposTab('thuchi');
            return;
        }
        const val = parseFloat(inp.value);
        if (isNaN(val) || val < 0) {
            alert('Vui lòng nhập số tiền mặt thực đếm >= 0!');
            inp.focus();
            return;
        }
        if (giuInp) {
            const giu = parseFloat(giuInp.value);
            if (isNaN(giu) || giu < 0 || giu > val) {
                alert('Tiền giữ lại két cho ca sau phải từ 0 đến tiền mặt thực đếm!');
                giuInp.focus();
                return;
            }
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
        if (!nd) { alert('Vui lòng nhập lý do thu/chi!'); return false; }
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

    function openEditNvModal() {
        const m = document.getElementById('editNvModal');
        if (m) m.classList.add('active');
    }

    function closeEditNvModal() {
        const m = document.getElementById('editNvModal');
        if (m) m.classList.remove('active');
    }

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

    function onToggleEditNvCheckbox(cb) {
        const checked = document.querySelectorAll('#editNvListBox input[name="maNhanVienIds"]:checked');
        if (checked.length > MAX_STAFF_PER_SHIFT) {
            cb.checked = false;
            alert('Mỗi ca chỉ phân công tối đa ' + MAX_STAFF_PER_SHIFT + ' nhân viên đứng quầy!');
            return;
        }
        const row = cb.closest('.nv-row-item');
        if (row) row.classList.toggle('selected', cb.checked);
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
            alert('Vui lòng nhập số tiền mặt đầu ca hợp lệ (>= 0)!');
            if (tienInp) tienInp.focus();
            return false;
        }
        const mode = document.getElementById('cheDoPhanCongInput') ? document.getElementById('cheDoPhanCongInput').value : 'assign';
        if (mode === 'assign') {
            const checked = document.querySelectorAll('#nvListBox input[name="maNhanVienIds"]:checked');
            if (checked.length === 0) {
                alert('Vui lòng chọn ít nhất 1 nhân viên đứng quầy (hoặc bấm "Quản lý tự đứng quầy")!');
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

    function validateEditNvForm() {
        const mode = document.getElementById('editCheDoInput') ? document.getElementById('editCheDoInput').value : 'assign';
        if (mode === 'assign') {
            const checked = document.querySelectorAll('#editNvListBox input[name="maNhanVienIds"]:checked');
            if (checked.length === 0) {
                alert('Vui lòng chọn ít nhất 1 nhân viên (hoặc chọn Quản lý tự đứng quầy)!');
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
