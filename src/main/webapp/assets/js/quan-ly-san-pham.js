// [SP-JS] Xử lý thao tác trên giao diện. Kiểm tra và lưu thật nằm ở Servlet/Repository.
// [SP-GOI-Y] Chọn loại Bắp thì đoạn nào tự điền đơn vị Hộp?
// goiYDonVi tra loại đang chọn trong units, rồi gán vào ô donViTinh trên cùng form.
function goiYDonVi(select) {
    var units = {"Bắp":"Hộp", "Bắp rang":"Hộp", "Nước có gas":"Ly", "Nước ngọt":"Ly", "Nước suối":"Chai", "Snack":"Gói", "Đồ ăn nóng":"Hộp"};
    select.form.elements.donViTinh.value = units[select.value] || "";
}
