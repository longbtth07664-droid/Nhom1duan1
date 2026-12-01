-- Bổ sung cấu hình định dạng theo loại phòng. Chỉ đặt mặc định khi tạo bảng lần đầu.
SET XACT_ABORT ON;
-- Bắt đầu giao dịch để tạo bảng và nạp dữ liệu cùng lúc.
BEGIN TRANSACTION;

-- Chỉ tạo bảng và nạp mặc định trong lần chạy đầu tiên.
IF OBJECT_ID(N'dbo.LoaiPhong_DinhDang', N'U') IS NULL
BEGIN
    -- Tạo bảng lưu các định dạng chiếu được cấu hình cho từng loại phòng.
    CREATE TABLE dbo.LoaiPhong_DinhDang (
        -- Lưu mã loại phòng của bản ghi.
        MaLoaiPhong VARCHAR(50) NOT NULL,
        -- Lưu mã định dạng của bản ghi.
        MaDinhDang INT NOT NULL,
        -- Đặt khóa chính để nhận diện duy nhất bản ghi.
        CONSTRAINT PK_LoaiPhong_DinhDang PRIMARY KEY (MaLoaiPhong, MaDinhDang),
        -- Giữ liên kết hợp lệ với bảng được tham chiếu.
        CONSTRAINT FK_LPDD_LoaiPhong FOREIGN KEY (MaLoaiPhong) REFERENCES dbo.LoaiPhong(MaLoaiPhong) ON DELETE CASCADE,
        CONSTRAINT FK_LPDD_DinhDang FOREIGN KEY (MaDinhDang) REFERENCES dbo.DinhDang(MaDinhDang) ON DELETE CASCADE
    );

    -- Nạp dữ liệu cho các định dạng chiếu được cấu hình cho từng loại phòng.
    INSERT INTO dbo.LoaiPhong_DinhDang (MaLoaiPhong, MaDinhDang)
    -- Ghép mã loại phòng với mã định dạng phù hợp.
    SELECT lp.MaLoaiPhong, dd.MaDinhDang
    FROM dbo.LoaiPhong lp
    -- Đối chiếu mọi loại phòng với danh mục định dạng hiện có.
    CROSS JOIN dbo.DinhDang dd
    -- Chuẩn hóa mã loại phòng và tên định dạng trước khi so sánh.
    CROSS APPLY (VALUES (UPPER(LTRIM(RTRIM(lp.MaLoaiPhong))), UPPER(LTRIM(RTRIM(dd.TenDinhDang))))) n(Loai, DinhDang)
    -- Giới hạn dữ liệu khởi tạo theo công nghệ của từng loại phòng.
    WHERE (n.Loai IN ('3D_ROOM', '3D') AND n.DinhDang IN ('2D', '3D'))
       OR (n.Loai = 'IMAX' AND n.DinhDang IN ('IMAX', 'IMAX 2D', 'IMAX 3D'))
       OR (n.Loai = '4DX' AND n.DinhDang IN ('4DX', '4DX 2D', '4DX 3D'))
       OR (n.Loai = 'SCREENX' AND n.DinhDang IN ('SCREENX', 'SCREENX 2D'))
       OR (n.Loai NOT IN ('3D_ROOM', '3D', 'IMAX', '4DX', 'SCREENX') AND n.DinhDang = '2D');
END;

-- Xác nhận các thay đổi của migration.
COMMIT TRANSACTION;
