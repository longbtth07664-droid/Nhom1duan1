/* ============================================================================
 * FILE: assets/js/ghe.js
 * MỤC ĐÍCH: Xử lý tương tác sơ đồ ghế, popup sửa ghế và quản lý thêm/sửa/xóa loại ghế.
 * ============================================================================ */

// Mở popup chi tiết & sửa ghế từ phần tử DOM
function openSeatDetailModalFromEl(el) {
    // Kiểm tra điều kiện về phần tử giao diện.
    if (!el) return;
    // Lấy mã ghế từ dữ liệu của nút được bấm.
    const maGhe = el.getAttribute('data-maghe') || '';
    // Lấy tên ghế từ dữ liệu của nút được bấm.
    const tenGhe = el.getAttribute('data-tenghe') || '';
    // Lấy mã loại từ dữ liệu của nút được bấm.
    const maLoai = el.getAttribute('data-maloai') || '';
    // Lấy hạng từ dữ liệu của nút được bấm.
    const hang = el.getAttribute('data-hang') || '';
    // Lấy số ghế từ dữ liệu của nút được bấm.
    const so = el.getAttribute('data-so') || '';
    // Lấy trạng thái từ dữ liệu của nút được bấm.
    const trangThai = el.getAttribute('data-trangthai') || 'Hoạt động';
    // Gọi hàm để đổi trạng thái của hộp thoại.
    openSeatDetailModal(maGhe, tenGhe, maLoai, hang, so, trangThai);
}

// Mở popup chi tiết và sửa ghế khi người dùng click vào một ô ghế trên sơ đồ
function openSeatDetailModal(maGhe, tenGhe, maLoai, hang, so, trangThai) {
    try {
        // Tạo hàm điền giá trị vào phần tử nếu phần tử tồn tại.
        const setVal = function(id, val) {
            // Tìm phần tử hiển thị phần tử giao diện.
            const el = document.getElementById(id);
            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (el) el.value = (val !== undefined && val !== null) ? val : '';
        };
        // Tạo hàm điền giá trị vào phần tử nếu phần tử tồn tại.
        const setText = function(id, txt) {
            // Tìm phần tử hiển thị phần tử giao diện.
            const el = document.getElementById(id);
            // Kiểm tra dữ liệu có tồn tại trước khi tiếp tục.
            if (el) el.innerText = (txt !== undefined && txt !== null) ? txt : '';
        };

        setVal('editMaGhe', maGhe);
        setText('editTenGheTitle', tenGhe);
        setVal('editHangGhe', uppercaseSeatRow(hang));
        setVal('editSoGhe', so);
        setVal('editMaLoaiGhe', maLoai);
        setVal('editTrangThai', trangThai);
        setVal('deleteMaGhe', maGhe);

        // Gọi hàm để đổi trạng thái của hộp thoại.
        openModal('seatDetailModal');
    } catch (err) {
        console.error('Lỗi khi mở modal chi tiết ghế:', err);
    }
}

// Đổ dữ liệu của loại ghế lên form để chuẩn bị cập nhật thông tin
function startEditLoaiGhe(btn) {
    // Lấy mã từ dữ liệu của nút được bấm.
    const ma = btn.getAttribute('data-ma');
    // Lấy tên từ dữ liệu của nút được bấm.
    const ten = btn.getAttribute('data-ten');
    // Lấy phụ thu từ dữ liệu của nút được bấm.
    const phuthu = btn.getAttribute('data-phuthu');

    // Điền mã loại ghế trong hộp thoại.
    document.getElementById('lgMaLoaiGhe').value = ma;
    // Điền tên loại ghế trong hộp thoại.
    document.getElementById('lgTenLoaiGhe').value = ten;
    // Điền phụ thu loại ghế trong hộp thoại.
    document.getElementById('lgPhuThu').value = phuthu;

    // Điền nội dung cho phần tử giao diện.
    document.getElementById('lgFormTitle').innerText = '✎ Cập nhật loại ghế [#' + ma + ' - ' + ten + ']';
    document.getElementById('lgBtnSubmit').innerText = 'Cập nhật';
    // Ẩn hoặc hiện phần tử theo trạng thái hiện tại.
    document.getElementById('lgBtnCancel').style.display = 'inline-block';

    // Tìm phần tử hiển thị biểu mẫu.
    const form = document.getElementById('loaiGheForm');
    // Lấy đường dẫn gốc ứng dụng từ dữ liệu của nút được bấm.
    const ctx = form.getAttribute('data-context');
    // Đổi đường dẫn nhận dữ liệu khi biểu mẫu được gửi.
    form.action = ctx + '/ghe/loai-ghe-update';
}

// Hủy chế độ chỉnh sửa loại ghế và đặt form trở lại trạng thái thêm mới
function cancelEditLoaiGhe() {
    // Xóa mã loại ghế trong hộp thoại.
    document.getElementById('lgMaLoaiGhe').value = '';
    // Xóa tên loại ghế trong hộp thoại.
    document.getElementById('lgTenLoaiGhe').value = '';
    // Điền phụ thu loại ghế trong hộp thoại.
    document.getElementById('lgPhuThu').value = '0';

    // Điền nội dung cho phần tử giao diện.
    document.getElementById('lgFormTitle').innerText = '+ Thêm loại ghế mới';
    document.getElementById('lgBtnSubmit').innerText = 'Thêm';
    // Ẩn hoặc hiện phần tử theo trạng thái hiện tại.
    document.getElementById('lgBtnCancel').style.display = 'none';

    // Tìm phần tử hiển thị biểu mẫu.
    const form = document.getElementById('loaiGheForm');
    // Lấy đường dẫn gốc ứng dụng từ dữ liệu của nút được bấm.
    const ctx = form.getAttribute('data-context');
    // Đổi đường dẫn nhận dữ liệu khi biểu mẫu được gửi.
    form.action = ctx + '/ghe/loai-ghe-add';
}

// Viết hoa chữ ASCII. Mẫu A–Z của form sẽ báo lỗi cho ký tự còn lại.
function uppercaseSeatRow(value) {
    return value.replace(/[a-z]/g, letter => letter.toUpperCase());
}

document.querySelectorAll('input[name="hangGhe"]').forEach(function(input) {
    input.addEventListener('input', function() {
        input.value = uppercaseSeatRow(input.value);
    });
});

// Tìm phòng theo tên hoặc mã, cho phép nhập tiếng Việt có dấu hoặc không dấu.
const roomPicker = document.getElementById('roomPicker');
if (roomPicker) {
    const search = document.getElementById('roomSearch');
    const empty = document.getElementById('roomSearchEmpty');
    const options = roomPicker.querySelectorAll('.room-option');
    const summary = roomPicker.querySelector('summary');
    const normalize = value => value.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/đ/g, 'd').trim();

    // Hiện những phòng khớp tất cả từ khóa.
    search.addEventListener('input', function() {
        const words = normalize(search.value).split(/\s+/);
        let hasMatch = false;
        options.forEach(function(option) {
            const room = normalize(option.dataset.roomCode + ' ' + option.textContent);
            option.hidden = !words.every(word => room.includes(word));
            hasMatch = hasMatch || !option.hidden;
        });
        empty.hidden = hasMatch;
    });

    // Đưa con trỏ vào ô tìm khi mở và trả tiêu điểm về nút chọn phòng khi nhấn Esc.
    roomPicker.addEventListener('toggle', function() {
        if (roomPicker.open) search.focus();
    });
    roomPicker.addEventListener('keydown', function(event) {
        if (event.key === 'Escape' && roomPicker.open) {
            roomPicker.open = false;
            summary.focus();
        }
    });
    document.addEventListener('click', function(event) {
        if (!roomPicker.contains(event.target)) roomPicker.open = false;
    });
}
