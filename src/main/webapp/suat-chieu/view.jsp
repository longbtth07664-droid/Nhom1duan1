<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý Lịch chiếu (Suất chiếu) - CINEMAX</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/cinema-theme.css?v=15">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/css/select2.min.css">
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/js/select2.min.js"></script>
    <style>
        .select2-container--default .select2-selection--single {
            height: 38px;
            border: 1px solid var(--border-subtle, #e2e8f0);
            border-radius: 8px;
            display: flex;
            align-items: center;
            background: #fff;
        }
        .select2-container--default .select2-selection--single .select2-selection__rendered {
            line-height: 36px;
            padding-left: 12px;
            color: var(--text-primary, #0f172a);
            font-size: 13px;
        }
        .select2-container--default .select2-selection--single .select2-selection__arrow {
            height: 36px;
        }
        .select2-dropdown {
            border-color: var(--border-subtle, #e2e8f0);
            border-radius: 8px;
            font-size: 13px;
            z-index: 99999;
        }
        .room-check-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(175px, 1fr));
            gap: 8px;
            max-height: 160px;
            overflow-y: auto;
            padding: 8px;
            border: 1px solid #e2e8f0;
            border-radius: 10px;
            background: #f8fafc;
        }
        .room-check-item {
            display: flex;
            align-items: center;
            gap: 8px;
            padding: 7px 10px;
            background: #fff;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            cursor: pointer;
            font-size: 12.5px;
            font-weight: 600;
            transition: all .15s;
        }
        .room-check-item:has(input:checked) {
            border-color: #ec4899;
            background: #fdf2f8;
            color: #be185d;
        }
        .time-tag-list {
            display: flex;
            flex-wrap: wrap;
            gap: 6px;
            margin-top: 8px;
            min-height: 30px;
        }
        .time-tag {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 4px 10px;
            border-radius: 99px;
            background: #e0f2fe;
            color: #0369a1;
            font-weight: 700;
            font-size: 12.5px;
        }
        .time-tag button {
            border: none;
            background: none;
            color: #0369a1;
            cursor: pointer;
            font-weight: 800;
            padding: 0;
            line-height: 1;
        }
        .btn-time-chip.selected-slot {
            background: #ec4899;
            color: #fff;
            border-color: #ec4899;
        }
        .grouped-slots-wrap {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
        }
        .slot-pill-card {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 6px 10px;
            border-radius: 10px;
            border: 1px solid #e2e8f0;
            background: #f8fafc;
            font-size: 12px;
        }
        .slot-pill-card.cancelled {
            opacity: 0.65;
            background: #fef2f2;
            border-color: #fecaca;
        }
        .room-schedule-group {
            margin-bottom: 10px;
        }
        .room-schedule-group:last-child {
            margin-bottom: 0;
        }
        .room-group-label {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            font-size: 12px;
            font-weight: 700;
            color: #334155;
            margin-bottom: 6px;
        }
        .showtime-cards-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(225px, 1fr));
            gap: 8px;
        }
        .showtime-card-2tier {
            display: flex;
            flex-direction: column;
            gap: 6px;
            padding: 9px 11px;
            border-radius: 10px;
            border: 1px solid #e2e8f0;
            background: #ffffff;
            box-shadow: 0 1px 2px rgba(15, 23, 42, 0.03);
            transition: border-color .15s, box-shadow .15s;
        }
        .showtime-card-2tier:hover {
            border-color: #cbd5e1;
            box-shadow: 0 3px 8px rgba(15, 23, 42, 0.06);
        }
        .showtime-card-2tier.cancelled {
            opacity: 0.65;
            background: #fef2f2;
            border-color: #fecaca;
        }
        .sc-card-top {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 6px;
        }
        .sc-card-time {
            font-size: 13.5px;
            font-weight: 800;
            color: #0f172a;
            letter-spacing: -0.2px;
        }
        .sc-card-bottom {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 6px;
            font-size: 11.5px;
        }
        .sc-card-meta {
            display: inline-flex;
            align-items: center;
            gap: 5px;
            flex-wrap: wrap;
        }
        .batch-step-box {
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            padding: 12px 14px;
            margin-bottom: 12px;
        }
        .batch-step-title {
            font-size: 12.5px;
            font-weight: 800;
            color: #0f172a;
            margin-bottom: 10px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 8px;
        }
        .room-booked-hint {
            margin-top: 3px;
            font-size: 10.5px;
            color: #0369a1;
            line-height: 1.35;
        }
        :root {
            --primary-blue: #0284c7;
            --primary-blue-soft: #e0f2fe;
            --success-green: #10b981;
            --success-green-soft: #d1fae5;
            --warning-orange: #f59e0b;
            --warning-orange-soft: #fef3c7;
            --danger-red: #ef4444;
            --danger-red-soft: #fee2e2;
            --purple-badge: #8b5cf6;
            --purple-badge-soft: #ede9fe;
        }

        .page-header-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 20px;
        }
        .search-top-box {
            display: flex;
            align-items: center;
            background: #fff;
            border: 1px solid var(--border-subtle);
            border-radius: 99px;
            padding: 8px 18px;
            width: 320px;
            gap: 10px;
            box-shadow: 0 2px 6px rgba(0,0,0,0.02);
        }
        .search-top-box input {
            border: none;
            outline: none;
            font-size: 13px;
            width: 100%;
            background: transparent;
        }

        /* 5 Thống kê Cards */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(5, 1fr);
            gap: 14px;
            margin-bottom: 20px;
        }
        .stat-card-custom {
            background: #fff;
            border-radius: 14px;
            border: 1px solid var(--border-subtle);
            padding: 14px 16px;
            display: flex;
            align-items: center;
            gap: 14px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.02);
        }
        .stat-icon-wrap {
            width: 44px;
            height: 44px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 18px;
            flex-shrink: 0;
        }
        .stat-icon-blue { background: var(--primary-blue-soft); color: var(--primary-blue); }
        .stat-icon-green { background: var(--success-green-soft); color: var(--success-green); }
        .stat-icon-orange { background: var(--warning-orange-soft); color: var(--warning-orange); }
        .stat-icon-red { background: var(--danger-red-soft); color: var(--danger-red); }
        .stat-icon-purple { background: var(--purple-badge-soft); color: var(--purple-badge); }

        .stat-num { font-size: 20px; font-weight: 800; line-height: 1.2; color: var(--text-primary); }
        .stat-txt { font-size: 12px; color: var(--text-muted); font-weight: 500; }

        /* Filter Toolbar Card */
        .filter-panel {
            background: #fff;
            border-radius: 14px;
            border: 1px solid var(--border-subtle);
            padding: 16px 20px;
            margin-bottom: 20px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.02);
        }
        .filter-grid {
            display: grid;
            grid-template-columns: 1.4fr 1.2fr 1.1fr 1fr 1fr auto;
            gap: 12px;
            align-items: flex-end;
        }
        .filter-item label {
            display: flex;
            align-items: center;
            gap: 6px;
            font-size: 11px;
            font-weight: 700;
            color: var(--text-secondary);
            margin-bottom: 6px;
            text-transform: uppercase;
            letter-spacing: 0.3px;
        }
        .filter-input {
            width: 100%;
            height: 38px;
            padding: 0 10px;
            border: 1px solid var(--border-subtle);
            border-radius: 8px;
            background: var(--bg-input);
            font-size: 12.5px;
            color: var(--text-primary);
            outline: none;
            box-sizing: border-box;
        }
        .filter-input:focus { border-color: var(--pink); background: #fff; }

        /* Badges */
        .format-badge {
            display: inline-block;
            padding: 3px 10px;
            border-radius: 6px;
            font-size: 11px;
            font-weight: 800;
            text-transform: uppercase;
        }
        .format-2d { background: #e0f2fe; color: #0284c7; }
        .format-3d { background: #fef3c7; color: #d97706; }
        .format-imax { background: #ede9fe; color: #7c3aed; }

        .status-dot-badge {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            font-size: 12px;
            font-weight: 600;
        }
        .status-dot { width: 7px; height: 7px; border-radius: 50%; }
        .st-active { color: #10b981; }
        .st-active .status-dot { background: #10b981; }
        .st-upcoming { color: #f59e0b; }
        .st-upcoming .status-dot { background: #f59e0b; }
        .st-closed { color: #64748b; }
        .st-closed .status-dot { background: #64748b; }
        .st-cancelled { color: #ef4444; }
        .st-cancelled .status-dot { background: #ef4444; }

        /* Action Buttons */
        .btn-action-icon {
            width: 32px;
            height: 32px;
            border-radius: 8px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            border: 1px solid transparent;
            cursor: pointer;
            font-size: 13px;
            transition: all 0.2s;
            text-decoration: none;
        }
        .btn-edit { background: #eff6ff; color: #2563eb; border-color: #bfdbfe; }
        .btn-edit:hover { background: #2563eb; color: #fff; }
        .btn-cancel { background: #fef2f2; color: #dc2626; border-color: #fecaca; }
        .btn-cancel:hover { background: #dc2626; color: #fff; }
        .btn-view { background: #f8fafc; color: #64748b; border-color: #e2e8f0; }
        .btn-view:hover { background: #64748b; color: #fff; }

        /* Quick Time Slots */
        .quick-time-group {
            display: flex;
            flex-wrap: wrap;
            gap: 6px;
            margin-top: 8px;
        }
        .btn-time-chip {
            padding: 4px 10px;
            border-radius: 6px;
            border: 1px solid var(--border-subtle);
            background: #fff;
            font-size: 11px;
            font-weight: 700;
            color: var(--text-secondary);
            cursor: pointer;
            transition: all 0.2s;
        }
        .btn-time-chip:hover {
            border-color: var(--pink);
            color: var(--pink);
            background: var(--pink-soft);
        }

        .movie-cell {
            display: flex;
            align-items: center;
            gap: 10px;
        }
        .movie-thumb {
            width: 34px;
            height: 48px;
            border-radius: 4px;
            object-fit: cover;
            background: #e2e8f0;
            flex-shrink: 0;
        }

        .modal-form-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 14px;
        }
        .full-col { grid-column: 1 / -1; }

        /* Pagination Styles */
        .table-pagination-footer {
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
            font-weight: 500;
        }
        .pagination-info strong {
            color: var(--text-primary);
            font-weight: 700;
        }
        .pagination-wrapper {
            display: flex;
            align-items: center;
            gap: 6px;
        }
        .page-chip, .page-nav-btn {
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
            user-select: none;
        }
        .page-chip:hover, .page-nav-btn:hover {
            border-color: var(--pink);
            color: var(--pink);
            background: #fff1f2;
        }
        .page-chip.active {
            background: var(--pink);
            border-color: var(--pink);
            color: #ffffff;
            font-weight: 700;
            box-shadow: 0 2px 6px rgba(225, 29, 72, 0.25);
            pointer-events: none;
        }
        .page-nav-btn.disabled {
            opacity: 0.4;
            cursor: not-allowed;
            pointer-events: none;
            background: #f8fafc;
            border-color: #e2e8f0;
            color: #94a3b8;
        }
        .page-dots {
            min-width: 24px;
            text-align: center;
            color: #94a3b8;
            font-weight: 700;
            font-size: 14px;
            letter-spacing: 1px;
        }
        .page-size-select {
            height: 34px;
            padding: 0 8px;
            border-radius: 8px;
            border: 1px solid #e2e8f0;
            background: #ffffff;
            font-size: 12.5px;
            color: #475569;
            font-weight: 600;
            outline: none;
            cursor: pointer;
            transition: border-color 0.2s;
        }
        .page-size-select:focus {
            border-color: var(--pink);
        }

        /* TIMELINE LỊCH PHÒNG CHIẾU */
        .timeline-container {
            padding: 20px;
            display: flex;
            flex-direction: column;
            gap: 16px;
            background: #f8fafc;
        }
        .timeline-room-card {
            background: #ffffff;
            border: 1px solid var(--border-subtle);
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 1px 3px rgba(0,0,0,0.02);
            transition: box-shadow 0.2s;
        }
        .timeline-room-card:hover {
            box-shadow: 0 4px 12px rgba(0,0,0,0.05);
        }
        .timeline-room-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 12px 18px;
            background: #ffffff;
            border-bottom: 1px solid #f1f5f9;
        }
        .timeline-room-icon {
            width: 36px;
            height: 36px;
            border-radius: 10px;
            background: #e0f2fe;
            color: #0284c7;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 16px;
        }
        .timeline-slots-track {
            padding: 16px 18px;
            display: flex;
            flex-wrap: wrap;
            gap: 14px;
            background: #fafbfc;
            min-height: 80px;
            align-items: center;
        }
        .timeline-slot-card {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 10px;
            padding: 12px 14px;
            width: 220px;
            flex-shrink: 0;
            box-shadow: 0 1px 3px rgba(0,0,0,0.03);
            transition: all 0.2s ease;
            position: relative;
        }
        .timeline-slot-card:hover {
            border-color: #0284c7;
            transform: translateY(-2px);
            box-shadow: 0 4px 10px rgba(2, 132, 199, 0.12);
        }
        .slot-time-badge {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            font-size: 12px;
            color: #0284c7;
            background: #f0f9ff;
            border: 1px solid #bae6fd;
            padding: 3px 8px;
            border-radius: 6px;
            margin-bottom: 8px;
        }
        .slot-movie-title {
            font-size: 13.5px;
            font-weight: 700;
            color: #0f172a;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
            margin-bottom: 6px;
        }
        .slot-meta {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 8px;
        }
        .slot-footer {
            display: flex;
            align-items: center;
            justify-content: space-between;
            border-top: 1px dashed #f1f5f9;
            padding-top: 8px;
            margin-top: 4px;
        }
        .timeline-empty-room {
            color: #94a3b8;
            font-size: 13px;
            font-style: italic;
            display: flex;
            align-items: center;
            padding: 10px 4px;
        }
        .btn-range {
            transition: all 0.2s ease;
        }
        .btn-range:hover {
            background: #fff1f2 !important;
            color: var(--pink) !important;
        }

        /* Responsive cho Lịch chiếu */
        @media (max-width: 1200px) {
            .stats-grid {
                grid-template-columns: repeat(3, 1fr);
            }
            .filter-grid {
                grid-template-columns: repeat(3, 1fr);
            }
        }
        @media (max-width: 768px) {
            .stats-grid {
                grid-template-columns: repeat(2, 1fr);
            }
            .filter-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>
<body>
<div class="app-shell">

    <!-- MENU BÊN TRÁI ĐỒNG BỘ -->
    <c:choose>
        <c:when test="${sessionScope.userRole == 'NhanVien' || sessionScope.userRole == 'Nhân viên'}">
            <jsp:include page="/menunv.jsp" />
        </c:when>
        <c:otherwise>
            <jsp:include page="/menuadmin.jsp" />
        </c:otherwise>
    </c:choose>

    <!-- MAIN CONTENT WRAPPER -->
    <div class="main-wrapper" style="flex: 1; padding: 24px; background: #f8fafc; overflow-y: auto;">

        <!-- TOP BAR: Search & Action -->
        <div class="page-header-row">
            <div style="display: flex; align-items: center; gap: 14px;">
                <div style="width: 44px; height: 44px; border-radius: 12px; background: #fff; border: 1px solid var(--border-subtle); display: flex; align-items: center; justify-content: center; font-size: 20px; color: var(--pink);">
                    🎬
                </div>
                <div>
                    <h1 style="font-size: 20px; font-weight: 800; margin: 0; color: var(--text-primary);">Quản lý Lịch chiếu (Suất chiếu)</h1>
                    <p style="font-size: 12px; color: var(--text-muted); margin: 3px 0 0;">Quản lý, theo dõi và điều chỉnh lịch chiếu phim tại rạp</p>
                </div>
            </div>

            <div style="display: flex; align-items: center; gap: 12px;">
                <form action="${pageContext.request.contextPath}/suat-chieu/view" method="GET" class="search-top-box">
                    <i class="fa-solid fa-magnifying-glass" style="color: #94a3b8; font-size: 13px;"></i>
                    <input type="text" name="keyword" value="${filterKeyword}" placeholder="Tìm kiếm phim, phòng chiếu...">
                </form>
                <button type="button" class="btn btn-pink" style="height: 42px; border-radius: 10px; font-weight: 700; display: inline-flex; align-items: center; gap: 8px;" onclick="openAddSuatChieu()">
                    <i class="fa-solid fa-plus"></i> Thêm suất chiếu
                </button>
            </div>
        </div>

        <!-- THÔNG BÁO THÀNH CÔNG / CẢNH BÁO TẠO LỊCH HÀNG LOẠT -->
        <c:if test="${not empty flashSuccess}">
            <div style="background: #ecfdf5; border: 1px solid #10b981; color: #065f46; padding: 12px 16px; border-radius: 10px; margin-bottom: 14px; font-weight: 600;">
                <i class="fa-solid fa-circle-check"></i> <c:out value="${flashSuccess}"/>
            </div>
        </c:if>
        <c:if test="${not empty flashWarning}">
            <div style="background: #fffbeb; border: 1px solid #f59e0b; color: #92400e; padding: 12px 16px; border-radius: 10px; margin-bottom: 14px; font-weight: 600;">
                <i class="fa-solid fa-triangle-exclamation"></i> <c:out value="${flashWarning}"/>
            </div>
        </c:if>

        <!-- BỘ LỌC TÌM KIẾM -->
        <form action="${pageContext.request.contextPath}/suat-chieu/view" method="GET" class="filter-panel" id="filterForm" onsubmit="document.getElementById('pageNumberInput').value = 1;">
            <input type="hidden" name="page" id="pageNumberInput" value="${currentPage}">
            <input type="hidden" name="pageSize" id="pageSizeInput" value="${pageSize}">
            <c:if test="${not empty filterKeyword}">
                <input type="hidden" name="keyword" value="${filterKeyword}">
            </c:if>
            <div class="filter-grid">
                <div class="filter-item">
                    <label><i class="fa-regular fa-calendar"></i> Ngày chiếu</label>
                    <div style="display: flex; gap: 6px;">
                        <input type="date" name="tuNgay" id="filterTuNgay" value="${filterTuNgay}" class="filter-input" title="Từ ngày">
                        <input type="date" name="denNgay" id="filterDenNgay" value="${filterDenNgay}" class="filter-input" title="Đến ngày">
                    </div>
                </div>

                <div class="filter-item">
                    <label><i class="fa-solid fa-clapperboard"></i> Phim</label>
                    <select name="maPhim" class="filter-input select2-filter">
                        <option value="">Tất cả phim</option>
                        <c:forEach items="${listPhim}" var="p">
                            <option value="${p.maPhim}" ${p.maPhim == filterMaPhim ? 'selected' : ''}>${p.tenPhim}</option>
                        </c:forEach>
                    </select>
                </div>

                <div class="filter-item">
                    <label><i class="fa-solid fa-door-open"></i> Phòng chiếu</label>
                    <select name="maPhong" class="filter-input select2-filter">
                        <option value="">Tất cả phòng</option>
                        <c:forEach items="${listPhong}" var="pc">
                            <option value="${pc.maPhong}" ${pc.maPhong == filterMaPhong ? 'selected' : ''}>${pc.tenPhong}</option>
                        </c:forEach>
                    </select>
                </div>

                <div class="filter-item">
                    <label><i class="fa-solid fa-tag"></i> Định dạng</label>
                    <select name="dinhDang" class="filter-input select2-filter">
                        <option value="">Tất cả định dạng</option>
                        <option value="2D" ${filterDinhDang == '2D' ? 'selected' : ''}>2D</option>
                        <option value="3D" ${filterDinhDang == '3D' ? 'selected' : ''}>3D</option>
                        <option value="IMAX" ${filterDinhDang == 'IMAX' ? 'selected' : ''}>IMAX</option>
                    </select>
                </div>

                <div class="filter-item">
                    <label><i class="fa-regular fa-circle-dot"></i> Trạng thái</label>
                    <select name="trangThai" class="filter-input select2-filter">
                        <option value="">Tất cả trạng thái</option>
                        <option value="Đang mở bán" ${filterTrangThai == 'Đang mở bán' ? 'selected' : ''}>Đang mở bán</option>
                        <option value="Sắp diễn ra" ${filterTrangThai == 'Sắp diễn ra' ? 'selected' : ''}>Sắp diễn ra</option>
                        <option value="Đã đóng bán" ${filterTrangThai == 'Đã đóng bán' ? 'selected' : ''}>Đã đóng bán</option>
                        <option value="Đã hủy" ${filterTrangThai == 'Đã hủy' ? 'selected' : ''}>Đã hủy</option>
                    </select>
                </div>

                <div style="display: flex; gap: 8px;">
                    <button type="submit" class="btn btn-pink" style="height: 38px; border-radius: 8px; font-weight: 700; padding: 0 16px;">
                        <i class="fa-solid fa-magnifying-glass"></i> Tìm kiếm
                    </button>
                    <a href="${pageContext.request.contextPath}/suat-chieu/view?allDates=1" class="btn btn-outline" style="height: 38px; border-radius: 8px; padding: 0 10px; display: inline-flex; align-items: center; justify-content: center; font-size: 12px; font-weight: 600; white-space: nowrap;" title="Xem toàn bộ tất cả các ngày">
                        Tất cả ngày
                    </a>
                    <a href="${pageContext.request.contextPath}/suat-chieu/view" class="btn btn-outline" style="height: 38px; border-radius: 8px; padding: 0 12px; display: inline-flex; align-items: center; justify-content: center;" title="Quay về mặc định hôm nay">
                        <i class="fa-solid fa-rotate-left"></i>
                    </a>
                </div>
            </div>
        </form>

        <!-- THÔNG BÁO LỖI NGOÀI NẾU CÓ -->
        <c:if test="${not empty errorMessage and openModal == null}">
            <div class="alert-error" style="margin-bottom: 20px;">
                ⚠️ <c:out value="${errorMessage}"/>
            </div>
        </c:if>

        <!-- BẢNG DANH SÁCH LỊCH CHIẾU -->
        <div style="background: #fff; border-radius: 14px; border: 1px solid var(--border-subtle); overflow: hidden; box-shadow: 0 2px 8px rgba(0,0,0,0.02);">
            
            <!-- Tab Header: Danh sách vs Lịch phòng chiếu -->
            <div style="display: flex; align-items: center; justify-content: space-between; padding: 14px 20px; border-bottom: 1px solid var(--border-subtle); background: #fafbfc;">
                <div style="display: flex; gap: 8px;">
                    <button type="button" id="btnTabList" onclick="switchViewMode('list')" class="btn btn-pink btn-sm" style="border-radius: 8px; font-weight: 700; cursor: pointer;">
                        <i class="fa-solid fa-list-ul"></i> Danh sách
                    </button>
                    <button type="button" id="btnTabTimeline" onclick="switchViewMode('timeline')" class="btn btn-outline btn-sm" style="border-radius: 8px; background: #fff; font-weight: 700; cursor: pointer;">
                        <i class="fa-regular fa-calendar-days"></i> Lịch phòng chiếu
                    </button>
                </div>

                <div style="display: flex; border: 1px solid var(--border-subtle); border-radius: 8px; overflow: hidden; background: #fff;">
                    <button type="button" id="btnDateToday" onclick="setDateFilter('today')" class="btn-range" style="border: none; background: var(--pink); color: #fff; padding: 5px 14px; font-size: 11px; font-weight: 700; cursor: pointer;">Ngày</button>
                    <button type="button" id="btnDateWeek" onclick="setDateFilter('week')" class="btn-range" style="border: none; background: transparent; padding: 5px 14px; font-size: 11px; font-weight: 600; color: var(--text-secondary); cursor: pointer;">Tuần</button>
                    <button type="button" id="btnDateMonth" onclick="setDateFilter('month')" class="btn-range" style="border: none; background: transparent; padding: 5px 14px; font-size: 11px; font-weight: 600; color: var(--text-secondary); cursor: pointer;">Tháng</button>
                </div>
            </div>

            <!-- 1. GIAO DIỆN DẠNG BẢNG DANH SÁCH -->
            <div id="viewListContainer">

            <!-- Table -->
            <%
                int pSize = 10;
                try {
                    if (request.getAttribute("pageSize") != null) {
                        pSize = Integer.parseInt(request.getAttribute("pageSize").toString());
                    } else if (request.getParameter("pageSize") != null) {
                        pSize = Integer.parseInt(request.getParameter("pageSize"));
                    }
                } catch (Exception ignored) {}
                if (pSize <= 0) pSize = 10;

                int totalRecs = 0;
                if (request.getAttribute("totalItems") != null) {
                    totalRecs = Integer.parseInt(request.getAttribute("totalItems").toString());
                } else if (request.getAttribute("listSuatChieu") != null) {
                    totalRecs = ((java.util.List<?>) request.getAttribute("listSuatChieu")).size();
                }

                int tPages = (int) Math.ceil((double) totalRecs / pSize);
                if (tPages <= 0) tPages = 1;

                int curPage = 1;
                try {
                    if (request.getAttribute("currentPage") != null) {
                        curPage = Integer.parseInt(request.getAttribute("currentPage").toString());
                    } else if (request.getParameter("page") != null) {
                        curPage = Integer.parseInt(request.getParameter("page"));
                    }
                } catch (Exception ignored) {}
                if (curPage < 1) curPage = 1;
                if (curPage > tPages) curPage = tPages;

                int sliceStart = (curPage - 1) * pSize;
                int sliceEnd = Math.min(sliceStart + pSize, totalRecs);

                int dispFrom = totalRecs > 0 ? (sliceStart + 1) : 0;
                int dispTo = sliceEnd;

                boolean isServerPaged = (request.getAttribute("totalItems") != null && totalRecs > 0 
                        && request.getAttribute("listSuatChieu") != null 
                        && ((java.util.List<?>) request.getAttribute("listSuatChieu")).size() <= pSize);

                pageContext.setAttribute("pageSize", pSize);
                pageContext.setAttribute("totalRecords", totalRecs);
                pageContext.setAttribute("totalPages", tPages);
                pageContext.setAttribute("currentPage", curPage);
                pageContext.setAttribute("sliceStart", sliceStart);
                pageContext.setAttribute("sliceEnd", sliceEnd);
                pageContext.setAttribute("dispFrom", dispFrom);
                pageContext.setAttribute("dispTo", dispTo);
                pageContext.setAttribute("isServerPaged", isServerPaged);
            %>

            <%
                java.util.List<entity.SuatChieu> rawAll = (java.util.List<entity.SuatChieu>) request.getAttribute("allSuatChieu");
                if (rawAll == null) rawAll = java.util.Collections.emptyList();
                java.util.Map<String, java.util.List<entity.SuatChieu>> groupedMap = new java.util.LinkedHashMap<>();
                for (entity.SuatChieu item : rawAll) {
                    if (item == null || item.getPhim() == null) continue;
                    String gKey = item.getPhim().getMaPhim() + "_" + String.valueOf(item.getNgayChieu());
                    groupedMap.computeIfAbsent(gKey, k -> new java.util.ArrayList<>()).add(item);
                }
                java.util.List<java.util.List<entity.SuatChieu>> groupedRows = new java.util.ArrayList<>(groupedMap.values());
                int gTotal = groupedRows.size();
                int gPages = (int) Math.ceil((double) gTotal / pSize);
                if (gPages <= 0) gPages = 1;
                if (curPage > gPages) curPage = gPages;
                int gFrom = (curPage - 1) * pSize;
                int gTo = Math.min(gFrom + pSize, gTotal);
                java.util.List<java.util.List<entity.SuatChieu>> pagedGroups = (gTotal > 0 && gFrom < gTotal)
                        ? groupedRows.subList(gFrom, gTo)
                        : java.util.Collections.emptyList();

                pageContext.setAttribute("pagedGroups", pagedGroups);
                pageContext.setAttribute("totalRecords", gTotal);
                pageContext.setAttribute("totalPages", gPages);
                pageContext.setAttribute("currentPage", curPage);
                pageContext.setAttribute("dispFrom", gTotal > 0 ? (gFrom + 1) : 0);
                pageContext.setAttribute("dispTo", gTo);
            %>
            <table class="data-table" style="width: 100%; margin: 0;">
                <thead>
                <tr style="background: #f8fafc; border-bottom: 1px solid var(--border-subtle);">
                    <th style="width: 46px; text-align: center;">#</th>
                    <th style="width: 260px;">Phim</th>
                    <th style="width: 115px;">Ngày chiếu</th>
                    <th>Các phòng &amp; Khung giờ chiếu</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${pagedGroups}" var="grp" varStatus="loop">
                    <c:set var="firstSc" value="${grp[0]}"/>
                    <tr>
                        <td style="text-align: center; color: var(--text-muted); font-weight: 600;">${(currentPage - 1) * pageSize + loop.count}</td>
                        <td>
                            <div class="movie-cell">
                                <c:choose>
                                    <c:when test="${not empty firstSc.phim.poster && (firstSc.phim.poster.startsWith('http://') or firstSc.phim.poster.startsWith('https://'))}">
                                        <img src="<c:out value='${firstSc.phim.poster}'/>" class="movie-thumb" alt="Poster" onerror="this.style.display='none'; this.nextElementSibling.style.display='flex';">
                                        <div class="movie-thumb" style="display: none; align-items: center; justify-content: center; font-size: 10px; color: #94a3b8;">FILM</div>
                                    </c:when>
                                    <c:when test="${not empty firstSc.phim.poster}">
                                        <img src="${pageContext.request.contextPath}/assets/images/<c:out value='${firstSc.phim.poster}'/>" class="movie-thumb" alt="Poster" onerror="this.style.display='none'; this.nextElementSibling.style.display='flex';">
                                        <div class="movie-thumb" style="display: none; align-items: center; justify-content: center; font-size: 10px; color: #94a3b8;">FILM</div>
                                    </c:when>
                                    <c:otherwise>
                                        <div class="movie-thumb" style="display: flex; align-items: center; justify-content: center; font-size: 10px; color: #94a3b8;">FILM</div>
                                    </c:otherwise>
                                </c:choose>
                                <div>
                                    <strong style="color: var(--text-primary); font-size: 13.5px;"><c:out value="${firstSc.phim.tenPhim}"/></strong>
                                    <div style="font-size: 11px; color: var(--text-muted);">
                                        ${firstSc.phim.doTuoi != null ? firstSc.phim.doTuoi : 'P'} &bull; ${firstSc.phim.thoiLuong} phút &bull; ${grp.size()} suất
                                    </div>
                                </div>
                            </div>
                        </td>
                        <td style="font-weight: 600; color: #334155;">${firstSc.ngayChieu}</td>
                        <td>
                            <%
                                java.util.List<entity.SuatChieu> curGrp = (java.util.List<entity.SuatChieu>) pageContext.getAttribute("grp");
                                java.util.Map<String, java.util.List<entity.SuatChieu>> byRoomMap = new java.util.LinkedHashMap<>();
                                if (curGrp != null) {
                                    for (entity.SuatChieu itemSc : curGrp) {
                                        String rName = itemSc.getPhongChieu() != null ? itemSc.getPhongChieu().getTenPhong() : "Phòng";
                                        byRoomMap.computeIfAbsent(rName, k -> new java.util.ArrayList<>()).add(itemSc);
                                    }
                                }
                                pageContext.setAttribute("byRoomMap", byRoomMap);
                            %>
                            <c:forEach items="${byRoomMap}" var="roomEntry">
                                <div class="room-schedule-group">
                                    <div class="room-group-label">
                                        <i class="fa-solid fa-door-open" style="color:#0284c7;"></i>
                                        <span><c:out value="${roomEntry.key}"/></span>
                                        <span style="font-size:10.5px; color:#64748b; font-weight:500;">(${roomEntry.value.size()} suất)</span>
                                        <c:if test="${roomEntry.value.size() > 4}">
                                            <button type="button" onclick="toggleExtraRoomSlots(this)" data-extra="${roomEntry.value.size() - 4}"
                                                    style="border:1px solid #bae6fd; background:#f0f9ff; color:#0284c7; font-size:10.5px; font-weight:700; padding:1px 8px; border-radius:99px; cursor:pointer; margin-left:4px;">
                                                Xem thêm (+${roomEntry.value.size() - 4} suất)
                                            </button>
                                        </c:if>
                                    </div>
                                    <div class="showtime-cards-grid">
                                        <c:forEach items="${roomEntry.value}" var="sc" varStatus="stSlot">
                                            <div class="showtime-card-2tier ${sc.trangThai == 'Đã hủy' ? 'cancelled' : ''} ${stSlot.index >= 4 ? 'extra-slot-item' : ''}" style="${stSlot.index >= 4 ? 'display:none;' : ''}">
                                                <div class="sc-card-top">
                                                    <span class="sc-card-time">
                                                        ${sc.gioBatDau != null && sc.gioBatDau.toString().length() >= 5 ? sc.gioBatDau.toString().substring(0, 5) : sc.gioBatDau}
                                                        &rarr;
                                                        ${sc.gioKetThuc != null && sc.gioKetThuc.toString().length() >= 5 ? sc.gioKetThuc.toString().substring(0, 5) : sc.gioKetThuc}
                                                    </span>
                                                    <c:choose>
                                                        <c:when test="${sc.trangThai == 'Đang mở bán'}"><span class="status-dot-badge st-active" style="font-size:10px; padding:2px 6px;"><span class="status-dot"></span>Mở bán</span></c:when>
                                                        <c:when test="${sc.trangThai == 'Sắp diễn ra'}"><span class="status-dot-badge st-upcoming" style="font-size:10px; padding:2px 6px;"><span class="status-dot"></span>Sắp chiếu</span></c:when>
                                                        <c:when test="${sc.trangThai == 'Đã hủy'}"><span class="status-dot-badge st-cancelled" style="font-size:10px; padding:2px 6px;"><span class="status-dot"></span>Đã hủy</span></c:when>
                                                        <c:otherwise><span class="status-dot-badge st-closed" style="font-size:10px; padding:2px 6px;">${sc.trangThai}</span></c:otherwise>
                                                    </c:choose>
                                                </div>
                                                <div class="sc-card-bottom">
                                                    <div class="sc-card-meta">
                                                        <strong style="color:#0284c7;">${sc.maSuatFormatted}</strong>
                                                        <c:choose>
                                                            <c:when test="${sc.dinhDang == '3D'}"><span class="format-badge format-3d" style="font-size:9.5px; padding:1px 5px;">3D</span></c:when>
                                                            <c:when test="${sc.dinhDang == 'IMAX'}"><span class="format-badge format-imax" style="font-size:9.5px; padding:1px 5px;">IMAX</span></c:when>
                                                            <c:otherwise><span class="format-badge format-2d" style="font-size:9.5px; padding:1px 5px;">2D</span></c:otherwise>
                                                        </c:choose>
                                                        <span style="color:#059669; font-weight:700;">
                                                            <fmt:formatNumber value="${sc.giaVeCoBan != null ? sc.giaVeCoBan : 50000}" type="currency" currencySymbol="đ" maxFractionDigits="0"/>
                                                        </span>
                                                        <c:set var="bookedCnt" value="${bookedCountMap[sc.maSuat] != null ? bookedCountMap[sc.maSuat] : 0}"/>
                                                        <c:if test="${bookedCnt > 0}">
                                                            <span style="font-size:10px; background:#fef3c7; color:#b45309; padding:1px 5px; border-radius:4px; font-weight:700;" title="Suất đã bán ${bookedCnt} vé — Khóa chỉnh sửa">🔒 ${bookedCnt} vé</span>
                                                        </c:if>
                                                    </div>
                                                    <span style="display:inline-flex; gap:3px;">
                                                        <c:choose>
                                                            <c:when test="${bookedCnt > 0}">
                                                                <span class="btn-action-icon" style="width:22px; height:22px; font-size:10px; background:#f1f5f9; color:#94a3b8; border-color:#e2e8f0; cursor:not-allowed;"
                                                                      title="Suất đã có ${bookedCnt} vé bán — Không thể chỉnh sửa lịch chiếu">
                                                                    <i class="fa-solid fa-lock"></i>
                                                                </span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <a href="${pageContext.request.contextPath}/suat-chieu/view-update?id=${sc.maSuat}"
                                                                   class="btn-action-icon btn-edit" style="width:22px; height:22px; font-size:10.5px;" title="Sửa suất"
                                                                   data-id="${sc.maSuat}"
                                                                   data-code="${sc.maSuatFormatted}"
                                                                   data-phim="${sc.phim.maPhim}"
                                                                   data-phong="${sc.phongChieu.maPhong}"
                                                                   data-dinhdang="${sc.dinhDang}"
                                                                   data-ngay="${sc.ngayChieu}"
                                                                   data-gio="${sc.gioBatDau}"
                                                                   data-gia="${sc.giaVeCoBan}"
                                                                   data-trangthai="${sc.trangThai}"
                                                                   onclick="event.preventDefault(); openEditSuatChieuFromBtn(this)">
                                                                    <i class="fa-solid fa-pen"></i>
                                                                </a>
                                                            </c:otherwise>
                                                        </c:choose>
                                                        <c:if test="${sc.trangThai != 'Đã hủy'}">
                                                            <c:choose>
                                                                <c:when test="${bookedCnt > 0}">
                                                                    <span class="btn-action-icon" style="width:22px; height:22px; font-size:10.5px; background:#f1f5f9; color:#94a3b8; border-color:#e2e8f0; cursor:not-allowed;"
                                                                          title="Suất đã có ${bookedCnt} vé bán — Không thể hủy suất chiếu">
                                                                        <i class="fa-solid fa-ban"></i>
                                                                    </span>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <button type="button" class="btn-action-icon btn-cancel" style="width:22px; height:22px; font-size:10.5px;" title="Hủy suất"
                                                                            data-id="${sc.maSuat}"
                                                                            data-code="${sc.maSuatFormatted}"
                                                                            data-tenphim="<c:out value='${sc.phim.tenPhim}'/>"
                                                                            onclick="openCancelModalFromBtn(this)">
                                                                        <i class="fa-solid fa-ban"></i>
                                                                    </button>
                                                                </c:otherwise>
                                                            </c:choose>
                                                        </c:if>
                                                        <a href="${pageContext.request.contextPath}/suat-chieu/detail?id=${sc.maSuat}"
                                                           class="btn-action-icon btn-view" style="width:22px; height:22px; font-size:10.5px;" title="Chi tiết"
                                                           data-id="${sc.maSuat}"
                                                           data-code="${sc.maSuatFormatted}"
                                                           data-phim="<c:out value='${sc.phim.tenPhim}'/>"
                                                           data-phong="<c:out value='${sc.phongChieu.tenPhong}'/>"
                                                           data-dinhdang="${sc.dinhDang}"
                                                           data-ngay="${sc.ngayChieu}"
                                                           data-gio="${sc.gioBatDau} - ${sc.gioKetThuc}"
                                                           data-thoiluong="${sc.phim.thoiLuong} phút"
                                                           data-gia="<fmt:formatNumber value='${sc.giaVeCoBan}' type='currency' currencySymbol='đ' maxFractionDigits='0'/>"
                                                           data-trangthai="${sc.trangThai}"
                                                           data-lydo="<c:out value='${sc.lyDoHuy}'/>"
                                                           onclick="event.preventDefault(); openDetailSuatChieuFromBtn(this)">
                                                            <i class="fa-regular fa-eye"></i>
                                                        </a>
                                                    </span>
                                                </div>
                                            </div>
                                        </c:forEach>
                                    </div>
                                </div>
                            </c:forEach>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty pagedGroups}">
                    <tr>
                        <td colspan="4" style="text-align: center; padding: 48px; color: var(--text-muted);">
                            <div style="font-size: 36px; margin-bottom: 8px;">🎬</div>
                            <div>Không tìm thấy suất chiếu nào phù hợp.</div>
                        </td>
                    </tr>
                </c:if>
                </tbody>
            </table>

            <!-- Phân trang (Pagination) -->
            <div class="table-pagination-footer">
                <div class="pagination-info">
                    Hiển thị <strong>${dispFrom}</strong> - <strong>${dispTo}</strong> trong tổng số <strong>${totalRecords}</strong> suất chiếu
                </div>

                <div style="display: flex; align-items: center; gap: 14px; flex-wrap: wrap;">
                    <div style="display: flex; align-items: center; gap: 6px;">
                        <span style="font-size: 12px; color: var(--text-muted); font-weight: 500;">Hiển thị:</span>
                        <select class="page-size-select" onchange="changePageSize(this.value)">
                            <option value="10" ${pageSize == 10 ? 'selected' : ''}>10 / trang</option>
                            <option value="20" ${pageSize == 20 ? 'selected' : ''}>20 / trang</option>
                            <option value="50" ${pageSize == 50 ? 'selected' : ''}>50 / trang</option>
                        </select>
                    </div>

                    <c:url var="basePageUrl" value="/suat-chieu/view">
                        <c:if test="${not empty filterMaPhim}"><c:param name="maPhim" value="${filterMaPhim}"/></c:if>
                        <c:if test="${not empty filterMaPhong}"><c:param name="maPhong" value="${filterMaPhong}"/></c:if>
                        <c:if test="${not empty filterDinhDang}"><c:param name="dinhDang" value="${filterDinhDang}"/></c:if>
                        <c:if test="${not empty filterTrangThai}"><c:param name="trangThai" value="${filterTrangThai}"/></c:if>
                        <c:if test="${not empty filterTuNgay}"><c:param name="tuNgay" value="${filterTuNgay}"/></c:if>
                        <c:if test="${not empty filterDenNgay}"><c:param name="denNgay" value="${filterDenNgay}"/></c:if>
                        <c:if test="${not empty filterKeyword}"><c:param name="keyword" value="${filterKeyword}"/></c:if>
                        <c:if test="${pageSize != 10}"><c:param name="pageSize" value="${pageSize}"/></c:if>
                    </c:url>

                    <div class="pagination-wrapper">
                        <!-- Nút Trang đầu « -->
                        <c:choose>
                            <c:when test="${currentPage > 1}">
                                <a href="${basePageUrl}${basePageUrl.contains('?') ? '&' : '?'}page=1"
                                   onclick="event.preventDefault(); changePage(1);"
                                   class="page-nav-btn" title="Trang đầu">
                                    <i class="fa-solid fa-angles-left"></i>
                                </a>
                                <a href="${basePageUrl}${basePageUrl.contains('?') ? '&' : '?'}page=${currentPage - 1}"
                                   onclick="event.preventDefault(); changePage(${currentPage - 1});"
                                   class="page-nav-btn" title="Trang trước">
                                    <i class="fa-solid fa-angle-left"></i>
                                </a>
                            </c:when>
                            <c:otherwise>
                                <span class="page-nav-btn disabled" title="Trang đầu"><i class="fa-solid fa-angles-left"></i></span>
                                <span class="page-nav-btn disabled" title="Trang trước"><i class="fa-solid fa-angle-left"></i></span>
                            </c:otherwise>
                        </c:choose>

                        <!-- Danh sách các nút số trang 1, 2, ... -->
                        <c:choose>
                            <c:when test="${totalPages <= 7}">
                                <c:forEach var="p" begin="1" end="${totalPages}">
                                    <a href="${basePageUrl}${basePageUrl.contains('?') ? '&' : '?'}page=${p}"
                                       onclick="event.preventDefault(); changePage(${p});"
                                       class="page-chip ${p == currentPage ? 'active' : ''}">${p}</a>
                                </c:forEach>
                            </c:when>
                            <c:otherwise>
                                <a href="${basePageUrl}${basePageUrl.contains('?') ? '&' : '?'}page=1"
                                   onclick="event.preventDefault(); changePage(1);"
                                   class="page-chip ${1 == currentPage ? 'active' : ''}">1</a>

                                <c:if test="${currentPage > 4}">
                                    <span class="page-dots">...</span>
                                </c:if>

                                <c:set var="startPage" value="${currentPage - 1 > 2 ? currentPage - 1 : 2}"/>
                                <c:set var="endPage" value="${currentPage + 1 < totalPages - 1 ? currentPage + 1 : totalPages - 1}"/>
                                <c:if test="${startPage <= endPage}">
                                    <c:forEach var="p" begin="${startPage}" end="${endPage}">
                                        <a href="${basePageUrl}${basePageUrl.contains('?') ? '&' : '?'}page=${p}"
                                           onclick="event.preventDefault(); changePage(${p});"
                                           class="page-chip ${p == currentPage ? 'active' : ''}">${p}</a>
                                    </c:forEach>
                                </c:if>

                                <c:if test="${currentPage < totalPages - 3}">
                                    <span class="page-dots">...</span>
                                </c:if>

                                <a href="${basePageUrl}${basePageUrl.contains('?') ? '&' : '?'}page=${totalPages}"
                                   onclick="event.preventDefault(); changePage(${totalPages});"
                                   class="page-chip ${totalPages == currentPage ? 'active' : ''}">${totalPages}</a>
                            </c:otherwise>
                        </c:choose>

                        <!-- Nút Trang kế tiếp & Trang cuối » -->
                        <c:choose>
                            <c:when test="${currentPage < totalPages}">
                                <a href="${basePageUrl}${basePageUrl.contains('?') ? '&' : '?'}page=${currentPage + 1}"
                                   onclick="event.preventDefault(); changePage(${currentPage + 1});"
                                   class="page-nav-btn" title="Trang kế tiếp">
                                    <i class="fa-solid fa-angle-right"></i>
                                </a>
                                <a href="${basePageUrl}${basePageUrl.contains('?') ? '&' : '?'}page=${totalPages}"
                                   onclick="event.preventDefault(); changePage(${totalPages});"
                                   class="page-nav-btn" title="Trang cuối">
                                    <i class="fa-solid fa-angles-right"></i>
                                </a>
                            </c:when>
                            <c:otherwise>
                                <span class="page-nav-btn disabled" title="Trang kế tiếp"><i class="fa-solid fa-angle-right"></i></span>
                                <span class="page-nav-btn disabled" title="Trang cuối"><i class="fa-solid fa-angles-right"></i></span>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>
            </div> <!-- /#viewListContainer -->

            <!-- 2. GIAO DIỆN DẠNG LỊCH PHÒNG CHIẾU (TIMELINE THEO PHÒNG) -->
            <div id="viewTimelineContainer" class="timeline-container" style="display: none;">
                <c:choose>
                    <c:when test="${empty listPhong}">
                        <div style="text-align: center; padding: 40px; color: #94a3b8;">
                            <i class="fa-solid fa-door-closed" style="font-size: 32px; margin-bottom: 8px; display: block;"></i>
                            Chưa có dữ liệu phòng chiếu trong hệ thống.
                        </div>
                    </c:when>
                    <c:otherwise>
                        <c:forEach items="${listPhong}" var="pc">
                            <div class="timeline-room-card">
                                <div class="timeline-room-header">
                                    <div style="display: flex; align-items: center; gap: 12px;">
                                        <div class="timeline-room-icon">
                                            <i class="fa-solid fa-door-open"></i>
                                        </div>
                                        <div>
                                            <h4 style="margin: 0; font-size: 14.5px; font-weight: 700; color: #0f172a;">
                                                ${pc.tenPhong}
                                            </h4>
                                            <div style="display: flex; gap: 8px; align-items: center; margin-top: 3px;">
                                                <span style="font-size: 12px; color: #64748b;">
                                                    <i class="fa-solid fa-chair" style="color: #94a3b8;"></i> ${pc.sucChua} ghế
                                                </span>
                                                <span class="format-badge ${pc.loaiPhong == 'IMAX' ? 'format-imax' : (pc.loaiPhong == '3D' ? 'format-3d' : 'format-2d')}" style="font-size: 10.5px; padding: 2px 7px;">
                                                    ${pc.loaiPhong}
                                                </span>
                                            </div>
                                        </div>
                                    </div>

                                    <div>
                                        <button type="button" class="btn btn-outline btn-sm" onclick="openAddSuatChieuForRoom('${pc.maPhong}', '${pc.loaiPhong}')" style="font-size: 12px; border-radius: 8px; font-weight: 600;">
                                            <i class="fa-solid fa-plus" style="margin-right: 4px; color: var(--pink);"></i> Thêm suất chiếu
                                        </button>
                                    </div>
                                </div>

                                <!-- Danh sách suất chiếu theo phòng -->
                                <div class="timeline-slots-track">
                                    <c:set var="countInRoom" value="0" />
                                    <c:forEach items="${allSuatChieu != null ? allSuatChieu : listSuatChieu}" var="sc">
                                        <c:if test="${sc.phongChieu.maPhong == pc.maPhong}">
                                            <c:set var="countInRoom" value="${countInRoom + 1}" />
                                            <div class="timeline-slot-card">
                                                <div class="slot-time-badge">
                                                    <i class="fa-regular fa-clock"></i>
                                                    <strong>${sc.gioBatDau.toString().length() > 5 ? sc.gioBatDau.toString().substring(0, 5) : sc.gioBatDau}</strong>
                                                    <span> - </span>
                                                    <span>${sc.gioKetThuc.toString().length() > 5 ? sc.gioKetThuc.toString().substring(0, 5) : sc.gioKetThuc}</span>
                                                </div>

                                                <div class="slot-movie-title" title="${sc.phim.tenPhim}">
                                                    ${sc.phim.tenPhim}
                                                </div>

                                                <div class="slot-meta">
                                                    <span class="format-badge ${sc.dinhDang == 'IMAX' ? 'format-imax' : (sc.dinhDang == '3D' ? 'format-3d' : 'format-2d')}" style="font-size: 10px; padding: 2px 6px;">
                                                        ${sc.dinhDang}
                                                    </span>
                                                    <span style="font-size: 11.5px; color: #64748b; font-weight: 500;">
                                                        <i class="fa-regular fa-calendar" style="margin-right: 3px;"></i>${sc.ngayChieu}
                                                    </span>
                                                </div>

                                                <div class="slot-footer">
                                                    <span class="status-dot-badge ${sc.trangThai == 'Đang mở bán' ? 'status-active' : (sc.trangThai == 'Đã hủy' ? 'status-cancelled' : 'status-upcoming')}" style="font-size: 10.5px; padding: 2px 7px;">
                                                        ${sc.trangThai}
                                                    </span>

                                                    <div style="display: flex; gap: 4px;">
                                                        <button type="button" class="action-btn action-view" title="Xem chi tiết"
                                                                data-code="${sc.maSuatFormatted}"
                                                                data-phim="${sc.phim.tenPhim} (${sc.phim.thoiLuong} phút)"
                                                                data-phong="${sc.phongChieu.tenPhong} (${sc.phongChieu.sucChua} ghế)"
                                                                data-dinhdang="${sc.dinhDang}"
                                                                data-ngay="${sc.ngayChieu}"
                                                                data-gio="${sc.gioBatDau} - ${sc.gioKetThuc}"
                                                                data-gia="${sc.giaVeCoBan}"
                                                                data-trangthai="${sc.trangThai}"
                                                                data-lydo="${sc.lyDoHuy}"
                                                                onclick="openDetailSuatChieuFromBtn(this)">
                                                            <i class="fa-regular fa-eye"></i>
                                                        </button>
                                                        <c:set var="tlBookedCnt" value="${bookedCountMap[sc.maSuat] != null ? bookedCountMap[sc.maSuat] : 0}"/>
                                                        <c:choose>
                                                            <c:when test="${tlBookedCnt > 0}">
                                                                <span class="action-btn" style="background:#f1f5f9; color:#94a3b8; border-color:#e2e8f0; cursor:not-allowed;" title="Suất đã có ${tlBookedCnt} vé bán — Không thể chỉnh sửa">
                                                                    <i class="fa-solid fa-lock"></i>
                                                                </span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <button type="button" class="action-btn action-edit" title="Chỉnh sửa"
                                                                        data-id="${sc.maSuat}"
                                                                        data-code="${sc.maSuatFormatted}"
                                                                        data-phim="${sc.phim.maPhim}"
                                                                        data-phong="${sc.phongChieu.maPhong}"
                                                                        data-dinhdang="${sc.dinhDang}"
                                                                        data-ngay="${sc.ngayChieu}"
                                                                        data-gio="${sc.gioBatDau}"
                                                                        data-gia="${sc.giaVeCoBan}"
                                                                        data-trangthai="${sc.trangThai}"
                                                                        onclick="openEditSuatChieuFromBtn(this)">
                                                                    <i class="fa-solid fa-pen"></i>
                                                                </button>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </div>
                                                </div>
                                            </div>
                                        </c:if>
                                    </c:forEach>

                                    <c:if test="${countInRoom == 0}">
                                        <div class="timeline-empty-room">
                                            <i class="fa-regular fa-calendar-xmark" style="margin-right: 6px; font-size: 14px;"></i>
                                            Chưa có suất chiếu nào cho phòng này trong khoảng thời gian đã chọn.
                                        </div>
                                    </c:if>
                                </div>
                            </div>
                        </c:forEach>
                    </c:otherwise>
                </c:choose>
            </div> <!-- /#viewTimelineContainer -->
        </div>
    </div>
</div>

<!-- ================= MODAL 1: THÊM SUẤT CHIẾU HÀNG LOẠT (CÁCH B) ================= -->
<div class="modal-backdrop ${openModal == 'add' ? 'open' : ''}" id="addSuatChieuModal">
    <div class="modal-box modal-lg" style="max-width: 820px;">
        <div class="modal-header">
            <h3>Tạo Lịch Chiếu Hàng Loạt</h3>
            <button type="button" class="modal-close" onclick="closeModal('addSuatChieuModal')">&times;</button>
        </div>

        <c:if test="${openModal == 'add' and not empty errorMessage}">
            <div class="alert-error" id="addSuatChieuError" style="margin-bottom: 14px;"><c:out value="${errorMessage}"/></div>
        </c:if>

        <form action="${pageContext.request.contextPath}/suat-chieu/add" method="POST" onsubmit="return validateBatchAddForm(this);">
            <input type="hidden" id="addGioBatDauList" name="gioBatDauList" value="${rawGioBatDau}">
            <input type="hidden" id="addGioKetThucDisplay">

            <!-- BƯỚC 1: THÔNG TIN CHUNG -->
            <div class="batch-step-box">
                <div class="batch-step-title">
                    <span><i class="fa-solid fa-film" style="color:#ec4899;"></i> Bước 1: Chọn Phim, Định dạng &amp; Ngày chiếu</span>
                    <a href="${pageContext.request.contextPath}/phim/view" target="_blank" style="font-size:11.5px; color:#0284c7; font-weight:700; text-decoration:none;">
                        <i class="fa-solid fa-plus"></i> Thêm nhanh phim
                    </a>
                </div>
                <div style="display:grid; grid-template-columns: 2fr 1fr; gap:10px; margin-bottom:10px;">
                    <div class="form-group" style="margin:0;">
                        <label>Bộ Phim <span class="required-star">*</span></label>
                        <select id="addMaPhim" name="maPhim" class="form-control select2-modal-add" required onchange="onBatchMovieChange();">
                            <option value="">-- Chọn phim đang chiếu --</option>
                            <c:forEach items="${listPhimDangChieu}" var="p">
                                <option value="${p.maPhim}" data-duration="${p.thoiLuong}" data-formats="${p.tenDinhDangsStr}" ${p.maPhim == rawMaPhim ? 'selected' : ''}>
                                    ${p.tenPhim} (${p.thoiLuong} phút)
                                </option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="form-group" style="margin:0;">
                        <label>Định dạng chiếu <span class="required-star">*</span></label>
                        <select id="addDinhDang" name="dinhDang" class="form-control" required onchange="onBatchFormatChange();">
                            <c:forEach items="${listDinhDang}" var="dd">
                                <option value="${dd.tenDinhDang}" data-phuthu="${dd.phuThu != null ? dd.phuThu : 0}" ${formSc.dinhDang == dd.tenDinhDang ? 'selected' : ''}>${dd.tenDinhDang}</option>
                            </c:forEach>
                            <c:if test="${empty listDinhDang}">
                                <option value="2D" ${formSc.dinhDang == '2D' ? 'selected' : ''}>2D</option>
                                <option value="3D" ${formSc.dinhDang == '3D' ? 'selected' : ''}>3D</option>
                                <option value="IMAX" ${formSc.dinhDang == 'IMAX' ? 'selected' : ''}>IMAX</option>
                            </c:if>
                        </select>
                    </div>
                </div>
                <div style="display:grid; grid-template-columns: 1fr 1fr 0.8fr 1.2fr; gap:10px;">
                    <div class="form-group" style="margin:0;">
                        <label>Ngày chiếu <span class="required-star">*</span></label>
                        <input type="date" id="addNgayChieu" name="ngayChieu" class="form-control" min="<%= java.time.LocalDate.now() %>" value="${not empty rawNgayChieu ? rawNgayChieu : todayStr}" required onchange="fetchBookedSlotsForDate();">
                    </div>
                    <div class="form-group" style="margin:0;">
                        <label>Giá vé cơ bản (VNĐ) <span class="required-star">*</span></label>
                        <input type="number" id="addGiaVeCoBan" name="giaVeCoBan" class="form-control" value="${formSc.giaVeCoBan != null ? formSc.giaVeCoBan.longValue() : '50000'}" step="1000" min="1000" required>
                    </div>
                    <div class="form-group" style="margin:0;">
                        <label>Dọn phòng (phút)</label>
                        <input type="number" id="addThoiGianDonDep" name="thoiGianDonDep" class="form-control" value="${rawThoiGianDonDep != null ? rawThoiGianDonDep : '15'}" min="0" max="60" oninput="calculateEndTime('add'); renderBatchTimeTags();" onchange="calculateEndTime('add'); renderBatchTimeTags();">
                    </div>
                    <div class="form-group" style="margin:0;">
                        <label>Thời lượng / suất</label>
                        <div id="batchDurationPill" class="form-control" style="background:#fff; color:#0369a1; font-weight:700; font-size:12px; display:flex; align-items:center; gap:5px; border-color:#bae6fd;">
                            <i class="fa-regular fa-clock"></i> <span id="batchDurationText">--</span>
                        </div>
                    </div>
                </div>
            </div>

            <!-- BƯỚC 2: CHỌN PHÒNG CHIẾU & XEM LỊCH ĐÃ CÓ CỦA PHÒNG -->
            <div class="batch-step-box">
                <div class="batch-step-title">
                    <span><i class="fa-solid fa-door-open" style="color:#0284c7;"></i> Bước 2: Chọn Phòng chiếu tương thích (xem được lịch đã có trong ngày) <span class="required-star">*</span></span>
                    <div style="display:flex; gap:10px; align-items:center;">
                        <button type="button" onclick="toggleAllCompatibleRooms()" style="border:none; background:#e0f2fe; color:#0369a1; font-size:11.5px; font-weight:700; padding:4px 10px; border-radius:6px; cursor:pointer;">
                            Chọn / Bỏ tất cả
                        </button>
                        <a href="${pageContext.request.contextPath}/phong-chieu/view" target="_blank" style="font-size:11.5px; color:#0284c7; font-weight:700; text-decoration:none;">
                            <i class="fa-solid fa-plus"></i> Thêm nhanh phòng
                        </a>
                    </div>
                </div>
                <div class="room-check-grid" id="batchRoomGrid" style="grid-template-columns: repeat(auto-fill, minmax(230px, 1fr)); max-height: 185px; background:#fff;">
                    <c:forEach items="${listPhong}" var="pc">
                        <c:set var="pFormats" value="${not empty mapPhongDinhDang[pc.maPhong] ? mapPhongDinhDang[pc.maPhong] : pc.loaiPhong}"/>
                        <label class="room-check-item" data-formats="${pFormats}" data-room-id="${pc.maPhong}" style="align-items:flex-start;">
                            <input type="checkbox" name="maPhong" value="${pc.maPhong}" ${pc.maPhong == rawMaPhong ? 'checked' : ''} onchange="renderBatchTimeTags();" style="margin-top:3px;">
                            <span style="flex:1;">
                                <strong>${pc.tenPhong}</strong>
                                <span style="display:block; font-size:11px; font-weight:500; color:#64748b;">${pc.sucChua} ghế &bull; ${pFormats}</span>
                                <span class="room-booked-hint" id="roomBookedHint_${pc.maPhong}">Đang tải lịch phòng...</span>
                            </span>
                        </label>
                    </c:forEach>
                </div>
            </div>

            <!-- BƯỚC 3: XẾP KHUNG GIỜ CHIẾU -->
            <div class="batch-step-box" style="margin-bottom:10px;">
                <div class="batch-step-title">
                    <span><i class="fa-regular fa-clock" style="color:#10b981;"></i> Bước 3: Xếp khung giờ chiếu <span class="required-star">*</span></span>
                    <button type="button" onclick="clearBatchTimeSlots()" style="border:none; background:#fee2e2; color:#b91c1c; font-size:11px; font-weight:700; padding:3px 9px; border-radius:6px; cursor:pointer;">
                        Xóa hết giờ
                    </button>
                </div>
                <div style="display:flex; gap:8px; align-items:center; flex-wrap:wrap;">
                    <span style="font-size:12px; font-weight:600; color:#475569;">Giờ bắt đầu:</span>
                    <input type="time" id="addGioBatDau" class="form-control" style="max-width:135px; background:#fff;" value="${not empty rawGioBatDau ? rawGioBatDau : '09:00'}" onchange="calculateEndTime('add'); updateCustomPreview();">
                    <button type="button" class="btn btn-outline" style="height:38px; padding:0 12px; font-weight:700; background:#fff;" onclick="addCustomTimeSlot()">
                        <i class="fa-solid fa-plus"></i> Thêm giờ này
                    </button>
                    <span id="customSlotPreview" style="font-size:12px; color:#475569; font-weight:600;"></span>
                </div>
                <div class="time-tag-list" id="selectedTimeTags" style="margin-top:12px; gap:8px;"></div>
            </div>

            <div id="batchSummaryBanner" style="background:#f0f9ff; border:1px solid #bae6fd; color:#0369a1; padding:10px 14px; border-radius:8px; font-size:12.5px; font-weight:600;">
                Chọn phòng chiếu và khung giờ để xem tổng số suất sẽ tạo.
            </div>

            <div class="modal-footer" style="margin-top: 16px;">
                <button type="button" class="btn btn-ghost" onclick="closeModal('addSuatChieuModal')">Hủy</button>
                <button type="submit" class="btn btn-pink"><i class="fa-solid fa-layer-group"></i> Tạo lịch chiếu hàng loạt</button>
            </div>
        </form>
    </div>
</div>

<!-- ================= MODAL 2: CẬP NHẬT SUẤT CHIẾU ================= -->
<div class="modal-backdrop ${openModal == 'update' ? 'open' : ''}" id="editSuatChieuModal">
    <div class="modal-box modal-lg" style="max-width: 720px;">
        <div class="modal-header">
            <h3>Cập Nhật Suất Chiếu</h3>
            <button type="button" class="modal-close" onclick="closeModal('editSuatChieuModal')">&times;</button>
        </div>

        <c:if test="${openModal == 'update' and not empty errorMessage}">
            <div class="alert-error" id="editSuatChieuError" style="margin-bottom: 14px;"><c:out value="${errorMessage}"/></div>
        </c:if>

        <form action="${pageContext.request.contextPath}/suat-chieu/update" method="POST" onsubmit="return lockSubmitBtn(this);">
            <input type="hidden" id="editMaSuat" name="maSuat" value="${scUpdate != null ? scUpdate.maSuat : formSc.maSuat}">

            <div class="batch-step-box">
                <div class="batch-step-title">
                    <span><i class="fa-solid fa-film" style="color:#ec4899;"></i> Thông tin Phim &amp; Phòng chiếu</span>
                    <div style="display:flex; gap:8px; align-items:center;">
                        <input type="text" id="editMaSuatCode" readonly value="${scUpdate != null ? scUpdate.maSuatFormatted : formSc.maSuatFormatted}" style="width:76px; text-align:center; border:1px solid #bae6fd; border-radius:6px; background:#e0f2fe; font-weight:800; color:#0284c7; font-size:12px; padding:3px 6px;">
                        <input type="text" id="editTrangThai" readonly value="${scUpdate != null ? scUpdate.trangThai : (formSc != null ? formSc.trangThai : 'Tự động tính')}" style="width:115px; text-align:center; border:1px solid #e2e8f0; border-radius:6px; background:#fff; font-weight:700; color:#475569; font-size:11.5px; padding:3px 6px;">
                    </div>
                </div>

                <div style="display:grid; grid-template-columns: 2fr 1fr; gap:10px; margin-bottom:10px;">
                    <div class="form-group" style="margin:0;">
                        <label>Bộ Phim <span class="required-star">*</span></label>
                        <select id="editMaPhim" name="maPhim" class="form-control" required onchange="calculateEndTime('edit'); loadCommonFormats('edit');">
                            <c:set var="curPhimId" value="${scUpdate != null ? scUpdate.phim.maPhim : (formSc != null ? formSc.phim.maPhim : rawMaPhim)}" />
                            <c:forEach items="${listPhimDangChieu}" var="p">
                                <option value="${p.maPhim}" data-duration="${p.thoiLuong}" ${p.maPhim == curPhimId ? 'selected' : ''}>
                                    ${p.tenPhim} (${p.thoiLuong} phút)
                                </option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="form-group" style="margin:0;">
                        <label>Định dạng chiếu <span class="required-star">*</span></label>
                        <c:set var="curDinhDang" value="${scUpdate != null ? scUpdate.dinhDang : formSc.dinhDang}" />
                        <select id="editDinhDang" name="dinhDang" class="form-control">
                            <option value="2D" ${curDinhDang == '2D' ? 'selected' : ''}>2D</option>
                            <option value="3D" ${curDinhDang == '3D' ? 'selected' : ''}>3D</option>
                            <option value="IMAX" ${curDinhDang == 'IMAX' ? 'selected' : ''}>IMAX</option>
                        </select>
                    </div>
                </div>

                <div class="form-group" style="margin:0;">
                    <label>Phòng chiếu <span class="required-star">*</span></label>
                    <select id="editMaPhong" name="maPhong" class="form-control" required onchange="onPhongChange('edit')">
                        <c:set var="curPhongId" value="${scUpdate != null ? scUpdate.phongChieu.maPhong : (formSc != null ? formSc.phongChieu.maPhong : rawMaPhong)}" />
                        <c:forEach items="${listPhong}" var="pc">
                            <option value="${pc.maPhong}" data-loai="${pc.loaiPhong}" ${pc.maPhong == curPhongId ? 'selected' : ''}>
                                ${pc.tenPhong} (${pc.sucChua} ghế)<c:if test="${not empty mapPhongDinhDang[pc.maPhong]}"> - Hỗ trợ: ${mapPhongDinhDang[pc.maPhong]}</c:if>
                            </option>
                        </c:forEach>
                    </select>
                </div>
            </div>

            <div class="batch-step-box" style="margin-bottom:10px;">
                <div class="batch-step-title">
                    <span><i class="fa-regular fa-clock" style="color:#0284c7;"></i> Thời gian &amp; Giá vé</span>
                </div>
                <div style="display:grid; grid-template-columns: 1.1fr 1fr 0.9fr 1fr 1.1fr; gap:10px;">
                    <div class="form-group" style="margin:0;">
                        <label>Ngày chiếu <span class="required-star">*</span></label>
                        <c:set var="curNgay" value="${scUpdate != null ? scUpdate.ngayChieu : (formSc != null ? formSc.ngayChieu : rawNgayChieu)}" />
                        <input type="date" id="editNgayChieu" name="ngayChieu" class="form-control" min="<%= java.time.LocalDate.now() %>" value="${curNgay}" required>
                    </div>
                    <div class="form-group" style="margin:0;">
                        <label>Giờ bắt đầu <span class="required-star">*</span></label>
                        <c:set var="curGio" value="${scUpdate != null ? scUpdate.gioBatDau : (formSc != null ? formSc.gioBatDau : rawGioBatDau)}" />
                        <input type="time" id="editGioBatDau" name="gioBatDau" class="form-control" value="${curGio}" required onchange="calculateEndTime('edit')">
                    </div>
                    <div class="form-group" style="margin:0;">
                        <label>Dọn phòng (p)</label>
                        <input type="number" id="editThoiGianDonDep" name="thoiGianDonDep" class="form-control" value="15" min="0" max="60" oninput="calculateEndTime('edit')" onchange="calculateEndTime('edit')">
                    </div>
                    <div class="form-group" style="margin:0;">
                        <label>Giờ kết thúc</label>
                        <input type="text" id="editGioKetThucDisplay" class="form-control" value="${scUpdate != null ? scUpdate.gioKetThuc : 'Tự động tính'}" readonly style="background:#fff; color:#0369a1; font-weight:700; border-color:#bae6fd;">
                    </div>
                    <div class="form-group" style="margin:0;">
                        <label>Giá vé (VNĐ) <span class="required-star">*</span></label>
                        <c:set var="curGia" value="${scUpdate != null ? scUpdate.giaVeCoBan.longValue() : (formSc != null && formSc.giaVeCoBan != null ? formSc.giaVeCoBan.longValue() : 50000)}" />
                        <input type="number" id="editGiaVeCoBan" name="giaVeCoBan" class="form-control" value="${curGia}" step="1000" min="1000" required>
                    </div>
                </div>
            </div>

            <div class="modal-footer" style="margin-top: 16px;">
                <button type="button" class="btn btn-ghost" onclick="closeModal('editSuatChieuModal')">Hủy</button>
                <button type="submit" class="btn btn-pink">Lưu cập nhật</button>
            </div>
        </form>
    </div>
</div>

<!-- ================= MODAL 3: CHI TIẾT SUẤT CHIẾU ================= -->
<div class="modal-backdrop ${openModal == 'detail' ? 'open' : ''}" id="detailSuatChieuModal">
    <div class="modal-box" style="max-width: 520px;">
        <div class="modal-header">
            <h3>Chi Tiết Suất Chiếu</h3>
            <button type="button" class="modal-close" onclick="closeModal('detailSuatChieuModal')">&times;</button>
        </div>

        <div class="form-stack">
            <div style="display: flex; gap: 14px; margin-bottom: 12px; align-items: center;">
                <div style="font-size: 26px;">🎬</div>
                <div>
                    <h4 id="detailPhim" style="margin: 0; font-size: 16px; color: var(--text-primary);"><c:out value="${scDetail.phim.tenPhim}"/></h4>
                    <span id="detailMaSuat" style="font-size: 12px; font-weight: 700; color: #0284c7;">${scDetail.maSuatFormatted}</span>
                </div>
            </div>

            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 10px; font-size: 13px; background: #f8fafc; padding: 14px; border-radius: 10px; border: 1px solid var(--border-subtle);">
                <div><strong>Phòng chiếu:</strong> <span id="detailPhong"><c:out value="${scDetail.phongChieu.tenPhong}"/></span></div>
                <div><strong>Định dạng:</strong> <span id="detailDinhDang">${scDetail.dinhDang}</span></div>
                <div><strong>Ngày chiếu:</strong> <span id="detailNgay">${scDetail.ngayChieu}</span></div>
                <div><strong>Khung giờ:</strong> <span id="detailGio">${scDetail.gioBatDau} - ${scDetail.gioKetThuc}</span></div>
                <div><strong>Thời lượng:</strong> <span id="detailThoiLuong">${scDetail.phim.thoiLuong} phút</span></div>
                <div><strong>Giá vé cơ bản:</strong> <span id="detailGia" style="color: #059669; font-weight: 700;">${scDetail.giaVeCoBan} đ</span></div>
                <div style="grid-column: 1 / -1;">
                    <strong>Trạng thái:</strong> <span id="detailTrangThai" style="font-weight: 700;">${scDetail.trangThai}</span>
                </div>
                <div id="detailLyDoWrap" style="grid-column: 1 / -1; display: ${empty scDetail.lyDoHuy ? 'none' : 'block'};">
                    <strong style="color: var(--danger-red);">Lý do hủy:</strong> <span id="detailLyDo"><c:out value="${scDetail.lyDoHuy}"/></span>
                </div>
            </div>
        </div>

        <div class="modal-footer" style="margin-top: 20px;">
            <button type="button" class="btn btn-pink" onclick="closeModal('detailSuatChieuModal')">Đóng</button>
        </div>
    </div>
</div>

<!-- ================= MODAL 4: HỦY SUẤT CHIẾU (KHÔNG XÓA) ================= -->
<div class="modal-backdrop" id="cancelSuatChieuModal">
    <div class="modal-box" style="max-width: 440px;">
        <div class="modal-header">
            <h3 style="color: var(--danger-red);">Xác nhận Hủy Suất Chiếu</h3>
            <button type="button" class="modal-close" onclick="closeModal('cancelSuatChieuModal')">&times;</button>
        </div>

        <form method="POST" action="${pageContext.request.contextPath}/suat-chieu/cancel">
            <input type="hidden" id="cancelMaSuat" name="id" value="">
            
            <p style="font-size: 13.5px; color: var(--text-secondary); margin-bottom: 14px;">
                Bạn có chắc chắn muốn hủy suất chiếu <strong id="cancelMaSuatTxt" style="color: #0284c7;"></strong> 
                của phim <strong id="cancelTenPhim"></strong> không?
            </p>
            <div style="font-size: 12px; color: #b91c1c; background: #fef2f2; border: 1px solid #fecaca; padding: 10px; border-radius: 8px; margin-bottom: 14px;">
                ⚠️ <strong>Lưu ý nghiệp vụ:</strong> Suất chiếu sẽ chuyển sang trạng thái <strong>"Đã hủy"</strong> để lưu trữ lịch sử báo cáo, không xóa vĩnh viễn khỏi Database!
            </div>

            <div style="margin-bottom: 18px;">
                <label style="display: block; font-size: 12px; font-weight: 700; margin-bottom: 6px;">Lý do hủy suất (*)</label>
                <input type="text" name="lyDo" class="form-control" placeholder="VD: Sự cố máy chiếu, đổi lịch, mất điện..." required>
            </div>

            <div class="modal-footer">
                <button type="button" class="btn btn-ghost" onclick="closeModal('cancelSuatChieuModal')">Quay lại</button>
                <button type="submit" class="btn btn-pink" style="background: var(--danger-red); border-color: var(--danger-red);">Xác nhận Hủy</button>
            </div>
        </form>
    </div>
</div>

<script src="${pageContext.request.contextPath}/assets/js/cinema-mock.js?v=15"></script>
<script>
    // Chống bấm đúp (double-click) gửi 2 lần khi lưu suất chiếu
    function lockSubmitBtn(form) {
        const btn = form.querySelector('button[type="submit"]');
        if (btn) {
            if (btn.disabled) return false;
            btn.disabled = true;
            btn.textContent = 'Đang lưu...';
        }
        return true;
    }

    // Mở popup Thêm (Batch Cách B)
    let selectedBatchTimes = [];
    let bookedSlotsByRoom = {};
    function fetchBookedSlotsForDate() {
        const ngay = document.getElementById('addNgayChieu')?.value;
        if (!ngay) return;
        fetch('${pageContext.request.contextPath}/suat-chieu?action=getBookedSlotsByDate&ngayChieu=' + encodeURIComponent(ngay))
            .then(r => r.json())
            .then(data => {
                bookedSlotsByRoom = data || {};
                updateRoomBookedHints();
                renderBatchTimeTags();
            })
            .catch(() => {
                bookedSlotsByRoom = {};
                updateRoomBookedHints();
            });
    }

    function toggleExtraRoomSlots(btn) {
        const grp = btn.closest('.room-schedule-group');
        if (!grp) return;
        const extras = grp.querySelectorAll('.extra-slot-item');
        const expanded = btn.getAttribute('data-expanded') === 'true';
        extras.forEach(el => {
            el.style.display = expanded ? 'none' : 'flex';
        });
        btn.setAttribute('data-expanded', expanded ? 'false' : 'true');
        btn.textContent = expanded ? ('Xem thêm (+' + btn.getAttribute('data-extra') + ' suất)') : 'Thu gọn';
    }

    function updateRoomBookedHints() {
        document.querySelectorAll('#batchRoomGrid .room-check-item').forEach(item => {
            const roomId = item.getAttribute('data-room-id');
            const hintEl = document.getElementById('roomBookedHint_' + roomId);
            if (!hintEl) return;
            const slots = bookedSlotsByRoom[roomId] || [];
            if (slots.length === 0) {
                hintEl.innerHTML = '<span style="color:#059669;">✓ Trống cả ngày</span>';
            } else {
                const fullTxt = slots.map(s => s.start + '–' + s.end).join(', ');
                const shortTxt = slots.length > 2
                    ? (slots.slice(0, 2).map(s => s.start + '–' + s.end).join(', ') + ', ...')
                    : fullTxt;
                hintEl.innerHTML = '<span style="color:#d97706;" title="' + fullTxt + '">Đã có ' + slots.length + ' suất: ' + shortTxt + '</span>';
            }
        });
    }

    function openAddSuatChieu() {
        const err = document.getElementById('addSuatChieuError');
        if (err) err.style.display = 'none';
        onBatchMovieChange();
        fetchBookedSlotsForDate();
        renderBatchTimeTags();
        openModal('addSuatChieuModal');
    }

    function onBatchMovieChange() {
        const selPhim = document.getElementById('addMaPhim');
        const selDinhDang = document.getElementById('addDinhDang');
        if (!selPhim || !selDinhDang) return;
        const opt = selPhim.options[selPhim.selectedIndex];
        const formatsStr = opt ? (opt.getAttribute('data-formats') || '') : '';
        const allowed = formatsStr.split(',').map(s => s.trim().toUpperCase()).filter(Boolean);

        let firstValid = null;
        Array.from(selDinhDang.options).forEach(o => {
            const val = o.value.trim().toUpperCase();
            const ok = allowed.length === 0 || allowed.includes(val);
            o.disabled = !ok;
            o.style.display = ok ? '' : 'none';
            if (ok && !firstValid) firstValid = o.value;
        });
        if (selDinhDang.options[selDinhDang.selectedIndex]?.disabled && firstValid) {
            selDinhDang.value = firstValid;
        }
        onBatchFormatChange();
        calculateEndTime('add');
        renderBatchTimeTags();
    }

    function onBatchFormatChange() {
        const selDinhDang = document.getElementById('addDinhDang');
        const grid = document.getElementById('batchRoomGrid');
        if (!selDinhDang || !grid) return;
        const fmt = selDinhDang.value.trim().toUpperCase();
        const items = grid.querySelectorAll('.room-check-item');
        items.forEach(item => {
            const fmts = (item.getAttribute('data-formats') || '').split(',').map(s => s.trim().toUpperCase());
            const ok = !fmt || fmts.includes(fmt);
            item.style.display = ok ? 'flex' : 'none';
            const cb = item.querySelector('input[type="checkbox"]');
            if (cb && !ok) cb.checked = false;
        });
        updateBatchSummary();
    }

    function toggleAllCompatibleRooms() {
        const grid = document.getElementById('batchRoomGrid');
        if (!grid) return;
        const visibleCbs = Array.from(grid.querySelectorAll('.room-check-item'))
            .filter(it => it.style.display !== 'none')
            .map(it => it.querySelector('input[type="checkbox"]'))
            .filter(Boolean);
        const allChecked = visibleCbs.length > 0 && visibleCbs.every(cb => cb.checked);
        visibleCbs.forEach(cb => cb.checked = !allChecked);
        updateBatchSummary();
    }

    function toggleQuickTimeSlot(timeStr) {
        const idx = selectedBatchTimes.indexOf(timeStr);
        if (idx >= 0) {
            selectedBatchTimes.splice(idx, 1);
        } else {
            selectedBatchTimes.push(timeStr);
            selectedBatchTimes.sort();
        }
        const inp = document.getElementById('addGioBatDau');
        if (inp) {
            inp.value = timeStr;
            calculateEndTime('add');
        }
        renderBatchTimeTags();
    }

    function addCustomTimeSlot() {
        const inp = document.getElementById('addGioBatDau');
        if (!inp || !inp.value) return;
        const t = inp.value.substring(0, 5);
        if (!selectedBatchTimes.includes(t)) {
            selectedBatchTimes.push(t);
            selectedBatchTimes.sort();
            renderBatchTimeTags();
        }
    }

    function removeBatchTimeSlot(timeStr) {
        selectedBatchTimes = selectedBatchTimes.filter(t => t !== timeStr);
        renderBatchTimeTags();
    }

    function getBatchDurationInfo() {
        const selPhim = document.getElementById('addMaPhim');
        const opt = selPhim && selPhim.selectedIndex >= 0 ? selPhim.options[selPhim.selectedIndex] : null;
        const movieMins = opt ? parseInt(opt.getAttribute('data-duration') || '0', 10) : 0;
        const cleanMins = Math.max(0, parseInt(document.getElementById('addThoiGianDonDep')?.value || '15', 10) || 0);
        return { movieMins, cleanMins, totalMins: movieMins > 0 ? (movieMins + cleanMins) : 0 };
    }

    function toMinutes(hhmm) {
        if (!hhmm || !hhmm.includes(':')) return 0;
        const parts = hhmm.split(':');
        return parseInt(parts[0], 10) * 60 + parseInt(parts[1], 10);
    }

    function fromMinutes(totalMins) {
        const wrapped = ((totalMins % 1440) + 1440) % 1440;
        const h = Math.floor(wrapped / 60);
        const m = wrapped % 60;
        return String(h).padStart(2, '0') + ':' + String(m).padStart(2, '0');
    }

    function updateCustomPreview() {
        const inp = document.getElementById('addGioBatDau');
        const prev = document.getElementById('customSlotPreview');
        if (!inp || !prev) return;
        const info = getBatchDurationInfo();
        if (!inp.value || info.totalMins <= 0) {
            prev.textContent = '';
            return;
        }
        const start = inp.value.substring(0, 5);
        const end = fromMinutes(toMinutes(start) + info.totalMins);
        prev.innerHTML = 'Dự kiến: <strong style="color:#0284c7;">' + start + ' &rarr; ' + end + '</strong> (' + info.totalMins + ' phút)';
    }

    function addNextSequentialSlot() {
        const info = getBatchDurationInfo();
        if (info.totalMins <= 0) {
            alert('Vui lòng chọn Bộ Phim trước để tự tính khung giờ kế tiếp theo đúng thời lượng phim!');
            return;
        }
        let nextStartMin;
        if (selectedBatchTimes.length === 0) {
            const inp = document.getElementById('addGioBatDau');
            nextStartMin = toMinutes(inp && inp.value ? inp.value.substring(0, 5) : '09:00');
        } else {
            const lastStart = selectedBatchTimes[selectedBatchTimes.length - 1];
            const rawEndMin = toMinutes(lastStart) + info.totalMins;
            // Làm tròn lên bội số 5 phút cho đẹp giờ rạp
            nextStartMin = Math.ceil(rawEndMin / 5) * 5;
        }
        if (nextStartMin >= 1440) {
            alert('Khung giờ kế tiếp đã sang ngày hôm sau (qua 24:00)!');
            return;
        }
        const nextStr = fromMinutes(nextStartMin);
        if (!selectedBatchTimes.includes(nextStr)) {
            selectedBatchTimes.push(nextStr);
            selectedBatchTimes.sort();
            renderBatchTimeTags();
        }
    }

    function clearBatchTimeSlots() {
        selectedBatchTimes = [];
        renderBatchTimeTags();
    }

    function autoFillDaySlots() {
        const info = getBatchDurationInfo();
        if (info.totalMins <= 0) {
            alert('Vui lòng chọn Bộ Phim ở Bước 1 trước để tự xếp lịch theo đúng thời lượng phim!');
            return;
        }
        const inp = document.getElementById('addGioBatDau');
        let curStart = toMinutes(inp && inp.value ? inp.value.substring(0, 5) : '09:00');
        selectedBatchTimes = [];
        for (let i = 0; i < 4; i++) {
            if (curStart >= 1410) break; // Dừng nếu bắt đầu sau 23:30
            selectedBatchTimes.push(fromMinutes(curStart));
            curStart = Math.ceil((curStart + info.totalMins) / 5) * 5;
        }
        renderBatchTimeTags();
    }

    function renderBatchTimeTags() {
        const wrap = document.getElementById('selectedTimeTags');
        const hidden = document.getElementById('addGioBatDauList');
        const durText = document.getElementById('batchDurationText');
        const info = getBatchDurationInfo();

        if (durText) {
            if (info.movieMins > 0) {
                durText.textContent = info.movieMins + 'p + ' + info.cleanMins + 'p dọn = ' + info.totalMins + 'p';
            } else {
                durText.textContent = 'Chọn phim để tính';
            }
        }
        updateCustomPreview();

        if (hidden) hidden.value = selectedBatchTimes.join(',');
        const checkedRooms = Array.from(document.querySelectorAll('#batchRoomGrid input[type="checkbox"]:checked')).map(cb => cb.value);

        if (!wrap) return;
        if (selectedBatchTimes.length === 0) {
            wrap.innerHTML = '<span style="font-size:12px; color:#94a3b8;">Chưa có khung giờ nào. Chọn giờ bắt đầu và bấm <strong>+ Thêm giờ này</strong> ở trên.</span>';
        } else {
            let prevEndMin = -1;
            wrap.innerHTML = selectedBatchTimes.map((t, idx) => {
                const startMin = toMinutes(t);
                const endMin = info.totalMins > 0 ? (startMin + info.totalMins) : startMin;
                const isSelfOverlap = info.totalMins > 0 && prevEndMin >= 0 && startMin < prevEndMin;
                const endStr = info.totalMins > 0 ? fromMinutes(endMin) : '--:--';
                if (info.totalMins > 0) {
                    prevEndMin = endMin;
                }

                // Kiểm tra trùng với lịch đã có của các phòng đang được tick
                let roomConflicts = [];
                if (info.totalMins > 0) {
                    checkedRooms.forEach(rId => {
                        const existing = bookedSlotsByRoom[rId] || [];
                        const hit = existing.some(s => {
                            const sStart = toMinutes(s.start);
                            let sEnd = toMinutes(s.end);
                            if (sEnd <= sStart) sEnd += 1440;
                            return startMin < sEnd && endMin > sStart;
                        });
                        if (hit) roomConflicts.push('P' + rId);
                    });
                }

                const hasConflict = isSelfOverlap || roomConflicts.length > 0;
                const bg = hasConflict ? '#fef2f2' : '#ffffff';
                const border = hasConflict ? '1px solid #fca5a5' : '1px solid #bae6fd';
                const color = hasConflict ? '#b91c1c' : '#0369a1';
                let warnHtml = '';
                if (isSelfOverlap) {
                    warnHtml += '<span style="font-size:10px; background:#fee2e2; color:#b91c1c; padding:1px 5px; border-radius:4px;">⚠️ Trùng suất trước</span>';
                }
                if (roomConflicts.length > 0) {
                    warnHtml += '<span style="font-size:10px; background:#fef3c7; color:#b45309; padding:1px 5px; border-radius:4px;">⚠️ Trùng lịch phòng</span>';
                }
                const durLabel = info.totalMins > 0 ? ' (' + info.totalMins + 'p)' : '';
                return '<div class="time-tag" style="background:' + bg + '; border:' + border + '; color:' + color + '; padding:7px 12px; border-radius:10px; flex-direction:column; align-items:flex-start; gap:3px;">'
                    + '<div style="display:flex; align-items:center; gap:8px; width:100%; justify-content:space-between;">'
                    + '<span><strong style="font-size:12.5px;">Suất ' + (idx + 1) + ':</strong> ' + t + ' &rarr; ' + endStr + '<span style="font-size:11px; opacity:0.75;">' + durLabel + '</span></span>'
                    + '<button type="button" style="color:' + color + '; font-size:14px;" onclick="removeBatchTimeSlot(\'' + t + '\')">&times;</button>'
                    + '</div>'
                    + (warnHtml ? '<div style="display:flex; gap:4px; flex-wrap:wrap;">' + warnHtml + '</div>' : '')
                    + '</div>';
            }).join('');
        }
        updateBatchSummary();
    }

    function updateBatchSummary() {
        const banner = document.getElementById('batchSummaryBanner');
        if (!banner) return;
        const roomCount = document.querySelectorAll('#batchRoomGrid input[type="checkbox"]:checked').length;
        const timeCount = selectedBatchTimes.length;
        const total = roomCount * timeCount;
        if (total > 0) {
            banner.innerHTML = '<i class="fa-solid fa-layer-group"></i> Dự kiến tạo <strong>' + total + ' suất chiếu</strong> (' + roomCount + ' phòng &times; ' + timeCount + ' khung giờ). Suất trùng lịch phòng sẽ tự động được bỏ qua và báo cáo chi tiết.';
        } else {
            banner.innerHTML = 'Chọn ít nhất 1 phòng chiếu và 1 khung giờ để xem tổng số suất sẽ tạo.';
        }
    }

    function validateBatchAddForm(form) {
        const roomCount = document.querySelectorAll('#batchRoomGrid input[type="checkbox"]:checked').length;
        if (roomCount === 0) {
            alert('Vui lòng chọn ít nhất 1 phòng chiếu!');
            return false;
        }
        if (selectedBatchTimes.length === 0) {
            const inp = document.getElementById('addGioBatDau');
            if (inp && inp.value) {
                selectedBatchTimes.push(inp.value.substring(0, 5));
                document.getElementById('addGioBatDauList').value = selectedBatchTimes.join(',');
            } else {
                alert('Vui lòng chọn ít nhất 1 khung giờ bắt đầu!');
                return false;
            }
        }
        return lockSubmitBtn(form);
    }

    // Mở popup Sửa từ button trên bảng
    function openEditSuatChieuFromBtn(btn) {
        const err = document.getElementById('editSuatChieuError');
        if (err) err.style.display = 'none';

        const id = btn.getAttribute('data-id') || '';
        const code = btn.getAttribute('data-code') || '';
        const phim = btn.getAttribute('data-phim') || '';
        const phong = btn.getAttribute('data-phong') || '';
        let dinhdang = (btn.getAttribute('data-dinhdang') || '2D').trim();
        const ngay = btn.getAttribute('data-ngay') || '';
        let gio = btn.getAttribute('data-gio') || '';
        if (gio && gio.length > 5) gio = gio.substring(0, 5);
        let giaRaw = (btn.getAttribute('data-gia') || '50000').toString().trim();
        if (/^\d+[.,]\d{1,2}$/.test(giaRaw)) {
            giaRaw = giaRaw.replace(/[.,]\d{1,2}$/, '');
        }
        const gia = giaRaw.replace(/[.,]/g, '') || '50000';
        const trangthai = btn.getAttribute('data-trangthai') || 'Đang mở bán';

        document.getElementById('editMaSuat').value = id;
        document.getElementById('editMaSuatCode').value = code ? code : ('SC' + String(id).padStart(3, '0'));
        document.getElementById('editMaPhim').value = phim;
        document.getElementById('editMaPhong').value = phong;
        document.getElementById('editDinhDang').value = dinhdang;
        document.getElementById('editNgayChieu').value = ngay;
        document.getElementById('editGioBatDau').value = gio;
        document.getElementById('editGiaVeCoBan').value = gia;
        document.getElementById('editTrangThai').value = trangthai;

        calculateEndTime('edit');
        loadCommonFormats('edit', dinhdang);
        openModal('editSuatChieuModal');
    }

    // Mở popup Chi tiết từ button trên bảng
    function openDetailSuatChieuFromBtn(btn) {
        document.getElementById('detailMaSuat').textContent = btn.getAttribute('data-code') || '';
        document.getElementById('detailPhim').textContent = btn.getAttribute('data-phim') || '';
        document.getElementById('detailPhong').textContent = btn.getAttribute('data-phong') || '';
        document.getElementById('detailDinhDang').textContent = btn.getAttribute('data-dinhdang') || '';
        document.getElementById('detailNgay').textContent = btn.getAttribute('data-ngay') || '';
        document.getElementById('detailGio').textContent = btn.getAttribute('data-gio') || '';
        document.getElementById('detailThoiLuong').textContent = btn.getAttribute('data-thoiluong') || '';
        document.getElementById('detailGia').textContent = btn.getAttribute('data-gia') || '';
        document.getElementById('detailTrangThai').textContent = btn.getAttribute('data-trangthai') || '';

        const lydo = btn.getAttribute('data-lydo') || '';
        const lydoWrap = document.getElementById('detailLyDoWrap');
        if (lydo && lydo.trim() !== '') {
            document.getElementById('detailLyDo').textContent = lydo;
            lydoWrap.style.display = 'block';
        } else {
            lydoWrap.style.display = 'none';
        }

        openModal('detailSuatChieuModal');
    }

    // Mở popup Hủy từ button trên bảng
    function openCancelModalFromBtn(btn) {
        document.getElementById('cancelMaSuat').value = btn.getAttribute('data-id') || '';
        document.getElementById('cancelMaSuatTxt').textContent = btn.getAttribute('data-code') || '';
        document.getElementById('cancelTenPhim').textContent = btn.getAttribute('data-tenphim') || '';
        openModal('cancelSuatChieuModal');
    }

    // Chọn nhanh giờ
    function setTime(prefix, timeVal) {
        const input = document.getElementById(prefix === 'edit' ? 'editGioBatDau' : 'addGioBatDau');
        if (input) {
            input.value = timeVal;
            calculateEndTime(prefix);
        }
    }

    // Tự động chọn định dạng chiếu giao nhau giữa Phim và Phòng
    function onPhongChange(prefix) {
        loadCommonFormats(prefix);
    }

    function loadCommonFormats(prefix, preferredVal) {
        const isEdit = prefix === 'edit';
        const phimSelect = document.getElementById(isEdit ? 'editMaPhim' : 'addMaPhim');
        const phongSelect = document.getElementById(isEdit ? 'editMaPhong' : 'addMaPhong');
        const dinhDangSelect = document.getElementById(isEdit ? 'editDinhDang' : 'addDinhDang');
        if (!dinhDangSelect) return;

        const maPhim = phimSelect ? phimSelect.value : '';
        const maPhong = phongSelect ? phongSelect.value : '';
        const curVal = preferredVal || dinhDangSelect.value;

        fetch('${pageContext.request.contextPath}/suat-chieu?action=getCommonFormats&maPhim=' + encodeURIComponent(maPhim) + '&maPhong=' + encodeURIComponent(maPhong))
            .then(r => r.json())
            .then(list => {
                dinhDangSelect.innerHTML = '';
                if (!list || list.length === 0) {
                    const opt = document.createElement('option');
                    opt.value = '';
                    opt.textContent = '-- Phim và Phòng không có định dạng chung --';
                    dinhDangSelect.appendChild(opt);
                    return;
                }
                list.forEach(dd => {
                    const opt = document.createElement('option');
                    opt.value = dd.tenDinhDang;
                    opt.textContent = dd.tenDinhDang + (dd.phuThu > 0 ? ' (+' + Number(dd.phuThu).toLocaleString('vi-VN') + 'đ)' : '');
                    if (curVal && dd.tenDinhDang.toUpperCase() === curVal.toUpperCase()) {
                        opt.selected = true;
                    }
                    dinhDangSelect.appendChild(opt);
                });
            })
            .catch(console.error);
    }

    // Tự tính giờ kết thúc dựa trên thời lượng phim + thời gian dọn dẹp do người dùng nhập
    function calculateEndTime(prefix) {
        const isEdit = prefix === 'edit';
        const phimSelect = document.getElementById(isEdit ? 'editMaPhim' : 'addMaPhim');
        const startInput = document.getElementById(isEdit ? 'editGioBatDau' : 'addGioBatDau');
        const donDepInput = document.getElementById(isEdit ? 'editThoiGianDonDep' : 'addThoiGianDonDep');
        const display = document.getElementById(isEdit ? 'editGioKetThucDisplay' : 'addGioKetThucDisplay');

        if (!phimSelect || !startInput || !display) return;

        const opt = phimSelect.options[phimSelect.selectedIndex];
        const duration = opt ? parseInt(opt.getAttribute('data-duration') || 0) : 0;
        const startTime = startInput.value;
        const donDep = donDepInput ? (parseInt(donDepInput.value) || 0) : 15;

        if (!startTime || !duration) {
            display.value = "Tự động tính (+" + donDep + "p dọn dẹp)";
            return;
        }

        const [h, m] = startTime.split(':').map(Number);
        const totalMinutes = h * 60 + m + duration + donDep;
        const endH = Math.floor(totalMinutes / 60) % 24;
        const endM = totalMinutes % 60;

        const formattedEnd = String(endH).padStart(2, '0') + ':' + String(endM).padStart(2, '0');
        display.value = formattedEnd + " (Đã gồm " + donDep + "p dọn dẹp)";
    }

    // Phân trang
    function changePage(pageNum) {
        if (!pageNum || pageNum < 1) pageNum = 1;
        const pageInput = document.getElementById('pageNumberInput');
        const filterForm = document.getElementById('filterForm');
        if (pageInput && filterForm) {
            pageInput.value = pageNum;
            filterForm.submit();
        }
    }

    function changePageSize(size) {
        const pageSizeInput = document.getElementById('pageSizeInput');
        const pageInput = document.getElementById('pageNumberInput');
        const filterForm = document.getElementById('filterForm');
        if (pageSizeInput && pageInput && filterForm) {
            pageSizeInput.value = size;
            pageInput.value = 1;
            filterForm.submit();
        }
    }

    // Chuyển đổi giữa chế độ Danh sách và Lịch phòng chiếu
    function switchViewMode(mode) {
        const btnList = document.getElementById('btnTabList');
        const btnTimeline = document.getElementById('btnTabTimeline');
        const viewList = document.getElementById('viewListContainer');
        const viewTimeline = document.getElementById('viewTimelineContainer');

        if (!btnList || !btnTimeline || !viewList || !viewTimeline) return;

        if (mode === 'timeline') {
            localStorage.setItem('suatChieuViewMode', 'timeline');
            const inpTu = document.getElementById('filterTuNgay');
            const inpDen = document.getElementById('filterDenNgay');
            if (inpTu && inpDen && !inpTu.value && !inpDen.value) {
                inpTu.value = '${todayStr}';
                inpDen.value = '${todayStr}';
                const filterForm = document.getElementById('filterForm');
                if (filterForm) {
                    filterForm.submit();
                    return;
                }
            }
            btnList.className = 'btn btn-outline btn-sm';
            btnList.style.background = '#fff';
            btnTimeline.className = 'btn btn-pink btn-sm';
            btnTimeline.style.background = '';
            viewList.style.display = 'none';
            viewTimeline.style.display = 'flex';
        } else {
            btnList.className = 'btn btn-pink btn-sm';
            btnList.style.background = '';
            btnTimeline.className = 'btn btn-outline btn-sm';
            btnTimeline.style.background = '#fff';
            viewList.style.display = 'block';
            viewTimeline.style.display = 'none';
            localStorage.setItem('suatChieuViewMode', 'list');
        }
    }

    // Nhanh chóng thêm suất chiếu cho một phòng cụ thể từ màn hình Lịch phòng chiếu
    function openAddSuatChieuForRoom(maPhong, loaiPhong) {
        openAddSuatChieu();
        if (loaiPhong) {
            const selDd = document.getElementById('addDinhDang');
            if (selDd) {
                Array.from(selDd.options).forEach(o => {
                    if (o.value.toUpperCase() === loaiPhong.toUpperCase() && !o.disabled) {
                        selDd.value = o.value;
                    }
                });
                onBatchFormatChange();
            }
        }
        if (maPhong) {
            const cb = document.querySelector('#batchRoomGrid input[type="checkbox"][value="' + maPhong + '"]');
            if (cb) {
                cb.checked = true;
                updateBatchSummary();
            }
        }
    }

    // Lọc nhanh theo Ngày, Tuần, Tháng
    function setDateFilter(type) {
        const today = new Date();
        function fmt(d) {
            const year = d.getFullYear();
            const month = String(d.getMonth() + 1).padStart(2, '0');
            const day = String(d.getDate()).padStart(2, '0');
            return year + '-' + month + '-' + day;
        }

        let tuNgay = '';
        let denNgay = '';

        if (type === 'today') {
            tuNgay = fmt(today);
            denNgay = fmt(today);
        } else if (type === 'week') {
            const dayOfWeek = today.getDay(); // 0: CN, 1: T2, ...
            const diffToMon = (dayOfWeek === 0 ? -6 : 1) - dayOfWeek;
            const mon = new Date(today);
            mon.setDate(today.getDate() + diffToMon);
            const sun = new Date(mon);
            sun.setDate(mon.getDate() + 6);
            tuNgay = fmt(mon);
            denNgay = fmt(sun);
        } else if (type === 'month') {
            const firstDay = new Date(today.getFullYear(), today.getMonth(), 1);
            const lastDay = new Date(today.getFullYear(), today.getMonth() + 1, 0);
            tuNgay = fmt(firstDay);
            denNgay = fmt(lastDay);
        }

        const inpTu = document.getElementById('filterTuNgay');
        const inpDen = document.getElementById('filterDenNgay');
        if (inpTu) inpTu.value = tuNgay;
        if (inpDen) inpDen.value = denNgay;

        const pageInput = document.getElementById('pageNumberInput');
        if (pageInput) pageInput.value = 1;

        const filterForm = document.getElementById('filterForm');
        if (filterForm) filterForm.submit();
    }

    // Tự động tô màu nút Ngày/Tuần/Tháng đang kích hoạt
    function highlightDateRangeBtn() {
        const inpTu = document.getElementById('filterTuNgay');
        const inpDen = document.getElementById('filterDenNgay');
        if (!inpTu || !inpDen) return;

        const tu = inpTu.value;
        const den = inpDen.value;
        if (!tu || !den) return;

        const today = new Date();
        function fmt(d) {
            return d.getFullYear() + '-' + String(d.getMonth() + 1).padStart(2, '0') + '-' + String(d.getDate()).padStart(2, '0');
        }
        const todayStr = fmt(today);

        // Tính ngày đầu và cuối tuần
        const dayOfWeek = today.getDay();
        const diffToMon = (dayOfWeek === 0 ? -6 : 1) - dayOfWeek;
        const mon = new Date(today);
        mon.setDate(today.getDate() + diffToMon);
        const sun = new Date(mon);
        sun.setDate(mon.getDate() + 6);
        const monStr = fmt(mon);
        const sunStr = fmt(sun);

        // Tính ngày đầu và cuối tháng
        const firstDay = new Date(today.getFullYear(), today.getMonth(), 1);
        const lastDay = new Date(today.getFullYear(), today.getMonth() + 1, 0);
        const firstStr = fmt(firstDay);
        const lastStr = fmt(lastDay);

        let activeId = null;
        if (tu === todayStr && den === todayStr) {
            activeId = 'btnDateToday';
        } else if (tu === monStr && den === sunStr) {
            activeId = 'btnDateWeek';
        } else if (tu === firstStr && den === lastStr) {
            activeId = 'btnDateMonth';
        }

        if (activeId) {
            ['btnDateToday', 'btnDateWeek', 'btnDateMonth'].forEach(id => {
                const b = document.getElementById(id);
                if (b) {
                    if (id === activeId) {
                        b.style.background = 'var(--pink)';
                        b.style.color = '#fff';
                        b.style.fontWeight = '700';
                    } else {
                        b.style.background = 'transparent';
                        b.style.color = 'var(--text-secondary)';
                        b.style.fontWeight = '600';
                    }
                }
            });
        }
    }

    // Tự động tính toán khi trang load nếu đang mở modal & khởi tạo Select2
    window.addEventListener('DOMContentLoaded', () => {
        if (typeof jQuery !== 'undefined' && jQuery.fn.select2) {
            jQuery('.select2-filter').select2({ width: '100%' });
            jQuery('#addMaPhim').select2({
                width: '100%',
                dropdownParent: jQuery('#addSuatChieuModal')
            }).on('change', function() {
                onBatchMovieChange();
            });
        }
        const initialTimes = (document.getElementById('addGioBatDauList')?.value || '').split(',').map(s => s.trim()).filter(Boolean);
        if (initialTimes.length > 0) {
            selectedBatchTimes = initialTimes;
        }
        onBatchMovieChange();
        fetchBookedSlotsForDate();
        renderBatchTimeTags();
        calculateEndTime('add');
        calculateEndTime('edit');
        highlightDateRangeBtn();
        const savedMode = localStorage.getItem('suatChieuViewMode');
        if (savedMode === 'timeline') {
            switchViewMode('timeline');
        }
    });
</script>
</body>
</html>
