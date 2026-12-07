<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<%-- =========================================================================
     COMPONENT: CHỌN NGÀY & PHIM KÈM KHUNG GIỜ CHIẾU
     File: /ban-ve/chon_phim.jsp
     ========================================================================= --%>

<!-- 1. CHỌN NGÀY CHIẾU -->
<div class="pos-section-block">
    <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px; margin-bottom:10px;">
        <div class="pos-step-heading" style="margin-bottom:0;">
            <span>1. CHỌN NGÀY CHIẾU</span>
        </div>
        <a href="${pageContext.request.contextPath}/ban-ve?ngayChieu=${selectedNgay}&step=3&fnbOnly=1"
           class="btn btn-pink btn-sm"
           style="border-radius:10px; padding:7px 14px; font-weight:700; text-decoration:none; display:inline-flex; align-items:center; gap:6px; box-shadow:0 2px 6px rgba(225,29,72,0.22);"
           title="Khách chỉ mua bắp nước / combo (hoặc đã có vé, muốn mua thêm đồ ăn thức uống)">
            🍿 Bán bắp nước lẻ (Không cần vé)
        </a>
    </div>

    <div class="date-strip-compact">
        <c:forEach items="${dateTabs}" var="tab">
            <a href="${pageContext.request.contextPath}/ban-ve?ngayChieu=${tab.dateValue}"
               class="date-pill-pos ${tab.active ? 'active' : ''}">
                <span class="day-title">${tab.dayLabel}</span>
                <span class="date-text">${tab.dateDisplay}</span>
            </a>
        </c:forEach>

        <!-- Input chọn ngày mở rộng -->
        <form action="${pageContext.request.contextPath}/ban-ve" method="get" style="display:flex; align-items:center; margin-left: 6px;">
            <input type="date" name="ngayChieu" class="form-control" style="width: 130px; height: 42px; font-weight:600; font-size:12px;"
                   value="${selectedNgay}" onchange="this.form.submit()">
        </form>
    </div>
</div>

<!-- 2. CHỌN PHIM & KHUNG GIỜ CHIẾU -->
<div class="pos-section-block" style="margin-top: 18px;">
    <div class="pos-step-heading-bar">
        <div class="pos-step-heading">
            <span>2. CHỌN PHIM & KHUNG GIỜ CHIẾU</span>
        </div>

        <!-- Ô tìm tên phim nhanh -->
        <form action="${pageContext.request.contextPath}/ban-ve" method="get" class="search-box-compact">
            <input type="hidden" name="ngayChieu" value="${selectedNgay}">
            <input type="text" name="keyword" class="search-input-pos"
                   placeholder="🔍 Tìm tên phim nhanh..." value="<c:out value='${keyword}'/>">
        </form>
    </div>

    <!-- Danh sách phim có suất chiếu trong ngày -->
    <c:choose>
        <c:when test="${empty movieSchedules}">
            <div class="no-movie-box">
                <div style="font-size: 32px; margin-bottom: 8px;">🎬</div>
                <h4 style="margin: 0 0 6px 0; color: #9f1239; font-size: 15px;">Hôm nay chưa có phim nào có lịch chiếu!</h4>
                <p style="color: #64748b; font-size: 13px; margin: 0 auto 12px auto;">
                    Không tìm thấy suất chiếu nào vào ngày <strong>${selectedNgay}</strong>. Vui lòng chọn ngày chiếu khác ở thanh ngày bên trên.
                </p>
            </div>
        </c:when>

        <c:otherwise>
            <div style="background:#fff; border:1px solid #e2e8f0; border-radius:12px; overflow:hidden;">
                <table class="data-table" id="posMovieTable" style="width:100%; border-collapse:collapse; margin:0;">
                    <thead>
                        <tr style="background:#f8fafc; border-bottom:1px solid #e2e8f0; text-align:left;">
                            <th style="padding:10px 12px; width:44px; text-align:center;">#</th>
                            <th style="padding:10px 12px; width:260px;">Phim</th>
                            <th style="padding:10px 12px;">Khung giờ chiếu trong ngày</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach items="${movieSchedules}" var="item" varStatus="st">
                            <c:set var="m" value="${item.phim}"/>
                            <c:set var="isMovieActive" value="${not empty selectedPhim && selectedPhim.maPhim == m.maPhim}"/>
                            <tr class="pos-movie-row ${isMovieActive ? 'selected' : ''}" style="border-bottom:1px solid #f1f5f9;">
                                <td style="padding:12px; text-align:center; color:#64748b; font-weight:700;">${st.count}</td>
                                <td style="padding:12px; vertical-align:top;">
                                    <div style="display:flex; gap:10px; align-items:flex-start;">
                                        <c:choose>
                                            <c:when test="${not empty m.poster && (m.poster.startsWith('http://') or m.poster.startsWith('https://'))}">
                                                <img src="<c:out value='${m.poster}'/>" style="width:46px; height:64px; object-fit:cover; border-radius:6px; flex-shrink:0;" alt="poster" onerror="this.style.display='none'">
                                            </c:when>
                                            <c:when test="${not empty m.poster}">
                                                <img src="${pageContext.request.contextPath}/assets/images/<c:out value='${m.poster}'/>" style="width:46px; height:64px; object-fit:cover; border-radius:6px; flex-shrink:0;" alt="poster" onerror="this.style.display='none'">
                                            </c:when>
                                            <c:otherwise>
                                                <div style="width:46px; height:64px; border-radius:6px; background:#e2e8f0; display:flex; align-items:center; justify-content:center; font-size:10px; color:#64748b; flex-shrink:0;">FILM</div>
                                            </c:otherwise>
                                        </c:choose>
                                        <div>
                                            <div style="font-weight:800; color:#0f172a; font-size:14px; line-height:1.3;">
                                                <c:out value="${m.tenPhim}"/>
                                                <span class="badge-age-pos" style="margin-left:4px;"><c:out value="${not empty m.doTuoi ? m.doTuoi : 'T16'}"/></span>
                                            </div>
                                            <div style="font-size:11.5px; color:#64748b; margin-top:4px;">
                                                <c:choose>
                                                    <c:when test="${not empty m.tenTheLoaisStr}"><c:out value="${m.tenTheLoaisStr}"/></c:when>
                                                    <c:otherwise>Phim rạp</c:otherwise>
                                                </c:choose>
                                                &bull; ${m.thoiLuong} phút
                                            </div>
                                        </div>
                                    </div>
                                </td>
                                <td style="padding:12px; vertical-align:middle;">
                                    <div class="showtime-pills-row">
                                        <c:forEach items="${item.suatChieus}" var="sc">
                                            <c:set var="isSuatActive" value="${not empty selectedSuat && selectedSuat.maSuat == sc.maSuat}"/>
                                            <c:choose>
                                                <c:when test="${sc.quaGio}">
                                                    <span class="showtime-btn-pill" style="opacity:0.5; background:#f1f5f9; border-color:#cbd5e1; cursor:not-allowed; color:#94a3b8;"
                                                          title="Suất chiếu đã bắt đầu/qua giờ, hệ thống đã đóng bán vé!">
                                                        <strong style="text-decoration:line-through;">${sc.gioBatDau.toString().substring(0, 5)}</strong>
                                                        <span class="sc-room" style="color:#ef4444; font-size:10px; font-weight:700;">• Đã chiếu</span>
                                                    </span>
                                                </c:when>
                                                <c:otherwise>
                                                    <a href="${pageContext.request.contextPath}/ban-ve?ngayChieu=${selectedNgay}&maSuat=${sc.maSuat}&step=2"
                                                       class="showtime-btn-pill ${isSuatActive ? 'active' : ''}"
                                                       title="Phòng: ${sc.phongChieu.tenPhong} - Định dạng: ${sc.dinhDang}">
                                                        <strong>${sc.gioBatDau.toString().substring(0, 5)}</strong>
                                                        <span class="sc-room">
                                                            • <c:choose>
                                                                <c:when test="${sc.dinhDang == 'IMAX' || sc.phongChieu.maPhong == '4'}">IMAX</c:when>
                                                                <c:otherwise>${sc.phongChieu.tenPhong} (${sc.dinhDang})</c:otherwise>
                                                            </c:choose>
                                                        </span>
                                                    </a>
                                                </c:otherwise>
                                            </c:choose>
                                        </c:forEach>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
                <div id="posMoviePagination" style="display:flex; justify-content:space-between; align-items:center; padding:10px 14px; background:#f8fafc; border-top:1px solid #e2e8f0; font-size:12.5px; color:#475569;"></div>
            </div>
            <script>
                (function() {
                    const rows = Array.from(document.querySelectorAll('#posMovieTable tbody .pos-movie-row'));
                    const pageSize = 5;
                    let curPage = 1;
                    const totalPages = Math.max(1, Math.ceil(rows.length / pageSize));

                    function renderPosMoviePage(p) {
                        curPage = Math.max(1, Math.min(p, totalPages));
                        const start = (curPage - 1) * pageSize;
                        const end = start + pageSize;
                        rows.forEach((r, idx) => {
                            r.style.display = (idx >= start && idx < end) ? '' : 'none';
                        });
                        const pag = document.getElementById('posMoviePagination');
                        if (!pag) return;
                        if (rows.length <= pageSize) {
                            pag.innerHTML = '<span>Hiển thị tất cả <strong>' + rows.length + '</strong> phim trong ngày</span>';
                            return;
                        }
                        let btns = '';
                        for (let i = 1; i <= totalPages; i++) {
                            const activeStyle = i === curPage
                                ? 'background:#e11d48; color:#fff; border-color:#e11d48;'
                                : 'background:#fff; color:#334155; border-color:#cbd5e1;';
                            btns += '<button type="button" data-p="' + i + '" style="padding:4px 10px; border-radius:6px; border:1px solid; font-weight:700; cursor:pointer; ' + activeStyle + '">' + i + '</button>';
                        }
                        pag.innerHTML = '<span>Trang <strong>' + curPage + '/' + totalPages + '</strong> (Tổng ' + rows.length + ' phim)</span>'
                            + '<div style="display:flex; gap:6px;">' + btns + '</div>';
                        pag.querySelectorAll('button[data-p]').forEach(b => {
                            b.addEventListener('click', () => renderPosMoviePage(parseInt(b.getAttribute('data-p'), 10)));
                        });
                    }
                    renderPosMoviePage(1);
                })();
            </script>
        </c:otherwise>
    </c:choose>
</div>
