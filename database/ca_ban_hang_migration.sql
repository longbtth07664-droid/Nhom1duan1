-- CINEMAX | Migration ca bán hàng cho SQL Server 2016 SP1 trở lên.
-- Chọn database QuanLyDatVeRapPhim (hoặc CINEMAX) trong SSMS trước khi chạy toàn bộ file. Có thể chạy lại.
-- Ca nối với hóa đơn mới qua MaCaLap. Hóa đơn cũ được giữ nguyên.
-- Quầy vé dùng chung một két. Thu ngân hoặc quản lý mở ca và bán vé. Chỉ quản lý chốt ca.
-- Gọi thủ tục qua kết nối backend. MaTK lấy từ phiên đăng nhập đã xác thực.
-- Tạo một MaYeuCau cho mỗi phiếu thu/chi và dùng lại mã đó nếu gửi lại.
-- POS phải dùng cùng kết nối và giao dịch cho nghiệp vụ bên dưới.
-- 1. Trước khi ghi hóa đơn, gọi USP_Ca_Khoa với MaTK và MaCa đang thao tác.
-- 2. Khi lập đơn mới, gọi USP_Ca_GanHoaDon. Đơn chờ có thể được thu ở ca khác.
-- 3. Khi đã xác nhận nhận tiền, chuyển HoaDon sang Đã hoàn tất và gọi USP_Ca_ThuHoaDon
--    cho bản ghi ThanhToan còn Chờ xử lý. Thủ tục ghi SoTien và chuyển sang Thành công.
-- 4. Khi hoàn tiền mặt thật, lập phiếu CHI trong ca đang mở. Hoàn tiền cọc thì truyền MaPhieuCocHoan.
-- XACT_ABORT + THROW sẽ hủy giao dịch ghi nếu quy tắc ca không hợp lệ.

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET XACT_ABORT ON;
GO

IF OBJECT_ID(N'dbo.TaiKhoan', N'U') IS NULL
    OR OBJECT_ID(N'dbo.HoaDon', N'U') IS NULL
    OR OBJECT_ID(N'dbo.ThanhToan', N'U') IS NULL
    THROW 51000, N'Chọn database QuanLyDatVeRapPhim đã có TaiKhoan, HoaDon và ThanhToan.', 1;

BEGIN TRANSACTION;

IF OBJECT_ID(N'dbo.CaBanHang', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.CaBanHang (
        MaCa INT IDENTITY(1,1) CONSTRAINT PK_CaBanHang PRIMARY KEY,
        NgayKinhDoanh DATE NOT NULL,
        TenCa NVARCHAR(50) NULL,
        MoLucUtc DATETIME2(3) NOT NULL CONSTRAINT DF_CaBanHang_MoLuc DEFAULT SYSUTCDATETIME(),
        MaTKMo INT NOT NULL CONSTRAINT FK_CaBanHang_NguoiMo REFERENCES dbo.TaiKhoan(MaTK),
        TienDauCa DECIMAL(18,2) NOT NULL CONSTRAINT CK_CaBanHang_TienDau CHECK (TienDauCa >= 0),
        DangMo BIT NOT NULL CONSTRAINT DF_CaBanHang_DangMo DEFAULT 1,
        ChotLucUtc DATETIME2(3) NULL,
        MaTKChot INT NULL CONSTRAINT FK_CaBanHang_NguoiChot REFERENCES dbo.TaiKhoan(MaTK),
        TienThucDem DECIMAL(18,2) NULL CONSTRAINT CK_CaBanHang_TienDem CHECK (TienThucDem >= 0),
        GhiChuChot NVARCHAR(500) NULL,
        CONSTRAINT CK_CaBanHang_TrangThai CHECK (
            (DangMo = 1 AND ChotLucUtc IS NULL AND MaTKChot IS NULL AND TienThucDem IS NULL)
            OR (DangMo = 0 AND ChotLucUtc IS NOT NULL AND ChotLucUtc >= MoLucUtc
                AND MaTKChot IS NOT NULL AND TienThucDem IS NOT NULL)
        )
    );

    -- Mọi ca mở đều có DangMo = 1. Chỉ mục duy nhất chặn hai ca mở cùng lúc.
    CREATE UNIQUE INDEX UX_CaBanHang_MotCaMo ON dbo.CaBanHang(DangMo) WHERE DangMo = 1;
    CREATE INDEX IX_CaBanHang_Ngay ON dbo.CaBanHang(NgayKinhDoanh, MaCa);
END;

IF COL_LENGTH('dbo.CaBanHang', 'TenCa') IS NULL
    ALTER TABLE dbo.CaBanHang ADD TenCa NVARCHAR(50) NULL;

IF COL_LENGTH('dbo.CaBanHang','MaNhanVien') IS NULL
    ALTER TABLE dbo.CaBanHang ADD MaNhanVien INT NULL REFERENCES dbo.TaiKhoan(MaTK),
        NhanLucUtc DATETIME2(3) NULL, KiemDemLucUtc DATETIME2(3) NULL,
        TienBaoCao DECIMAL(18,2) NULL, LyDoLech NVARCHAR(500) NULL,
        TienNop DECIMAL(18,2) NULL;

IF OBJECT_ID(N'dbo.CaBanHang_NhanVien', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.CaBanHang_NhanVien (
        MaCa INT NOT NULL CONSTRAINT FK_CaBanHangNV_Ca REFERENCES dbo.CaBanHang(MaCa),
        MaTK INT NOT NULL CONSTRAINT FK_CaBanHangNV_TK REFERENCES dbo.TaiKhoan(MaTK),
        PhanCongLucUtc DATETIME2(3) NOT NULL CONSTRAINT DF_CaBanHangNV_Luc DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_CaBanHang_NhanVien PRIMARY KEY (MaCa, MaTK)
    );
END;

IF COL_LENGTH('dbo.HoaDon', 'MaCaLap') IS NULL
BEGIN
    ALTER TABLE dbo.HoaDon ADD MaCaLap INT NULL CONSTRAINT FK_HoaDon_CaLap REFERENCES dbo.CaBanHang(MaCa);
    -- Biên dịch chỉ mục sau khi cột mới đã tồn tại.
    EXEC(N'CREATE INDEX IX_HoaDon_CaLap ON dbo.HoaDon(MaCaLap) WHERE MaCaLap IS NOT NULL;');
END;

IF COL_LENGTH('dbo.HoaDon','MaYeuCauPOS') IS NULL
BEGIN
    ALTER TABLE dbo.HoaDon ADD MaYeuCauPOS UNIQUEIDENTIFIER NULL;
    EXEC(N'CREATE UNIQUE INDEX UX_HoaDon_YeuCauPOS ON dbo.HoaDon(MaYeuCauPOS) WHERE MaYeuCauPOS IS NOT NULL');
END;

-- Một số bản SQL cũ chưa tạo cột số tiền của giao dịch.
IF COL_LENGTH('dbo.ThanhToan', 'SoTien') IS NULL
    ALTER TABLE dbo.ThanhToan ADD SoTien DECIMAL(18,2) NOT NULL CONSTRAINT DF_ThanhToan_SoTien_Ca DEFAULT (0);

IF OBJECT_ID(N'dbo.DeNghiPhieuCa',N'U') IS NULL
    CREATE TABLE dbo.DeNghiPhieuCa (
        MaYeuCau UNIQUEIDENTIFIER PRIMARY KEY, MaCa INT NOT NULL REFERENCES dbo.CaBanHang(MaCa),
        MaTK INT NOT NULL REFERENCES dbo.TaiKhoan(MaTK), Loai VARCHAR(3) NOT NULL CHECK(Loai IN ('THU','CHI')),
        SoTien DECIMAL(18,2) NOT NULL CHECK(SoTien>0), NoiDung NVARCHAR(300) NOT NULL,
        LaTienCoc BIT NOT NULL, MaPhieuCocHoan BIGINT NULL,
        TrangThai VARCHAR(10) NOT NULL DEFAULT 'CHO', MaTKDuyet INT NULL REFERENCES dbo.TaiKhoan(MaTK),
        DuyetLucUtc DATETIME2(3) NULL
    );

IF OBJECT_ID(N'dbo.GiaoDichCa', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.GiaoDichCa (
        MaGiaoDich BIGINT IDENTITY(1,1) CONSTRAINT PK_GiaoDichCa PRIMARY KEY,
        MaCa INT NOT NULL CONSTRAINT FK_GiaoDichCa_Ca REFERENCES dbo.CaBanHang(MaCa),
        MaTK INT NOT NULL CONSTRAINT FK_GiaoDichCa_TaiKhoan REFERENCES dbo.TaiKhoan(MaTK),
        GhiLucUtc DATETIME2(3) NOT NULL CONSTRAINT DF_GiaoDichCa_GhiLuc DEFAULT SYSUTCDATETIME(),
        Loai VARCHAR(3) NOT NULL,
        SoTien DECIMAL(18,2) NOT NULL,
        TienMat BIT NOT NULL,
        NoiDung NVARCHAR(300) NULL,
        LaTienCoc BIT NOT NULL CONSTRAINT DF_GiaoDichCa_LaTienCoc DEFAULT 0,
        MaYeuCau UNIQUEIDENTIFIER NULL,
        MaPhieuCoc BIGINT NULL CONSTRAINT FK_GiaoDichCa_PhieuCoc REFERENCES dbo.GiaoDichCa(MaGiaoDich),
        MaDatVe INT NULL CONSTRAINT FK_GiaoDichCa_HoaDon REFERENCES dbo.HoaDon(MaDatVe),
        MaThanhToan INT NULL CONSTRAINT FK_GiaoDichCa_ThanhToan REFERENCES dbo.ThanhToan(MaThanhToan),
        TongHoaDon DECIMAL(18,2) NULL,
        PhuongThuc NVARCHAR(50) NULL,
        CONSTRAINT CK_GiaoDichCa_NoiDung CHECK (
            (Loai = 'BAN' AND SoTien >= 0 AND MaDatVe IS NOT NULL AND MaThanhToan IS NOT NULL
                AND TongHoaDon IS NOT NULL AND TongHoaDon >= SoTien AND PhuongThuc IS NOT NULL AND LaTienCoc = 0 AND MaYeuCau IS NULL)
            OR (Loai IN ('THU', 'CHI') AND SoTien > 0 AND TienMat = 1 AND NoiDung IS NOT NULL
                AND LEN(LTRIM(RTRIM(NoiDung))) > 0 AND MaDatVe IS NULL AND MaThanhToan IS NULL
                AND TongHoaDon IS NULL AND PhuongThuc IS NULL AND MaYeuCau IS NOT NULL
                AND ((Loai = 'THU' AND MaPhieuCoc IS NULL) OR (Loai = 'CHI' AND LaTienCoc = 0)))
        )
    );

    -- POS hiện thu một lần trên mỗi hóa đơn. Mỗi phiếu cọc chỉ được đối trừ hoặc hoàn một lần.
    CREATE UNIQUE INDEX UX_GiaoDichCa_HoaDon ON dbo.GiaoDichCa(MaDatVe) WHERE MaDatVe IS NOT NULL;
    CREATE UNIQUE INDEX UX_GiaoDichCa_ThanhToan ON dbo.GiaoDichCa(MaThanhToan) WHERE MaThanhToan IS NOT NULL;
    CREATE UNIQUE INDEX UX_GiaoDichCa_PhieuCoc ON dbo.GiaoDichCa(MaPhieuCoc) WHERE MaPhieuCoc IS NOT NULL;
    CREATE UNIQUE INDEX UX_GiaoDichCa_YeuCau ON dbo.GiaoDichCa(MaYeuCau) WHERE MaYeuCau IS NOT NULL;
    CREATE INDEX IX_GiaoDichCa_Ca ON dbo.GiaoDichCa(MaCa, MaGiaoDich);
END;

COMMIT TRANSACTION;
GO

-- Báo cáo tách hóa đơn lập trong ca, hóa đơn thu trong ca và dòng tiền mặt.
CREATE OR ALTER VIEW dbo.v_CaBanHang
AS
WITH HoaDonLap AS (
    SELECT MaCaLap, COUNT_BIG(*) AS SoHoaDonLap
    FROM dbo.HoaDon WHERE MaCaLap IS NOT NULL GROUP BY MaCaLap
),
Tong AS (
    SELECT g.MaCa,
        COUNT_BIG(CASE WHEN g.Loai = 'BAN' THEN 1 END) AS SoHoaDonDaThu,
        SUM(CASE WHEN g.Loai = 'BAN' THEN g.TongHoaDon ELSE 0 END) AS TongHoaDonDaThu,
        SUM(CASE WHEN g.Loai = 'BAN' THEN COALESCE(hd.TienGiam, 0) ELSE 0 END) AS TongGiamGia,
        SUM(CASE WHEN g.Loai = 'BAN' THEN g.TongHoaDon - g.SoTien ELSE 0 END) AS TienCocDaDoiTru,
        SUM(CASE WHEN g.Loai = 'BAN' AND g.TienMat = 1 THEN g.SoTien ELSE 0 END) AS TienMatHoaDon,
        SUM(CASE WHEN g.Loai = 'BAN' AND g.TienMat = 0 THEN g.SoTien ELSE 0 END) AS ThuKhongTienMat,
        SUM(CASE WHEN g.Loai = 'BAN' AND g.TienMat = 0 AND (g.PhuongThuc LIKE N'%Chuyển khoản%' OR g.PhuongThuc LIKE N'%QR%') THEN g.SoTien ELSE 0 END) AS ThuChuyenKhoan,
        SUM(CASE WHEN g.Loai = 'BAN' AND g.TienMat = 0 AND g.PhuongThuc LIKE N'%Thẻ%' THEN g.SoTien ELSE 0 END) AS ThuThePOS,
        SUM(CASE WHEN g.Loai = 'THU' THEN g.SoTien ELSE 0 END) AS TongPhieuThu,
        SUM(CASE WHEN g.Loai = 'CHI' THEN g.SoTien ELSE 0 END) AS TongPhieuChi
    FROM dbo.GiaoDichCa g
    LEFT JOIN dbo.HoaDon hd ON hd.MaDatVe = g.MaDatVe
    GROUP BY g.MaCa
)
SELECT nv.HoTen AS TenNhanVien, mo.HoTen AS TenNguoiMo, chot.HoTen AS TenNguoiChot,
       c.MaNhanVien, c.NhanLucUtc, c.KiemDemLucUtc, c.TienBaoCao, c.LyDoLech, c.TienNop, c.MaCa, c.NgayKinhDoanh, c.TenCa, c.DangMo, c.MoLucUtc, c.ChotLucUtc, c.MaTKMo, c.MaTKChot,
       c.TienDauCa, COALESCE(h.SoHoaDonLap, 0) AS SoHoaDonLap,
       COALESCE(t.SoHoaDonDaThu, 0) AS SoHoaDonDaThu,
       COALESCE(t.TongHoaDonDaThu, 0) AS TongHoaDonDaThu,
       COALESCE(t.TongGiamGia, 0) AS TongGiamGia,
       COALESCE(t.TongHoaDonDaThu, 0) + COALESCE(t.TongGiamGia, 0) AS DoanhThuGross,
       COALESCE(t.TienCocDaDoiTru, 0) AS TienCocDaDoiTru,
       COALESCE(t.TienMatHoaDon, 0) AS TienMatHoaDon,
       COALESCE(t.ThuKhongTienMat, 0) AS ThuKhongTienMat,
       COALESCE(t.ThuChuyenKhoan, 0) AS ThuChuyenKhoan,
       COALESCE(t.ThuThePOS, 0) AS ThuThePOS,
       COALESCE(t.TongPhieuThu, 0) AS TongPhieuThu, COALESCE(t.TongPhieuChi, 0) AS TongPhieuChi,
       q.TienKetDuKien, c.TienThucDem, c.TienThucDem - q.TienKetDuKien AS ChenhLech, c.GhiChuChot
FROM dbo.CaBanHang c
LEFT JOIN dbo.TaiKhoan nv ON nv.MaTK = c.MaNhanVien
LEFT JOIN dbo.TaiKhoan mo ON mo.MaTK = c.MaTKMo
LEFT JOIN dbo.TaiKhoan chot ON chot.MaTK = c.MaTKChot
LEFT JOIN HoaDonLap h ON h.MaCaLap = c.MaCa
LEFT JOIN Tong t ON t.MaCa = c.MaCa
CROSS APPLY (VALUES (
    c.TienDauCa + CONVERT(DECIMAL(28,2), COALESCE(t.TienMatHoaDon, 0))
        + CONVERT(DECIMAL(28,2), COALESCE(t.TongPhieuThu, 0))
        - CONVERT(DECIMAL(28,2), COALESCE(t.TongPhieuChi, 0))
)) q(TienKetDuKien);
GO

-- Khóa chung theo giao dịch để mở, ghi tiền và chốt ca dùng cùng thứ tự.
-- Hỗ trợ cả TrangThai = N'Hoạt động' lẫn N'Đang làm việc' theo schema TaiKhoan hiện tại.
CREATE OR ALTER PROCEDURE dbo.USP_Ca_Khoa
    @MaTK INT,
    @MaCa INT = NULL,
    @ChiQuanLy BIT = 0
AS
BEGIN
    SET NOCOUNT ON;

    IF @@TRANCOUNT = 0 THROW 51001, N'Phải khóa ca trong giao dịch ghi.', 1;

    DECLARE @KetQua INT;
    EXEC @KetQua = sys.sp_getapplock @Resource = N'CINEMAX.CaBanHang', @LockMode = 'Exclusive',
        @LockOwner = 'Transaction', @LockTimeout = 5000;
    IF @KetQua < 0 THROW 51002, N'Ca đang được xử lý, vui lòng thử lại.', 1;

    IF NOT EXISTS (
        SELECT 1 FROM dbo.TaiKhoan
        WHERE MaTK = @MaTK AND TrangThai IN (N'Hoạt động', N'Đang làm việc')
            AND (VaiTro IN (N'QuanLy', N'Quản lý', N'Admin')
                 OR (@ChiQuanLy = 0 AND VaiTro IN (N'NhanVien', N'Nhân viên', N'ThuNgan', N'Thu ngân')))
    ) THROW 51003, N'Tài khoản không có quyền thực hiện thao tác ca này.', 1;
    IF @MaCa IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM dbo.CaBanHang c
        WHERE c.MaCa=@MaCa AND c.DangMo=1
          AND (@ChiQuanLy=1 OR c.KiemDemLucUtc IS NULL)
          AND (
              EXISTS (SELECT 1 FROM dbo.TaiKhoan tk WHERE tk.MaTK=@MaTK AND tk.VaiTro IN (N'QuanLy', N'Quản lý', N'Admin'))
              OR (c.MaNhanVien IS NULL AND NOT EXISTS (SELECT 1 FROM dbo.CaBanHang_NhanVien cn0 WHERE cn0.MaCa = c.MaCa))
              OR c.MaNhanVien = @MaTK
              OR EXISTS (SELECT 1 FROM dbo.CaBanHang_NhanVien cn WHERE cn.MaCa = c.MaCa AND cn.MaTK = @MaTK)
          )
    ) THROW 51004, N'Ca chưa mở, đã chốt hoặc bạn không phải nhân viên được phân công đứng ca này.', 1;
END;
GO

-- Khung giờ hoạt động rạp thực tế (08:00 – 23:30), từ 00:00–04:59 xem như đóng muộn sau suất cuối của Ca Tối hôm trước.
CREATE OR ALTER FUNCTION dbo.KhungCaBanHang(@Utc DATETIME2(3))
RETURNS TABLE AS RETURN
(
    SELECT d.NgayKD AS NgayKinhDoanh, k.TenCa,
           CASE WHEN DATEDIFF_BIG(MILLISECOND, v.GioVN, DATEADD(MINUTE, k.PhutKetThuc, CONVERT(DATETIME2, d.NgayKD))) > 0
                THEN DATEDIFF_BIG(MILLISECOND, v.GioVN, DATEADD(MINUTE, k.PhutKetThuc, CONVERT(DATETIME2, d.NgayKD)))
                ELSE 0 END AS MiliGiayConLai,
           CONVERT(BIT, CASE WHEN EXISTS (
               SELECT 1 FROM dbo.CaBanHang c
               WHERE (c.NgayKinhDoanh = d.NgayKD AND c.TenCa = k.TenCa)
                  OR (NULLIF(LTRIM(RTRIM(c.TenCa)), N'') IS NULL
                      AND c.MoLucUtc >= DATEADD(MINUTE, k.PhutBatDau - 420, CONVERT(DATETIME2, d.NgayKD))
                      AND c.MoLucUtc < DATEADD(MINUTE, k.PhutKetThuc - 420, CONVERT(DATETIME2, d.NgayKD)))
           ) THEN 1 ELSE 0 END) AS DaMo
    FROM (VALUES (DATEADD(HOUR, 7, @Utc))) v(GioVN)
    CROSS APPLY (VALUES (
        CONVERT(DATE, DATEADD(HOUR, -5, v.GioVN)),
        (DATEPART(HOUR, v.GioVN) + CASE WHEN DATEPART(HOUR, v.GioVN) < 5 THEN 24 ELSE 0 END) * 60 + DATEPART(MINUTE, v.GioVN)
    )) d(NgayKD, PhutTrongNgay)
    CROSS APPLY (SELECT TenCa, PhutBatDau, PhutKetThuc
                 FROM (VALUES
                     (N'Ca Sáng',   300, 780),   -- Gợi ý 05:00–13:00 (giờ chiếu chuẩn 08:00–13:00)
                     (N'Ca Chiều',  780, 1080),  -- 13:00–18:00
                     (N'Ca Tối',   1080, 1740)   -- Giờ chiếu chuẩn 18:00–23:30 (hỗ trợ chốt muộn tới 04:59)
                 ) a(TenCa, PhutBatDau, PhutKetThuc)
                 WHERE d.PhutTrongNgay >= PhutBatDau AND d.PhutTrongNgay < PhutKetThuc) k
);
GO

CREATE OR ALTER PROCEDURE dbo.USP_Ca_Mo
    @MaTK INT,
    @TienDauCa DECIMAL(18,2),
    @MaNhanVien INT = NULL,
    @TenCa NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @TienDauCa IS NULL OR @TienDauCa < 0 THROW 51005, N'Tiền đầu ca phải từ 0 trở lên.', 1;

    BEGIN TRANSACTION;
    EXEC dbo.USP_Ca_Khoa @MaTK, NULL, @ChiQuanLy = 0;
    IF EXISTS (SELECT 1 FROM dbo.CaBanHang WHERE DangMo = 1)
        THROW 51006, N'Đã có một ca bán hàng đang mở.', 1;

    IF @MaNhanVien IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM dbo.TaiKhoan
        WHERE MaTK = @MaNhanVien AND TrangThai IN (N'Hoạt động', N'Đang làm việc')
    ) THROW 51016, N'Nhân viên được phân công không tồn tại hoặc đã nghỉ việc.', 1;

    DECLARE @GioUtc DATETIME2(3) = SYSUTCDATETIME(), @MaCaMoi INT;
    DECLARE @NgayKD DATE, @TenCaMacDinh NVARCHAR(50), @TenCaChot NVARCHAR(50);
    SELECT @NgayKD = NgayKinhDoanh, @TenCaMacDinh = TenCa
    FROM dbo.KhungCaBanHang(@GioUtc);
    SET @TenCaChot = COALESCE(NULLIF(LTRIM(RTRIM(@TenCa)), N''), @TenCaMacDinh);

    INSERT dbo.CaBanHang (NgayKinhDoanh, TenCa, MoLucUtc, MaTKMo, MaNhanVien, TienDauCa)
    VALUES (@NgayKD, @TenCaChot, @GioUtc, @MaTK, @MaNhanVien, @TienDauCa);
    SET @MaCaMoi = CONVERT(INT, SCOPE_IDENTITY());
    COMMIT TRANSACTION;

    SELECT * FROM dbo.v_CaBanHang WHERE MaCa = @MaCaMoi;
END;
GO

CREATE OR ALTER PROCEDURE dbo.USP_Ca_GanHoaDon
    @MaCa INT,
    @MaTK INT,
    @MaDatVe INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @MaCa IS NULL THROW 51004, N'Cần chọn ca đang mở.', 1;

    BEGIN TRANSACTION;
    EXEC dbo.USP_Ca_Khoa @MaTK, @MaCa;

    -- Chỉ gán đơn do tài khoản này lập và giữ nguyên ca khi đã gán.
    IF NOT EXISTS (
        SELECT 1 FROM dbo.HoaDon WHERE MaDatVe = @MaDatVe AND MaTK = @MaTK AND MaCaLap = @MaCa
    )
    BEGIN
        UPDATE dbo.HoaDon SET MaCaLap = @MaCa
        WHERE MaDatVe = @MaDatVe AND MaTK = @MaTK AND MaCaLap IS NULL
            AND TrangThai IN (N'Chờ thanh toán', N'Đã hoàn tất');
        IF @@ROWCOUNT = 0 THROW 51007, N'Hóa đơn không hợp lệ hoặc đã thuộc ca khác.', 1;
    END;
    COMMIT TRANSACTION;
END;
GO

CREATE OR ALTER PROCEDURE dbo.USP_Ca_LapPhieu
    @MaCa INT,
    @MaTK INT,
    @Loai VARCHAR(10),
    @SoTien DECIMAL(18,2),
    @NoiDung NVARCHAR(300),
    @MaYeuCau UNIQUEIDENTIFIER,
    @LaTienCoc BIT = 0,
    @MaPhieuCocHoan BIGINT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @MaCa IS NULL THROW 51004, N'Cần chọn ca đang mở.', 1;
    IF @Loai IS NULL OR @Loai NOT IN ('THU', 'CHI')
        OR @SoTien IS NULL OR @SoTien <= 0
        OR NULLIF(LTRIM(RTRIM(@NoiDung)), N'') IS NULL
        OR @MaYeuCau IS NULL OR @LaTienCoc IS NULL
        OR (@Loai = 'CHI' AND @LaTienCoc = 1) OR (@Loai = 'THU' AND @MaPhieuCocHoan IS NOT NULL)
        THROW 51008, N'Phiếu cần loại thu hoặc chi, số tiền dương và nội dung hợp lệ.', 1;

    BEGIN TRANSACTION;
    EXEC dbo.USP_Ca_Khoa @MaTK,@MaCa,@ChiQuanLy=1;
    IF NOT EXISTS(SELECT 1 FROM dbo.CaBanHang WHERE MaCa=@MaCa AND KiemDemLucUtc IS NULL)
        THROW 51004,N'Ca đã chuyển sang kiểm đếm.',1;
    SET @NoiDung = LTRIM(RTRIM(@NoiDung));
    DECLARE @MaPhieu BIGINT;
    SELECT @MaPhieu = MaGiaoDich FROM dbo.GiaoDichCa WHERE MaYeuCau = @MaYeuCau;

    IF @MaPhieu IS NULL
    BEGIN
        -- Hoàn cọc bằng phiếu chi có liên kết để cọc không bị dùng lại cho hóa đơn.
        IF @MaPhieuCocHoan IS NOT NULL AND (
            NOT EXISTS (SELECT 1 FROM dbo.GiaoDichCa
                        WHERE MaGiaoDich = @MaPhieuCocHoan AND Loai = 'THU' AND LaTienCoc = 1 AND SoTien = @SoTien)
            OR EXISTS (SELECT 1 FROM dbo.GiaoDichCa WHERE MaPhieuCoc = @MaPhieuCocHoan)
        ) THROW 51014, N'Cọc đã sử dụng, không tồn tại hoặc số tiền hoàn không khớp.', 1;

        INSERT dbo.GiaoDichCa (MaCa, MaTK, Loai, SoTien, TienMat, NoiDung, MaYeuCau, LaTienCoc, MaPhieuCoc)
        VALUES (@MaCa, @MaTK, @Loai, @SoTien, 1, @NoiDung, @MaYeuCau, @LaTienCoc, @MaPhieuCocHoan);
        SET @MaPhieu = CONVERT(BIGINT, SCOPE_IDENTITY());
    END
    ELSE IF NOT EXISTS (
        SELECT 1 FROM dbo.GiaoDichCa WHERE MaGiaoDich = @MaPhieu AND MaCa = @MaCa AND MaTK = @MaTK
            AND Loai = @Loai AND SoTien = @SoTien AND NoiDung = @NoiDung AND LaTienCoc = @LaTienCoc
            AND (MaPhieuCoc = @MaPhieuCocHoan OR (MaPhieuCoc IS NULL AND @MaPhieuCocHoan IS NULL))
    ) THROW 51015, N'Mã yêu cầu đã dùng cho phiếu có nội dung khác.', 1;

    COMMIT TRANSACTION;

    SELECT @MaPhieu AS MaPhieu;
END;
GO

CREATE OR ALTER PROCEDURE dbo.USP_Ca_ThuHoaDon
    @MaCa INT,
    @MaTK INT,
    @MaThanhToan INT,
    @MaPhieuCoc BIGINT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @MaCa IS NULL THROW 51004, N'Cần chọn ca đang mở.', 1;

    BEGIN TRANSACTION;
    EXEC dbo.USP_Ca_Khoa @MaTK, @MaCa;

    -- Gửi lại cùng giao dịch trong ca đang mở trả về dòng đã ghi.
    DECLARE @MaGiaoDich BIGINT;
    SELECT @MaGiaoDich = MaGiaoDich FROM dbo.GiaoDichCa
    WHERE MaThanhToan = @MaThanhToan AND MaCa = @MaCa
      AND (MaPhieuCoc = @MaPhieuCoc OR (MaPhieuCoc IS NULL AND @MaPhieuCoc IS NULL));
    IF @MaGiaoDich IS NULL
    BEGIN
        DECLARE @MaDatVe INT, @TongHoaDon DECIMAL(18,2), @TienCoc DECIMAL(18,2) = 0,
                @PhuongThuc NVARCHAR(50), @SoTienThu DECIMAL(18,2);

        SELECT @MaDatVe = h.MaDatVe, @TongHoaDon = h.TongTien, @PhuongThuc = LTRIM(RTRIM(t.PhuongThuc))
        FROM dbo.ThanhToan t WITH (UPDLOCK)
        JOIN dbo.HoaDon h ON h.MaDatVe = t.MaDatVe
        WHERE t.MaThanhToan = @MaThanhToan AND t.TrangThai = N'Chờ xử lý'
            AND h.TrangThai = N'Đã hoàn tất';

        IF @MaDatVe IS NULL OR @TongHoaDon IS NULL OR @TongHoaDon < 0
            THROW 51009, N'Cần hóa đơn đã hoàn tất và giao dịch còn chờ ghi nhận.', 1;
        IF @PhuongThuc IS NULL OR @PhuongThuc NOT IN (
            N'Tiền mặt', N'Chuyển khoản (VietQR)', N'Chuyển khoản QR', N'Thẻ ngân hàng', N'Thẻ POS'
        ) THROW 51010, N'Phương thức thanh toán không hợp lệ.', 1;
        IF EXISTS (SELECT 1 FROM dbo.GiaoDichCa WHERE MaDatVe = @MaDatVe)
            THROW 51011, N'Hóa đơn đã được thu trong sổ ca.', 1;

        -- Cọc đã là một phiếu thu tiền mặt. Hóa đơn chỉ thu phần còn lại.
        IF @MaPhieuCoc IS NOT NULL
        BEGIN
            SET @TienCoc = NULL;
            SELECT @TienCoc = SoTien FROM dbo.GiaoDichCa
            WHERE MaGiaoDich = @MaPhieuCoc AND Loai = 'THU' AND LaTienCoc = 1;
            IF @TienCoc IS NULL OR @TienCoc > @TongHoaDon
                OR EXISTS (SELECT 1 FROM dbo.GiaoDichCa WHERE MaPhieuCoc = @MaPhieuCoc)
                THROW 51012, N'Phiếu cọc không hợp lệ, vượt tiền hóa đơn, đã sử dụng hoặc đã hoàn.', 1;
        END;

        SET @SoTienThu = @TongHoaDon - @TienCoc;
        UPDATE dbo.ThanhToan
        SET SoTien = @SoTienThu, TrangThai = N'Thành công', NgayThanhToan = GETDATE()
        WHERE MaThanhToan = @MaThanhToan;

        INSERT dbo.GiaoDichCa (MaCa, MaTK, Loai, SoTien, TienMat, MaPhieuCoc,
                              MaDatVe, MaThanhToan, TongHoaDon, PhuongThuc)
        VALUES (@MaCa, @MaTK, 'BAN', @SoTienThu, IIF(@PhuongThuc = N'Tiền mặt', 1, 0), @MaPhieuCoc,
                @MaDatVe, @MaThanhToan, @TongHoaDon, @PhuongThuc);
        SET @MaGiaoDich = CONVERT(BIGINT, SCOPE_IDENTITY());
    END;
    COMMIT TRANSACTION;

    SELECT * FROM dbo.GiaoDichCa WHERE MaGiaoDich = @MaGiaoDich;
END;
GO

-- Ngừng nhận yêu cầu bàn giao từ các phiên bản web cũ.
IF OBJECT_ID(N'dbo.USP_Ca_BanGiao', N'P') IS NOT NULL DROP PROCEDURE dbo.USP_Ca_BanGiao;
GO
CREATE OR ALTER PROCEDURE dbo.USP_Ca_Chot
    @MaCa INT, @MaTK INT, @TienThucDem DECIMAL(18,2), @GhiChu NVARCHAR(500)=NULL, @TienNop DECIMAL(18,2)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;
    IF @MaCa IS NULL THROW 51004,N'Cần chọn ca đang mở.',1;
    EXEC dbo.USP_Ca_Khoa @MaTK,@MaCa,@ChiQuanLy=0;
    IF @TienThucDem IS NULL OR @TienThucDem < 0 THROW 51013,N'Tiền thực đếm phải từ 0 đồng trở lên.',1;
    IF @TienNop IS NOT NULL AND (@TienNop < 0 OR @TienNop > @TienThucDem)
        THROW 51018,N'Tiền nộp về két tổng phải từ 0 đến số tiền mặt thực đếm.',1;
    IF EXISTS (SELECT 1 FROM dbo.DeNghiPhieuCa WHERE MaCa=@MaCa AND TrangThai='CHO')
        THROW 51023,N'Hãy xử lý các đề nghị thu/chi trước khi chốt ca.',1;
    IF EXISTS (SELECT 1 FROM dbo.v_CaBanHang WHERE MaCa=@MaCa AND TienKetDuKien<>@TienThucDem)
        AND NULLIF(LTRIM(RTRIM(@GhiChu)),N'') IS NULL
        THROW 51017,N'Hãy ghi lý do chênh lệch giữa tiền thực đếm và tiền két dự kiến.',1;
    UPDATE dbo.CaBanHang SET DangMo=0, ChotLucUtc=SYSUTCDATETIME(), MaTKChot=@MaTK,
        TienThucDem=@TienThucDem, TienNop=@TienNop, GhiChuChot=NULLIF(LTRIM(RTRIM(@GhiChu)),N'')
    WHERE MaCa=@MaCa AND DangMo=1;
    COMMIT;
END;
GO

CREATE OR ALTER PROCEDURE dbo.USP_Ca_DeNghiPhieu @MaCa INT,@MaTK INT,@Loai VARCHAR(3),@SoTien DECIMAL(18,2),
    @NoiDung NVARCHAR(300),@MaYeuCau UNIQUEIDENTIFIER,@LaTienCoc BIT,@MaPhieuCocHoan BIGINT=NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRANSACTION;
    EXEC dbo.USP_Ca_Khoa @MaTK,@MaCa;
    IF NULLIF(LTRIM(RTRIM(@NoiDung)),N'') IS NULL THROW 51021,N'Nhập nội dung đề nghị.',1;
    INSERT dbo.DeNghiPhieuCa(MaYeuCau,MaCa,MaTK,Loai,SoTien,NoiDung,LaTienCoc,MaPhieuCocHoan)
      VALUES(@MaYeuCau,@MaCa,@MaTK,@Loai,@SoTien,@NoiDung,@LaTienCoc,@MaPhieuCocHoan);
    COMMIT;
END;
GO
CREATE OR ALTER PROCEDURE dbo.USP_Ca_DuyetPhieu @MaCa INT,@MaTK INT,@MaYeuCau UNIQUEIDENTIFIER,@ChapNhan BIT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRANSACTION;
    EXEC dbo.USP_Ca_Khoa @MaTK,@MaCa,@ChiQuanLy=1;
    DECLARE @loai VARCHAR(3),@tien DECIMAL(18,2),@nd NVARCHAR(300),@coc BIT,@hoan BIGINT;
    SELECT @loai=Loai,@tien=SoTien,@nd=NoiDung,@coc=LaTienCoc,@hoan=MaPhieuCocHoan
        FROM dbo.DeNghiPhieuCa WHERE MaCa=@MaCa AND MaYeuCau=@MaYeuCau AND TrangThai='CHO';
    IF @loai IS NULL THROW 51022,N'Đề nghị đã xử lý hoặc không thuộc ca này.',1;
    IF @ChapNhan=1 EXEC dbo.USP_Ca_LapPhieu @MaCa,@MaTK,@loai,@tien,@nd,@MaYeuCau,@coc,@hoan;
    UPDATE dbo.DeNghiPhieuCa SET TrangThai=IIF(@ChapNhan=1,'DUYET','TUCHOI'),MaTKDuyet=@MaTK,DuyetLucUtc=SYSUTCDATETIME()
      WHERE MaYeuCau=@MaYeuCau;
    COMMIT;
END;
GO
