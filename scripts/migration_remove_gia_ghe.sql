-- ============================================================================
-- MIGRATION: Xóa cột Gia khỏi bảng Ghe
-- Lý do: Giá vé được tính từ LoaiGhe.PhuThu + giá cơ sở LoaiPhong
--         không lưu trực tiếp trên từng ghế nữa.
-- Chạy trên: QuanLyDatVeRapPhim
-- ============================================================================

USE QuanLyDatVeRapPhim;
GO

-- Xóa cột Gia nếu còn tồn tại
IF EXISTS (
    SELECT * FROM sys.columns
    WHERE object_id = OBJECT_ID('Ghe') AND name = 'Gia'
)
BEGIN
    ALTER TABLE Ghe DROP COLUMN Gia;
    PRINT N'Đã xóa cột Gia khỏi bảng Ghe.';
END
ELSE
BEGIN
    PRINT N'Cột Gia không tồn tại trong bảng Ghe, bỏ qua.';
END
GO
