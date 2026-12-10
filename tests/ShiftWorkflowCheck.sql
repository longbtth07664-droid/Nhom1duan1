-- SQLCMD, từ thư mục dự án. Mọi đối tượng kiểm thử trong tempdb được rollback.
:ON ERROR EXIT
USE tempdb;
GO
IF EXISTS(SELECT 1 FROM sys.objects WHERE schema_id=SCHEMA_ID('dbo') AND
 (name IN ('TaiKhoan','HoaDon','ThanhToan','CaBanHang','GiaoDichCa','DeNghiPhieuCa','v_CaBanHang','KhungCaBanHang') OR name LIKE 'USP[_]Ca[_]%'))
 THROW 51997,'tempdb already contains application objects',1;
BEGIN TRANSACTION;
SET NOCOUNT ON;
CREATE TABLE dbo.TaiKhoan(MaTK int PRIMARY KEY,HoTen nvarchar(100),VaiTro nvarchar(20),TrangThai nvarchar(30));
CREATE TABLE dbo.HoaDon(MaDatVe int PRIMARY KEY,MaTK int,TongTien decimal(18,2),TrangThai nvarchar(30));
CREATE TABLE dbo.ThanhToan(MaThanhToan int PRIMARY KEY,MaDatVe int,PhuongThuc nvarchar(50),TrangThai nvarchar(30),NgayThanhToan datetime);
INSERT dbo.TaiKhoan VALUES(1,'QL','QuanLy',N'Hoạt động'),(2,'NV','ThuNgan',N'Hoạt động'),(3,'NV2','NhanVien',N'Hoạt động');
GO
:r database/ca_ban_hang_migration.sql
:r database/ca_ban_hang_migration.sql
GO
SET NOCOUNT ON;
IF COL_LENGTH('dbo.v_CaBanHang','MaNhanVien') IS NULL THROW 51998,'readiness failed',1;
-- Các mốc dưới đây dùng UTC, ranh giới kinh doanh dùng giờ Việt Nam.
IF EXISTS (
    SELECT 1 FROM (VALUES
        ('2026-12-09T23:59:59.999','20261209',N'Ca Tối'),
        ('2026-12-10T00:00:00.000','20261210',N'Ca Sáng'),
        ('2026-12-10T04:59:59.999','20261210',N'Ca Sáng'),
        ('2026-12-10T05:00:00.000','20261210',N'Ca Chiều'),
        ('2026-12-10T09:59:59.999','20261210',N'Ca Chiều'),
        ('2026-12-10T10:00:00.000','20261210',N'Ca Tối'),
        ('2026-12-10T17:00:00.000','20261210',N'Ca Tối')
    ) t(Utc,NgayKD,TenCa)
    OUTER APPLY dbo.KhungCaBanHang(CONVERT(DATETIME2(3),t.Utc)) k
    WHERE k.TenCa IS NULL OR k.TenCa <> t.TenCa OR k.NgayKinhDoanh <> CONVERT(DATE,t.NgayKD,112)
       OR k.MiliGiayConLai <= 0
) THROW 51998,'shift boundary mismatch',1;
EXEC dbo.USP_Ca_Mo 2,1000000;
DECLARE @ca int=(SELECT MaCa FROM dbo.CaBanHang WHERE DangMo=1), @id uniqueidentifier=NEWID();
IF NOT EXISTS (SELECT 1 FROM dbo.CaBanHang WHERE MaCa=@ca AND MaTKMo=2 AND MaNhanVien IS NULL) THROW 51998,'cashier opening requires an assignment',1;

INSERT dbo.HoaDon(MaDatVe,MaTK,TongTien,TrangThai) VALUES(1,2,50000,N'Đã hoàn tất');
INSERT dbo.ThanhToan(MaThanhToan,MaDatVe,PhuongThuc,TrangThai) VALUES(1,1,N'Tiền mặt',N'Chờ xử lý');
INSERT dbo.HoaDon(MaDatVe,MaTK,TongTien,TrangThai) VALUES(2,2,75000,N'Chờ thanh toán');
INSERT dbo.ThanhToan(MaThanhToan,MaDatVe,PhuongThuc,TrangThai) VALUES(2,2,N'Thẻ POS',N'Chờ xử lý');
EXEC dbo.USP_Ca_GanHoaDon @ca,2,2;
EXEC dbo.USP_Ca_GanHoaDon @ca,2,1;
EXEC dbo.USP_Ca_ThuHoaDon @ca,2,1;
EXEC dbo.USP_Ca_DeNghiPhieu @ca,2,'CHI',20000,'test',@id,0,NULL;
EXEC dbo.USP_Ca_DuyetPhieu @ca,1,@id,1;
EXEC dbo.USP_Ca_Chot @ca,1,1029000,'test shortage';
IF NOT EXISTS(SELECT 1 FROM dbo.v_CaBanHang WHERE DangMo=0 AND TienKetDuKien=1030000 AND ChenhLech=-1000 AND TienThucDem=1029000)
 THROW 51998,'close balance mismatch',1;
IF NOT EXISTS (SELECT 1 FROM dbo.KhungCaBanHang(SYSUTCDATETIME()) WHERE DaMo=1)
 THROW 51998,'closed slot available again',1;
IF NOT EXISTS (SELECT 1 FROM dbo.v_CaBanHang WHERE MaCa=@ca AND TenNguoiMo='NV' AND TenNguoiChot='QL')
 THROW 51998,'shift actor names missing',1;
-- Dời ca của bộ dữ liệu thử về hôm trước để kiểm tra đơn được thu ở ca sau.
UPDATE dbo.CaBanHang SET NgayKinhDoanh=DATEADD(DAY,-1,NgayKinhDoanh),
    MoLucUtc=DATEADD(DAY,-1,MoLucUtc),ChotLucUtc=DATEADD(DAY,-1,ChotLucUtc) WHERE MaCa=@ca;
EXEC dbo.USP_Ca_Mo 1,1000000;
DECLARE @ca2 int=(SELECT MaCa FROM dbo.CaBanHang WHERE DangMo=1);
UPDATE dbo.HoaDon SET TrangThai=N'Đã hoàn tất' WHERE MaDatVe=2;
EXEC dbo.USP_Ca_ThuHoaDon @ca2,1,2;
EXEC dbo.USP_Ca_ThuHoaDon @ca2,1,2;
IF NOT EXISTS(SELECT 1 FROM dbo.v_CaBanHang WHERE MaCa=@ca2 AND SoHoaDonLap=0 AND SoHoaDonDaThu=1 AND TienKetDuKien=1000000 AND ThuKhongTienMat=75000)
 THROW 51998,'late non-cash payment or retry changed balance',1;
BEGIN TRY
    EXEC dbo.USP_Ca_Chot @ca2,2,1000000;
    THROW 51998,'cashier can close shift',1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER()<>51003 THROW;
END CATCH;
IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;
PRINT 'SHIFT CHECK PASSED';
