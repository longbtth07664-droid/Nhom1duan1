/* ============================================================================
 * FILE: assets/js/theloai.js
 * MỤC ĐÍCH: Xử lý tương tác giao diện cho module Quản lí thể loại (the-loai/view.jsp)
 * ============================================================================ */

/**
 * Mở pop-up "Thêm thể loại" (#addTheLoaiModal), reset trắng dữ liệu cũ và ẩn thông báo lỗi cũ.
 */
function openAddTheLoai() {
    const tenInput = document.getElementById('addTenTheLoai');
    const errBox = document.getElementById('addTheLoaiError');
    if (tenInput) tenInput.value = '';
    if (errBox) errBox.style.display = 'none';
    openModal('addTheLoaiModal');
    if (tenInput) tenInput.focus();
}

/**
 * Mở pop-up "Sửa thể loại" (#editTheLoaiModal) và tự điền sẵn Mã + Tên từ dòng vừa bấm.
 */
function openEditTheLoaiFromBtn(btn) {
    const ma = btn.getAttribute('data-ma') || '';
    const ten = btn.getAttribute('data-ten') || '';
    const maInput = document.getElementById('editMaTheLoai');
    const tenInput = document.getElementById('editTenTheLoai');
    const errBox = document.getElementById('editTheLoaiError');
    if (maInput) maInput.value = ma;
    if (tenInput) tenInput.value = ten;
    if (errBox) errBox.style.display = 'none';
    openModal('editTheLoaiModal');
    if (tenInput) tenInput.focus();
}

/**
 * Mở pop-up "Chi tiết thể loại" (#detailTheLoaiModal) và hiển thị Mã + Tên của dòng vừa bấm.
 */
function openDetailTheLoaiFromBtn(btn) {
    const ma = btn.getAttribute('data-ma') || '';
    const ten = btn.getAttribute('data-ten') || '';
    const maText = document.getElementById('detailMaTheLoai');
    const tenText = document.getElementById('detailTenTheLoai');
    if (maText) maText.textContent = ma;
    if (tenText) tenText.textContent = ten;
    openModal('detailTheLoaiModal');
}
