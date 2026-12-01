/* ============================================================================
 * FILE: assets/js/khach-hang.js
 * MỤC ĐÍCH: Xử lý tương tác mở/đóng popup thêm, sửa, xem chi tiết và xác nhận xóa khách hàng.
 * ============================================================================ */

// Mở popup modal bằng cách thêm class open vào modal-backdrop
function openModalDialog(modalId) {
    // Tìm phần tử hiển thị hộp thoại.
    const modal = document.getElementById(modalId);
    // Kiểm tra điều kiện về hộp thoại.
    if (modal) {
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
        // Ẩn hộp thoại bằng cách bỏ lớp trạng thái mở.
        modal.classList.remove('open');
    }
}

// Mở popup thêm mới khách hàng và đặt lại các ô nhập liệu về trạng thái rỗng
function openAddModal() {
    // Tìm phần tử hiển thị thông báo lỗi.
    const err = document.getElementById('addErrorMsg');
    // Kiểm tra điều kiện về khối thông báo lỗi.
    if (err) err.style.display = 'none';

    // Xóa mã khách hàng trong hộp thoại.
    document.getElementById('addMaKH').value = '';
    // Xóa họ tên trong hộp thoại.
    document.getElementById('addHoTen').value = '';
    // Xóa số điện thoại trong hộp thoại.
    document.getElementById('addSdt').value = '';
    // Điền giới tính trong hộp thoại.
    document.getElementById('addGioiTinh').value = 'Nam';
    // Điền điểm tích lũy trong hộp thoại.
    document.getElementById('addDiem').value = '0';

    // Gọi hàm để đổi trạng thái của hộp thoại.
    openModalDialog('addKhachHangModal');
}

// Mở popup cập nhật và điền thông tin khách hàng từ các thuộc tính data của nút bấm
function openEditModal(btn) {
    // Tìm phần tử hiển thị thông báo lỗi.
    const err = document.getElementById('editErrorMsg');
    // Kiểm tra điều kiện về khối thông báo lỗi.
    if (err) err.style.display = 'none';

    // Lấy mã từ dữ liệu của nút được bấm.
    const ma = btn.getAttribute('data-ma') || '';
    // Lấy tên từ dữ liệu của nút được bấm.
    const ten = btn.getAttribute('data-ten') || '';
    // Lấy số điện thoại từ dữ liệu của nút được bấm.
    const sdt = btn.getAttribute('data-sdt') || '';
    // Lấy giới tính từ dữ liệu của nút được bấm.
    const gioitinh = btn.getAttribute('data-gioitinh') || 'Nam';
    // Lấy điểm tích lũy từ dữ liệu của nút được bấm.
    const diem = btn.getAttribute('data-diem') || '0';

    // Điền mã khách hàng trong hộp thoại.
    document.getElementById('editMaKH').value = ma;
    // Điền nội dung cho phần tử giao diện.
    document.getElementById('editMaKHTitle').innerText = ma;
    // Điền họ tên trong hộp thoại.
    document.getElementById('editHoTen').value = ten;
    // Điền số điện thoại trong hộp thoại.
    document.getElementById('editSdt').value = sdt;
    // Điền giới tính trong hộp thoại.
    document.getElementById('editGioiTinh').value = gioitinh;
    // Điền điểm tích lũy trong hộp thoại.
    document.getElementById('editDiem').value = diem;

    // Gọi hàm để đổi trạng thái của hộp thoại.
    openModalDialog('editKhachHangModal');
}

// Mở popup xem chi tiết khách hàng và hiển thị điểm cùng hạng thành viên
function openDetailModal(btn) {
    // Lấy mã từ dữ liệu của nút được bấm.
    const ma = btn.getAttribute('data-ma') || '';
    // Lấy tên từ dữ liệu của nút được bấm.
    const ten = btn.getAttribute('data-ten') || '';
    // Lấy số điện thoại từ dữ liệu của nút được bấm.
    const sdt = btn.getAttribute('data-sdt') || '';
    // Lấy giới tính từ dữ liệu của nút được bấm.
    const gioitinh = btn.getAttribute('data-gioitinh') || '';
    // Lấy điểm tích lũy từ dữ liệu của nút được bấm.
    const diem = parseInt(btn.getAttribute('data-diem') || '0');
    // Lấy hạng từ dữ liệu của nút được bấm.
    const hang = btn.getAttribute('data-hang') || 'Chuẩn';

    // Điền mã khách hàng trong hộp thoại.
    document.getElementById('detailMaKH').innerText = ma;
    // Điền họ tên trong hộp thoại.
    document.getElementById('detailHoTen').innerText = ten;
    // Điền số điện thoại trong hộp thoại.
    document.getElementById('detailSdt').innerText = sdt;
    // Điền giới tính trong hộp thoại.
    document.getElementById('detailGioiTinh').innerText = gioitinh;
    // Điền điểm tích lũy trong hộp thoại.
    document.getElementById('detailDiem').innerText = diem.toLocaleString('vi-VN') + ' điểm';
    // Điền hạng trong hộp thoại.
    document.getElementById('detailHang').innerText = hang;
    // Điền nội dung cho phần tử giao diện.
    document.getElementById('detailAvatar').innerText = ten ? ten.trim().charAt(0).toUpperCase() : 'KH';

    // Gọi hàm để đổi trạng thái của hộp thoại.
    openModalDialog('detailKhachHangModal');
}

// Tự động đóng popup khi người dùng click chuột vào vùng nền tối bên ngoài hộp thoại
window.addEventListener('click', function(e) {
    if (e.target.classList.contains('modal-backdrop') && e.target.classList.contains('open')) {
        e.target.classList.remove('open');
    }
});

// Tự động đóng popup đang mở khi người dùng nhấn phím Esc trên bàn phím
window.addEventListener('keydown', function(e) {
    if (e.key === 'Escape') {
        document.querySelectorAll('.modal-backdrop.open').forEach(function(m) {
            m.classList.remove('open');
        });
    }
});
