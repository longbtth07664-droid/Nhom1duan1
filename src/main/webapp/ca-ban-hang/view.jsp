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
        .ca-stats-grid {
            display: grid;
            grid-template-columns: repeat(5, 1fr);
            gap: 14px;
            margin-bottom: 18px;
        }
        @media (max-width: 1150px) {
            .ca-stats-grid { grid-template-columns: repeat(2, 1fr); }
        }
        .ca-stat-card {
            background: #fff;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            padding: 14px 16px;
            box-shadow: 0 2px 6px rgba(15, 23, 42, 0.03);
        }
        .ca-stat-label {
            font-size: 11.5px;
            font-weight: 700;
            text-transform: uppercase;
            color: #64748b;
            margin-bottom: 6px;
        }
        .ca-stat-val {
            font-size: 20px;
            font-weight: 800;
            color: #0f172a;
        }
        .ca-stat-sub {
            font-size: 11.5px;
            color: #64748b;
            margin-top: 4px;
        }
        .ca-two-col {
            display: grid;
            grid-template-columns: 1.15fr 0.85fr;
            gap: 18px;
            margin-bottom: 18px;
        }
        @media (max-width: 980px) {
            .ca-two-col { grid-template-columns: 1fr; }
        }
        .ca-card {
            background: #fff;
            border: 1px solid #e2e8f0;
            border-radius: 14px;
            padding: 18px 20px;
            box-shadow: 0 2px 8px rgba(15, 23, 42, 0.03);
        }
        .ca-card-title {
            font-size: 14.5px;
            font-weight: 800;
            color: #0f172a;
            margin: 0 0 12px 0;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 8px;
        }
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
        .badge-ban { background: #e0f2fe; color: #0369a1; border: 1px solid #bae6fd; }
        .badge-thu { background: #dcfce7; color: #15803d; border: 1px solid #86efac; }
        .badge-chi { background: #fee2e2; color: #b91c1c; border: 1px solid #fecaca; }
        .preset-row {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
            margin: 8px 0 12px 0;
        }
        .preset-btn {
            border: 1px solid #cbd5e1;
            background: #f8fafc;
            color: #334155;
            font-size: 12px;
            font-weight: 700;
            padding: 5px 10px;
            border-radius: 8px;
            cursor: pointer;
        }
        .preset-btn:hover {
            border-color: #e11d48;
            color: #e11d48;
            background: #fff1f2;
        }
    </style>
</head>
<body>
<div class="app-shell">
    <c:choose>
        <c:when test="${sessionScope.userRole != 'QuanLy' && sessionScope.userRole != 'Quản lý'}">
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
                    <h2 style="margin:0; font-size:20px; font-weight:800; color:#0f172a;">QUẢN LÝ CA BÁN HÀNG &amp; THU CHI KÉT</h2>
                    <span style="font-size:12.5px; color:#64748b;">Mở ca đầu ngày, ghi nhận phiếu thu/chi, theo dõi tiền mặt két &amp; chốt ca</span>
                </div>
            </div>
            <div style="display:flex; align-items:center; gap:10px;">
                <c:if test="${caDangMo.banDuoc && !isManager}">
                    <a href="${pageContext.request.contextPath}/ban-ve" class="btn btn-pink btn-sm" style="text-decoration:none;">
                        <i class="fa-solid fa-ticket" style="margin-right:5px;"></i> Vào quầy bán vé (POS)
                    </a>
                </c:if>
            </div>
        </header>

        <main class="content-area" style="padding:18px 22px;">
            <c:if test="${not empty flashSuccess}">
                <div style="background:#dcfce7; border:1px solid #86efac; color:#166534; padding:12px 16px; border-radius:10px; margin-bottom:16px; font-weight:600;">
                    <i class="fa-solid fa-circle-check" style="margin-right:6px;"></i> <c:out value="${flashSuccess}"/>
                </div>
            </c:if>
            <c:if test="${not empty flashError}">
                <div style="background:#fee2e2; border:1px solid #fecaca; color:#991b1b; padding:12px 16px; border-radius:10px; margin-bottom:16px; font-weight:600;">
                    <i class="fa-solid fa-triangle-exclamation" style="margin-right:6px;"></i> <c:out value="${flashError}"/>
                </div>
            </c:if>

            <c:choose>
                <c:when test="${!migrationReady}">
                    <div class="ca-card" style="border-left:5px solid #e11d48;">
                        <h3 style="margin:0 0 8px 0; color:#9f1239;">Chưa cài đặt bảng Ca Bán Hàng trong SQL Server</h3>
                        <p style="margin:0; color:#475569; font-size:13.5px; line-height:1.6;">
                            Vui lòng mở SSMS, chọn database <strong>QuanLyDatVeRapPhim</strong> và chạy file script
                            <code>database/ca_ban_hang_migration.sql</code> trong thư mục dự án rồi tải lại trang.
                        </p>
                    </div>
                </c:when>

                <c:otherwise>
                    <!-- TRẠNG THÁI CA HIỆN TẠI HOẶC FORM MỞ CA -->
                    <c:choose>
                        <c:when test="${caDangMo == null}">
                            <div class="ca-card" style="margin-bottom:18px; border-top:4px solid #e11d48; max-width:640px;">
                                <div class="ca-card-title">
                                    <span><i class="fa-solid fa-door-open" style="color:#e11d48; margin-right:6px;"></i> Chưa có ca đang mở dành cho bạn</span>
                                    <span style="font-size:11.5px; background:#fef3c7; color:#b45309; padding:3px 10px; border-radius:999px;">Cần mở ca trước khi bán vé</span>
                                </div>
                                <c:choose>
                                    <c:when test="${isManager}">
                                        <form action="${pageContext.request.contextPath}/ca-ban-hang" method="post">
                                            <input type="hidden" name="action" value="moCa"><label>Nhân viên phụ trách két
                            <select name="maNhanVien" class="form-control" required>
                                <option value="">Chọn nhân viên</option>
                                <c:forEach items="${nhanVienList}" var="nv"><option value="${nv.key}"><c:out value="${nv.value}"/> (#${nv.key})</option></c:forEach>
                            </select></label>
                                            <div style="margin-bottom:12px;">
                                                <label style="font-size:12.5px; font-weight:700; color:#334155; display:block; margin-bottom:6px;">
                                                    CHỌN TÊN CA LÀM VIỆC *
                                                </label>
                                                <select name="tenCa" class="form-control" style="font-weight:700; height:40px;">
                                                    <option value="Ca Sáng" ${suggestedShiftName == 'Ca Sáng' ? 'selected' : ''}>Ca Sáng (07:00 – 12:00)</option>
                                                    <option value="Ca Chiều" ${suggestedShiftName == 'Ca Chiều' ? 'selected' : ''}>Ca Chiều (12:00 – 17:00)</option>
                                                    <option value="Ca Tối" ${suggestedShiftName == 'Ca Tối' ? 'selected' : ''}>Ca Tối (17:00 – Hết suất)</option>
                                                </select>
                                            </div>
                                            <label style="font-size:12.5px; font-weight:700; color:#334155; display:block; margin-bottom:6px;">
                                                SỐ TIỀN MẶT ĐẦU CA TRONG KÉT (VND) *
                                            </label>
                                            <c:if test="${lastClosedCa != null && lastClosedCa.tienThucDem != null}">
                                                <div style="font-size:12px; color:#0369a1; background:#f0f9ff; border:1px solid #bae6fd; padding:6px 10px; border-radius:8px; margin-bottom:8px;">
                                                    💡 Tiền thực đếm chốt ca gần nhất (<strong>#Ca${lastClosedCa.maCa} - ${lastClosedCa.tenCa}</strong>): <strong>${lastClosedCa.tienThucDemFormatted}</strong>
                                                </div>
                                            </c:if>
                                            <input type="number" id="inputTienDauCa" name="tienDauCa" min="0" step="1" required
                                                   class="form-control" style="font-size:18px; font-weight:800; height:44px;"
                                                   placeholder="VD: 1000000"
                                                   >
                                            <div class="preset-row">
                                                <button type="button" class="preset-btn" onclick="document.getElementById('inputTienDauCa').value=0">0 đ</button>
                                                <button type="button" class="preset-btn" onclick="document.getElementById('inputTienDauCa').value=500000">500.000 đ</button>
                                                <button type="button" class="preset-btn" onclick="document.getElementById('inputTienDauCa').value=1000000">1.000.000 đ</button>
                                                <button type="button" class="preset-btn" onclick="document.getElementById('inputTienDauCa').value=2000000">2.000.000 đ</button>
                                            </div>
                                            <button type="submit" class="btn btn-pink" style="padding:10px 20px; font-weight:700;">
                                                <i class="fa-solid fa-play" style="margin-right:6px;"></i> MỞ CA BÁN HÀNG NGAY
                                            </button>
                                        </form>
                                    </c:when>
                                    <c:otherwise>
                                        <div style="background:#fff7ed; border:1px solid #fed7aa; color:#9a3412; padding:12px; border-radius:8px; font-size:13px;">
                                            Tài khoản vai trò hiện tại (<strong><c:out value="${sessionScope.userRole}"/></strong>) không có quyền mở ca.
                                            Chỉ <strong>Quản lý</strong> mới được mở ca bán hàng.
                                        </div>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </c:when>

                        <c:otherwise>
                            <!-- HEADER CA ĐANG MỞ -->
                            <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px; background:#ecfdf5; border:1px solid #86efac; padding:12px 16px; border-radius:12px; margin-bottom:16px;">
                                <div style="display:flex; align-items:center; gap:10px; flex-wrap:wrap;">
                                    <span style="background:#16a34a; color:#fff; font-weight:800; font-size:12px; padding:4px 10px; border-radius:999px;"><c:out value="${caDangMo.trangThaiCa}"/> · <c:out value="${caDangMo.tenCa}"/> (#${caDangMo.maCa})</span>
                                    <span style="font-size:13.5px; color:#14532d;">
                                        Ngày KD: <strong>${caDangMo.ngayKinhDoanhFormatted}</strong> &bull;
                                        Mở lúc: <strong>${caDangMo.moLucVnFormatted}</strong> &bull;
                                        Nhân viên: <strong><c:out value="${caDangMo.tenNhanVien}"/></strong> · Người mở: <strong><c:out value="${caDangMo.tenNguoiMo}"/></strong>
                                    </span>
                                </div>
                                <span style="font-size:12.5px; color:#166534; font-weight:700;">
                                    HĐ lập trong ca: ${caDangMo.soHoaDonLap} &bull; HĐ đã thu: ${caDangMo.soHoaDonDaThu}
                                </span>
                            </div>

                            <!-- 5 THẺ SỐ LIỆU KÉT TIỀN MẶT -->
                            <div class="ca-stats-grid">
                                <div class="ca-stat-card">
                                    <div class="ca-stat-label">Tiền đầu ca</div>
                                    <div class="ca-stat-val">${caDangMo.tienDauCaFormatted}</div>
                                    <div class="ca-stat-sub">Tiền mặt bàn giao đầu ca</div>
                                </div>
                                <div class="ca-stat-card">
                                    <div class="ca-stat-label">Tiền mặt bán hàng</div>
                                    <div class="ca-stat-val" style="color:#0369a1;">+${caDangMo.tienMatHoaDonFormatted}</div>
                                    <div class="ca-stat-sub">QR/Thẻ (không vào két): <strong>${caDangMo.thuKhongTienMatFormatted}</strong></div>
                                </div>
                                <div class="ca-stat-card">
                                    <div class="ca-stat-label">Tổng phiếu THU</div>
                                    <div class="ca-stat-val" style="color:#15803d;">+${caDangMo.tongPhieuThuFormatted}</div>
                                    <div class="ca-stat-sub">Cọc đã đối trừ: <strong>${caDangMo.tienCocDaDoiTruFormatted}</strong></div>
                                </div>
                                <div class="ca-stat-card">
                                    <div class="ca-stat-label">Tổng phiếu CHI</div>
                                    <div class="ca-stat-val" style="color:#b91c1c;">-${caDangMo.tongPhieuChiFormatted}</div>
                                    <div class="ca-stat-sub">Chi vặt / nguyên liệu / hoàn cọc</div>
                                </div>
                                <div class="ca-stat-card" style="background:linear-gradient(135deg,#fff1f2,#ffe4e6); border-color:#fecdd3;">
                                    <div class="ca-stat-label" style="color:#9f1239;">Tiền két dự kiến</div>
                                    <div class="ca-stat-val" style="color:#e11d48;">${caDangMo.tienKetDuKienFormatted}</div>
                                    <div class="ca-stat-sub" style="color:#881337;">Đầu ca + Mặt bán + Thu − Chi</div>
                                </div>
                            </div>

                            <!-- LẬP PHIẾU THU/CHI & CHỐT CA -->
                            <div class="ca-two-col">
                                <!-- CỘT TRÁI: LẬP PHIẾU THU / CHI -->
                                <div class="ca-card">
                                    <div class="ca-card-title">
                                        <span><i class="fa-solid fa-file-invoice-dollar" style="color:#0284c7; margin-right:6px;"></i> Lập Phiếu Thu / Phiếu Chi (Tiền mặt)</span>
                                    </div>
                                    <c:choose>
                                        <c:when test="${caDangMo.banDuoc}">
                                            <form action="${pageContext.request.contextPath}/ca-ban-hang" method="post" onsubmit="return validatePhieuForm()">
                                                <input type="hidden" name="action" value="lapPhieu"><input type="hidden" name="maCa" value="${caDangMo.maCa}">
                                                <input type="hidden" name="maYeuCau" value="${requestUuid}">
                                                <div style="display:grid; grid-template-columns:1fr 1fr; gap:10px; margin-bottom:10px;">
                                                    <div>
                                                        <label style="font-size:12px; font-weight:700; color:#475569; display:block; margin-bottom:4px;">Loại phiếu *</label>
                                                        <select name="loai" id="phieuLoai" class="form-control" onchange="togglePhieuOptions()">
                                                            <option value="THU">PHIẾU THU (+ vào két)</option>
                                                            <option value="CHI">PHIẾU CHI (− khỏi két)</option>
                                                        </select>
                                                    </div>
                                                    <div>
                                                        <label style="font-size:12px; font-weight:700; color:#475569; display:block; margin-bottom:4px;">Số tiền (VND) *</label>
                                                        <input type="number" name="soTien" id="phieuSoTien" min="1" step="1" required class="form-control" placeholder="VD: 150000">
                                                    </div>
                                                </div>

                                                <div id="wrapLaTienCoc" style="margin-bottom:10px;">
                                                    <label style="display:inline-flex; align-items:center; gap:6px; font-size:12.5px; font-weight:600; color:#0f172a; cursor:pointer;">
                                                        <input type="checkbox" name="laTienCoc" value="1">
                                                        Đây là phiếu thu tiền cọc (sẽ đối trừ khi thu hóa đơn hoặc hoàn lại)
                                                    </label>
                                                </div>

                                                <div id="wrapHoanCoc" style="display:none; margin-bottom:10px;">
                                                    <label style="font-size:12px; font-weight:700; color:#475569; display:block; margin-bottom:4px;">Hoàn tiền cọc (tùy chọn)</label>
                                                    <select name="maPhieuCocHoan" id="maPhieuCocHoan" class="form-control" onchange="onSelectCocHoan()">
                                                        <option value="">-- Không phải hoàn cọc (Chi vặt / Mua nguyên liệu) --</option>
                                                        <c:forEach items="${phieuCocKhaDung}" var="coc">
                                                            <option value="${coc.maGiaoDich}" data-tien="${coc.soTien}" data-nd="<c:out value='${coc.noiDung}'/>">
                                                                #GD${coc.maGiaoDich} • ${coc.soTienFormatted} • <c:out value="${coc.noiDung}"/>
                                                            </option>
                                                        </c:forEach>
                                                    </select>
                                                </div>

                                                <div style="margin-bottom:12px;">
                                                    <label style="font-size:12px; font-weight:700; color:#475569; display:block; margin-bottom:4px;">Nội dung thu / chi *</label>
                                                    <input type="text" name="noiDung" id="phieuNoiDung" required maxlength="280" class="form-control"
                                                           placeholder="VD: Chi mua đá viên / Nộp thêm tiền lẻ / Thu cọc đặt vé...">
                                                </div>

                                                <button type="submit" class="btn btn-outline" style="font-weight:700; border-color:#0284c7; color:#0284c7;">
                                                    <i class="fa-solid fa-plus" style="margin-right:5px;"></i> ${isManager ? "Xác nhận thu/chi" : "Gửi đề nghị thu/chi"} · Ca #${caDangMo.maCa}
                                                </button>
                                            </form>
                                        </c:when>
                                        <c:otherwise>
                                            <div style="color:#64748b; font-size:13px;">Phiếu thu/chi được xử lý trong thời gian bán hàng.</div>
                                        </c:otherwise>
                                    </c:choose>
                                </div>

                                <div class="ca-card">
                                    <h3>Bàn giao két · Quầy 1</h3>
                                    <p><strong><c:out value="${caDangMo.trangThaiCa}"/></strong></p>
                                    <form method="post" action="${pageContext.request.contextPath}/ca-ban-hang">
                                    <input type="hidden" name="maCa" value="${caDangMo.maCa}">
                                    <c:choose>
                                        <c:when test="${!caDangMo.daNhan && isManager}">
                                            <label>Nhân viên phụ trách két
                            <select name="maNhanVien" class="form-control" required>
                                <option value="">Chọn nhân viên</option>
                                <c:forEach items="${nhanVienList}" var="nv"><option value="${nv.key}"><c:out value="${nv.value}"/> (#${nv.key})</option></c:forEach>
                            </select></label>
                                            <button class="btn btn-outline" name="action" value="phanCong">Cập nhật phân công</button>
                                        </c:when>
                                        <c:when test="${!caDangMo.daNhan}">
                                            <button class="btn btn-pink" name="action" value="nhan">Đã nhận ${caDangMo.tienDauCaFormatted} · Nhận ca</button>
                                        </c:when>
                                        <c:when test="${caDangMo.banDuoc && !isManager}">
                                            <button class="btn btn-pink" name="action" value="kiemDem">Ngừng bán và kiểm đếm</button>
                                        </c:when>
                                        <c:when test="${caDangMo.kiemDem && caDangMo.tienBaoCao == null && !isManager}">
                                            <label>Tiền thực đếm (đ)<input class="form-control" type="number" name="tienThucDem" min="0" step="1" required></label>
                                            <label>Lý do nếu lệch két<input class="form-control" name="ghiChu" maxlength="500"></label>
                                            <button class="btn btn-pink" name="action" value="baoCao">Gửi quản lý chốt ca</button>
                                        </c:when>
                                        <c:when test="${caDangMo.tienBaoCao != null}">
                                            <p>Thực đếm: ${caDangMo.tienBaoCao} đ · Chênh lệch: ${caDangMo.tienBaoCao - caDangMo.tienKetDuKien} đ</p>
                                            <p><c:out value="${caDangMo.lyDoLech}"/></p>
                                            <c:if test="${isManager}">
                                                <label>Tiền nộp quản lý (đ)<input class="form-control" type="number" name="tienNop" min="0" max="${caDangMo.tienBaoCao}" step="1" required></label>
                                                <p>Phần còn lại được ghi vào tiền bàn giao ca sau.</p>
                                                <button class="btn btn-pink" name="action" value="chot">Xác nhận chốt ca</button>
                                                <button class="btn btn-outline" formnovalidate name="action" value="demLai">Yêu cầu đếm lại</button>
                                            </c:if>
                                        </c:when>
                                        <c:otherwise>Chờ nhân viên gửi số kiểm đếm cuối ca.</c:otherwise>
                                    </c:choose>
                                    </form>
                                </div>
                            </div>
                            <div class="ca-card"><h3>Đề nghị thu/chi</h3>
                              <c:if test="${empty deNghiList}">Chưa có đề nghị.</c:if>
                              <c:forEach items="${deNghiList}" var="d">
                                <form method="post" action="${pageContext.request.contextPath}/ca-ban-hang"><input type="hidden" name="maCa" value="${caDangMo.maCa}">
                                  <input type="hidden" name="maYeuCau" value="${d.MaYeuCau}">
                                  ${d.Loai} · ${d.SoTien} đ · <c:out value="${d.NoiDung}"/> ·
                                  ${d.TrangThai == 'CHO' ? 'Chờ duyệt' : (d.TrangThai == 'DUYET' ? 'Đã duyệt' : 'Từ chối')}
                                  <c:if test="${isManager && d.TrangThai == 'CHO'}">
                                    <button name="action" value="duyet">Xác nhận đã thu/chi</button>
                                    <button name="action" value="tuChoi">Từ chối</button>
                                  </c:if>
                                </form>
                              </c:forEach>
                            </div>
                        </c:otherwise>
                    </c:choose>

                    <c:if test="${caDangXem != null}">
                        <div class="ca-card">
                            <h3>Báo cáo ca #${caDangXem.maCa}</h3>
                            <p>${caDangXem.soHoaDonDaThu} hóa đơn đã thu · Tổng giá trị ${caDangXem.tongHoaDonDaThuFormatted}</p>
                            <p>Tiền mặt bán vé và combo: ${caDangXem.tienMatHoaDonFormatted} · QR/thẻ: ${caDangXem.thuKhongTienMatFormatted} · Cọc đã đối trừ: ${caDangXem.tienCocDaDoiTruFormatted}</p>
                            <p>Đơn lập trong ca hiện còn chờ thanh toán: <c:if test="${empty donCho}">0</c:if>
                                <c:forEach items="${donCho}" var="id" varStatus="row">#HD${id}${row.last ? '' : ', '}</c:forEach>
                            </p>
                        </div>
                    </c:if>
                    <!-- NHẬT KÝ GIAO DỊCH CỦA CA ĐANG XEM -->
                    <c:if test="${caDangXem != null}">
                        <div class="ca-card" style="margin-bottom:18px;">
                            <div class="ca-card-title">
                                <span>
                                    <i class="fa-solid fa-list-ul" style="color:#e11d48; margin-right:6px;"></i>
                                    Nhật ký giao dịch — Ca #${caDangXem.maCa} (${caDangXem.ngayKinhDoanhFormatted})
                                    <c:if test="${caDangXem.dangMo}">
                                        <span style="font-size:11px; background:#dcfce7; color:#15803d; padding:2px 8px; border-radius:999px; margin-left:6px;">${caDangXem.trangThaiCa}</span>
                                    </c:if>
                                </span>
                                <span style="font-size:12px; color:#64748b; font-weight:600;">Tổng ${giaoDichList.size()} giao dịch</span>
                            </div>
                            <div style="overflow-x:auto;">
                                <table class="custom-table" style="width:100%;">
                                    <thead>
                                    <tr>
                                        <th>Mã GD</th>
                                        <th>Thời gian</th>
                                        <th>Loại</th>
                                        <th>Phương thức / Nội dung</th>
                                        <th>Nhân viên</th>
                                        <th style="text-align:right;">Số tiền vào/ra két</th>
                                    </tr>
                                    </thead>
                                    <tbody>
                                    <c:choose>
                                        <c:when test="${empty giaoDichList}">
                                            <tr>
                                                <td colspan="6" style="text-align:center; padding:24px; color:#94a3b8;">Chưa có giao dịch nào trong ca này.</td>
                                            </tr>
                                        </c:when>
                                        <c:otherwise>
                                            <c:forEach items="${giaoDichList}" var="gd">
                                                <tr>
                                                    <td><strong>#GD${gd.maGiaoDich}</strong></td>
                                                    <td style="font-size:12px; color:#475569;">${gd.ghiLucVnFormatted}</td>
                                                    <td>
                                                        <c:choose>
                                                            <c:when test="${gd.loai == 'BAN'}"><span class="badge-loai badge-ban">Bán hàng</span></c:when>
                                                            <c:when test="${gd.loai == 'THU'}"><span class="badge-loai badge-thu">+ Thu${gd.laTienCoc ? ' (Cọc)' : ''}</span></c:when>
                                                            <c:otherwise><span class="badge-loai badge-chi">− Chi</span></c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                    <td>
                                                        <c:choose>
                                                            <c:when test="${gd.loai == 'BAN'}">
                                                                Hóa đơn <strong>#HD${gd.maDatVe}</strong> (${gd.phuongThuc})
                                                                <c:if test="${gd.maPhieuCoc != null}">
                                                                    <span style="font-size:11px; color:#b45309;">• Đã trừ cọc #GD${gd.maPhieuCoc}</span>
                                                                </c:if>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <c:out value="${gd.noiDung}"/>
                                                                <c:if test="${gd.maPhieuCoc != null}">
                                                                    <span style="font-size:11px; color:#b91c1c;">• Hoàn cọc #GD${gd.maPhieuCoc}</span>
                                                                </c:if>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                    <td><c:out value="${gd.tenNhanVien}"/></td>
                                                    <td style="text-align:right; font-weight:800;">
                                                        <c:choose>
                                                            <c:when test="${gd.loai == 'CHI'}">
                                                                <span style="color:#b91c1c;">-${gd.soTienFormatted}</span>
                                                            </c:when>
                                                            <c:when test="${gd.tienMat}">
                                                                <span style="color:#15803d;">+${gd.soTienFormatted}</span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span style="color:#64748b;" title="Thanh toán không tiền mặt (không vào két)">${gd.soTienFormatted} (CK/Thẻ)</span>
                                                            </c:otherwise>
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
                    </c:if>

                    <!-- LỊCH SỬ CÁC CA BÁN HÀNG -->
                    <div class="ca-card">
                        <div class="ca-card-title">
                            <span><i class="fa-solid fa-clock-rotate-left" style="color:#64748b; margin-right:6px;"></i> Lịch sử các ca bán hàng gần nhất</span>
                        </div>
                        <div style="overflow-x:auto;">
                            <table class="custom-table" style="width:100%;">
                                <thead>
                                <tr>
                                    <th>Ca</th>
                                    <th>Ngày KD</th>
                                    <th>Mở ca</th>
                                    <th>Chốt ca</th>
                                    <th>Đầu ca</th>
                                    <th>Mặt bán</th>
                                    <th>Thu / Chi</th>
                                    <th>Két dự kiến</th>
                                    <th>Thực đếm</th>
                                    <th>Chênh lệch</th>
                                    <th>Trạng thái</th>
                                </tr>
                                </thead>
                                <tbody>
                                <c:forEach items="${lichSuCa}" var="c">
                                    <tr>
                                        <td>
                                            <a href="${pageContext.request.contextPath}/ca-ban-hang?maCa=${c.maCa}" style="font-weight:800; color:#0284c7; text-decoration:none;">
                                                #Ca${c.maCa}
                                            </a>
                                            <div style="font-size:11px; color:#475569; font-weight:600;"><c:out value="${c.tenCa}"/> · <c:out value="${c.tenNhanVien}"/></div>
                                        </td>
                                        <td>${c.ngayKinhDoanhFormatted}</td>
                                        <td style="font-size:12px;">
                                            <div>${c.moLucVnFormatted}</div>
                                            <div style="color:#64748b;"><c:out value="${c.tenNguoiMo}"/></div>
                                        </td>
                                        <td style="font-size:12px;">
                                            <c:choose>
                                                <c:when test="${c.dangMo}"><span style="color:#94a3b8;">--</span></c:when>
                                                <c:otherwise>
                                                    <div>${c.chotLucVnFormatted}</div>
                                                    <div style="color:#64748b;"><c:out value="${c.tenNguoiChot}"/></div>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>${c.tienDauCaFormatted}</td>
                                        <td>${c.tienMatHoaDonFormatted}</td>
                                        <td style="font-size:12px;">
                                            <div style="color:#15803d;">+${c.tongPhieuThuFormatted}</div>
                                            <div style="color:#b91c1c;">-${c.tongPhieuChiFormatted}</div>
                                        </td>
                                        <td><strong>${c.tienKetDuKienFormatted}</strong></td>
                                        <td>${c.tienThucDemFormatted}<br>Nộp: ${c.tienNopFormatted}<br>Bàn giao: ${c.tienBanGiaoFormatted}<br><c:out value="${c.ghiChuChot}"/></td>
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
                                                <c:when test="${c.dangMo}">
                                                    <span class="badge-loai badge-thu">${c.trangThaiCa}</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge-loai" style="background:#f1f5f9; color:#475569; border:1px solid #cbd5e1;">Đã chốt</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                    </tr>
                                </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </c:otherwise>
            </c:choose>
        </main>
    </div>
</div>

<script>
    function togglePhieuOptions() {
        const loai = document.getElementById('phieuLoai').value;
        document.getElementById('wrapLaTienCoc').style.display = (loai === 'THU') ? 'block' : 'none';
        document.getElementById('wrapHoanCoc').style.display = (loai === 'CHI') ? 'block' : 'none';
    }

    function onSelectCocHoan() {
        const sel = document.getElementById('maPhieuCocHoan');
        const opt = sel.options[sel.selectedIndex];
        if (opt && opt.value) {
            const tien = opt.getAttribute('data-tien');
            const nd = opt.getAttribute('data-nd');
            if (tien) document.getElementById('phieuSoTien').value = parseFloat(tien);
            document.getElementById('phieuNoiDung').value = 'Hoàn tiền cọc #GD' + opt.value + (nd ? (' - ' + nd) : '');
        }
    }

    function validatePhieuForm() {
        const tien = parseFloat(document.getElementById('phieuSoTien').value);
        const nd = (document.getElementById('phieuNoiDung').value || '').trim();
        if (!tien || tien <= 0) {
            alert('Số tiền phải lớn hơn 0!');
            return false;
        }
        if (!nd) {
            alert('Vui lòng nhập nội dung phiếu thu/chi!');
            return false;
        }
        return true;
    }


</script>
</body>
</html>
