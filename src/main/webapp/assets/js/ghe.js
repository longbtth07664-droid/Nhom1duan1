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
    // Lấy giá từ dữ liệu của nút được bấm.
    const gia = el.getAttribute('data-gia') || '';
    // Gọi hàm để đổi trạng thái của hộp thoại.
    openSeatDetailModal(maGhe, tenGhe, maLoai, hang, so, trangThai, gia);
}

// Mở popup chi tiết và sửa ghế khi người dùng click vào một ô ghế trên sơ đồ
function openSeatDetailModal(maGhe, tenGhe, maLoai, hang, so, trangThai, gia) {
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
        setVal('editHangGhe', hang);
        setVal('editSoGhe', so);
        setVal('editMaLoaiGhe', maLoai);
        setVal('editTrangThai', trangThai);
        setVal('editGia', gia);
        setVal('deleteMaGhe', maGhe);

        // Gọi hàm để đổi trạng thái của hộp thoại.
        openModalDialog('seatDetailModal');
    } catch (err) {
        console.error('Lỗi khi mở modal chi tiết ghế:', err);
    }
}

// Mở popup để thêm mới một ghế lẻ vào phòng chiếu hiện tại
function openAddSeatModal() {
    // Gọi hàm để đổi trạng thái của hộp thoại.
    openModalDialog('addSeatModal');
}

// Mở popup Quản lý danh sách, thêm, sửa, xóa loại ghế
function openLoaiGheModal() {
    // Gọi hàm để đổi trạng thái của hộp thoại.
    openModalDialog('loaiGheModal');
}

// Mở một popup modal bằng cách thêm class open vào modal-backdrop
function openModalDialog(modalId) {
    // Tìm phần tử hiển thị hộp thoại.
    const modal = document.getElementById(modalId);
    // Kiểm tra điều kiện về hộp thoại.
    if (modal) {
        // Ẩn hoặc hiện phần tử theo trạng thái hiện tại.
        modal.style.display = 'flex';
        // Hiển thị hộp thoại bằng lớp trạng thái mở.
        modal.classList.add('open');
    }
}

// Đóng popup modal bằng cách gỡ bỏ class open khỏi modal-backdrop
function closeModalDialog(modalId) {
    // Tìm phần tử hiển thị hộp thoại.
    const modal = document.getElementById(modalId);
    // Kiểm tra điều kiện về hộp thoại.
    if (modal) {
        // Ẩn hoặc hiện phần tử theo trạng thái hiện tại.
        modal.style.display = 'none';
        // Ẩn hộp thoại bằng cách bỏ lớp trạng thái mở.
        modal.classList.remove('open');
    }
}

// Chuyển hướng xem sơ đồ ghế của phòng chiếu khi chọn từ menu thả xuống
function changeRoomFilter(selectEl) {
    // Lưu mã phòng để dùng trong thao tác hiện tại.
    const maPhong = selectEl.value;
    // Kiểm tra điều kiện về mã phòng.
    if (maPhong) {
        // Chuyển trang và giữ tham số phòng đã chọn.
        window.location.href = selectEl.getAttribute('data-context') + '/ghe?maPhong=' + encodeURIComponent(maPhong);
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

// Tự động đóng popup khi người dùng click chuột vào vùng nền tối bên ngoài hộp thoại
document.addEventListener('click', function(e) {
    if (e.target && e.target.classList && e.target.classList.contains('modal-backdrop')) {
        closeModalDialog(e.target.id);
    }
}, true);

// Tự động đóng popup đang mở khi người dùng nhấn phím Esc trên bàn phím
document.addEventListener('keydown', function(e) {
    if (e.key === 'Escape' || e.keyCode === 27) {
        document.querySelectorAll('.modal-backdrop').forEach(function(m) {
            closeModalDialog(m.id);
        });
    }
}, true);
