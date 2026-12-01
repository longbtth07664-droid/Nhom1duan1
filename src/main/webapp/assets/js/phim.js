/* ============================================================================
 * FILE: assets/js/phim.js
 * MỤC ĐÍCH: Xử lý tương tác giao diện cho module Quản lí phim (phim/view.jsp)
 * ============================================================================ */

/**
 * Dừng phát video/iframe trailer khi đóng pop-up Chi tiết phim để tránh phát ngầm.
 */
function stopDetailMedia() {
    const trailerBox = document.getElementById('detailTrailer');
    if (trailerBox) {
        trailerBox.innerHTML = '';
    }
}

/**
 * Mở pop-up "Thêm phim" (#addPhimModal), reset sạch dữ liệu và bỏ tick thể loại/định dạng.
 */
function openAddPhim() {
    const ids = [
        'addTenPhim', 'addThoiLuong', 'addNgayKhoiChieu', 'addNgayKetThuc',
        'addDaoDien', 'addDienVien', 'addQuocGia', 'addPoster', 'addTrailer', 'addMoTa'
    ];
    ids.forEach((id) => {
        const el = document.getElementById(id);
        if (el) el.value = '';
    });

    const doTuoi = document.getElementById('addDoTuoi');
    if (doTuoi) doTuoi.value = 'P';

    const trangThai = document.getElementById('addTrangThai');
    if (trangThai) trangThai.value = 'Đang chiếu';

    document.querySelectorAll('#addPhimModal input[name="maTheLoais"]').forEach((cb) => {
        cb.checked = false;
    });

    // Mặc định tự động tích chọn định dạng 2D khi thêm phim mới
    const ddCbs = document.querySelectorAll('#addPhimModal input[name="maDinhDangs"]');
    let has2D = false;
    ddCbs.forEach((cb) => {
        const label = cb.closest('label');
        const text = label ? label.textContent.trim().toUpperCase() : '';
        if (text.includes('2D')) {
            cb.checked = true;
            has2D = true;
        } else {
            cb.checked = false;
        }
    });
    // Nếu không có định dạng nào tên 2D thì tích ô đầu tiên
    if (!has2D && ddCbs.length > 0) {
        ddCbs[0].checked = true;
    }

    const errBox = document.getElementById('addPhimError');
    if (errBox) errBox.style.display = 'none';

    openModal('addPhimModal');
    const tenInput = document.getElementById('addTenPhim');
    if (tenInput) tenInput.focus();
}

/**
 * Mở pop-up "Sửa phim" (#editPhimModal) và điền sẵn toàn bộ thông tin từ thẻ phim vừa bấm.
 */
function openEditPhimFromBtn(btn) {
    const map = {
        editMaPhim: 'data-ma',
        editTenPhim: 'data-ten',
        editThoiLuong: 'data-thoiluong',
        editNgayKhoiChieu: 'data-khoichieu',
        editNgayKetThuc: 'data-ketthuc',
        editDaoDien: 'data-daodien',
        editDienVien: 'data-dienvien',
        editDoTuoi: 'data-dotuoi',
        editQuocGia: 'data-quocgia',
        editTrangThai: 'data-trangthai',
        editPoster: 'data-poster',
        editTrailer: 'data-trailer',
        editMoTa: 'data-mota'
    };

    Object.keys(map).forEach((elId) => {
        const el = document.getElementById(elId);
        if (!el) return;
        const val = btn.getAttribute(map[elId]) || '';
        if (elId === 'editDoTuoi') {
            el.value = val || 'P';
        } else if (elId === 'editTrangThai') {
            el.value = val || 'Đang chiếu';
        } else {
            el.value = val;
        }
    });

    const maTheLoais = (btn.getAttribute('data-matheloais') || '').split(',').map((s) => s.trim()).filter(Boolean);
    document.querySelectorAll('#editPhimModal input[name="maTheLoais"]').forEach((cb) => {
        cb.checked = maTheLoais.includes(cb.value);
    });

    const maDinhDangs = (btn.getAttribute('data-madinhdangs') || '').split(',').map((s) => s.trim()).filter(Boolean);
    document.querySelectorAll('#editPhimModal input[name="maDinhDangs"]').forEach((cb) => {
        cb.checked = maDinhDangs.includes(cb.value);
    });

    const errBox = document.getElementById('editPhimError');
    if (errBox) errBox.style.display = 'none';

    openModal('editPhimModal');
    const tenInput = document.getElementById('editTenPhim');
    if (tenInput) tenInput.focus();
}

/**
 * Chuẩn hóa đường dẫn media (nhận cả link http/https lẫn tên file đặt trong thư mục assets).
 */
function resolveMediaUrl(raw, localFolder, ctx) {
    if (!raw) return '';
    if (/^https?:\/\//i.test(raw) || raw.startsWith('/')) {
        return raw;
    }
    return `${ctx}/assets/${localFolder}/${raw}`;
}

/**
 * Tách link YouTube thành link nhúng iframe nếu người dùng nhập link YouTube.
 */
function toYoutubeEmbedUrl(url) {
    const match = url.match(/(?:youtube\.com\/(?:watch\?v=|shorts\/|embed\/)|youtu\.be\/)([A-Za-z0-9_-]{11})/);
    return match ? `https://www.youtube.com/embed/${match[1]}` : null;
}

/**
 * Hiển thị hình ảnh Poster trong pop-up Chi tiết phim (có xử lý khi chưa có hoặc lỗi ảnh).
 */
function renderDetailPoster(container, rawPoster, ctx) {
    if (!container) return;
    container.innerHTML = '';
    if (!rawPoster) {
        container.innerHTML = '<div class="detail-media-fallback">Chưa cập nhật poster</div>';
        return;
    }
    const img = document.createElement('img');
    img.className = 'detail-media-img';
    img.src = resolveMediaUrl(rawPoster, 'images', ctx);
    img.alt = 'Poster phim';
    img.onerror = () => {
        container.innerHTML = '';
        const fb = document.createElement('div');
        fb.className = 'detail-media-fallback';
        fb.textContent = `Không tìm thấy ảnh poster (${rawPoster})`;
        container.appendChild(fb);
    };
    container.appendChild(img);
}

/**
 * Hiển thị trình phát Video Trailer (hỗ trợ cả file .mp4/.webm lẫn link YouTube) trong pop-up Chi tiết phim.
 */
function renderDetailTrailer(container, rawTrailer, ctx) {
    if (!container) return;
    container.innerHTML = '';
    if (!rawTrailer) {
        container.innerHTML = '<div class="detail-media-fallback">Chưa cập nhật trailer</div>';
        return;
    }

    const ytUrl = toYoutubeEmbedUrl(rawTrailer);
    if (ytUrl) {
        const iframe = document.createElement('iframe');
        iframe.className = 'detail-media-video';
        iframe.src = ytUrl;
        iframe.title = 'Trailer phim';
        iframe.allow = 'accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture';
        iframe.allowFullscreen = true;
        container.appendChild(iframe);
        return;
    }

    const video = document.createElement('video');
    video.className = 'detail-media-video';
    video.controls = true;
    video.preload = 'metadata';

    const showFallback = () => {
        container.innerHTML = '';
        const fb = document.createElement('div');
        fb.className = 'detail-media-fallback';
        fb.textContent = `Chưa có file video trailer (${rawTrailer})`;
        container.appendChild(fb);
    };

    video.onerror = showFallback;
    const source = document.createElement('source');
    source.src = resolveMediaUrl(rawTrailer, 'videos', ctx);
    source.onerror = showFallback;
    video.appendChild(source);
    container.appendChild(video);
}

/**
 * Mở pop-up "Chi tiết phim" (#detailPhimModal) để xem đầy đủ thông tin phim vừa bấm.
 */
function openDetailPhimFromBtn(btn) {
    const map = {
        detailMaPhim: 'data-ma',
        detailTenPhim: 'data-ten',
        detailTheLoai: 'data-tentheloais',
        detailDinhDang: 'data-tendinhdangs',
        detailThoiLuong: 'data-thoiluong-text',
        detailNgayKhoiChieu: 'data-khoichieu',
        detailNgayKetThuc: 'data-ketthuc',
        detailDoTuoi: 'data-dotuoi',
        detailQuocGia: 'data-quocgia',
        detailTrangThai: 'data-trangthai',
        detailDaoDien: 'data-daodien',
        detailDienVien: 'data-dienvien',
        detailMoTa: 'data-mota'
    };

    Object.keys(map).forEach((elId) => {
        const el = document.getElementById(elId);
        if (el) {
            const val = btn.getAttribute(map[elId]) || '';
            el.textContent = val !== '' ? val : 'Chưa cập nhật';
        }
    });

    const modal = document.getElementById('detailPhimModal');
    const ctx = modal ? (modal.getAttribute('data-ctx') || '') : '';
    renderDetailPoster(document.getElementById('detailPoster'), (btn.getAttribute('data-poster') || '').trim(), ctx);
    renderDetailTrailer(document.getElementById('detailTrailer'), (btn.getAttribute('data-trailer') || '').trim(), ctx);

    openModal('detailPhimModal');
}

/**
 * Kiểm tra dữ liệu phim trước khi gửi form (bắt buộc chọn ít nhất 1 định dạng chiếu).
 */
function validatePhimForm(form) {
    const checkedFormats = form.querySelectorAll('input[name="maDinhDangs"]:checked');
    if (checkedFormats.length === 0) {
        alert('Vui lòng chọn ít nhất 1 định dạng chiếu cho phim (ví dụ: 2D)!');
        return false;
    }
    return true;
}
