-- SQLCMD, từ thư mục dự án. Mọi đối tượng kiểm thử trong tempdb được rollback.
:ON ERROR EXIT
USE tempdb;
GO
IF EXISTS(SELECT 1 FROM sys.objects WHERE schema_id=SCHEMA_ID('dbo') AND
 (name IN ('TaiKhoan','HoaDon','ThanhToan','CaBanHang','GiaoDichCa','DeNghiPhieuCa','v_CaBanHang') OR name LIKE 'USP[_]Ca[_]%'))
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
EXEC dbo.USP_Ca_Mo 1,1000000,'Ca',2;
DECLARE @ca int=(SELECT MaCa FROM dbo.CaBanHang WHERE DangMo=1), @id uniqueidentifier=NEWID();
EXEC dbo.USP_Ca_BanGiao @ca,2,'nhan';

INSERT dbo.HoaDon(MaDatVe,MaTK,TongTien,TrangThai) VALUES(1,2,50000,N'Đã hoàn tất');
INSERT dbo.ThanhToan(MaThanhToan,MaDatVe,PhuongThuc,TrangThai) VALUES(1,1,N'Tiền mặt',N'Chờ xử lý');
INSERT dbo.HoaDon(MaDatVe,MaTK,TongTien,TrangThai) VALUES(2,2,75000,N'Chờ thanh toán');
INSERT dbo.ThanhToan(MaThanhToan,MaDatVe,PhuongThuc,TrangThai) VALUES(2,2,N'Thẻ POS',N'Chờ xử lý');
EXEC dbo.USP_Ca_GanHoaDon @ca,2,2;
EXEC dbo.USP_Ca_GanHoaDon @ca,2,1;
EXEC dbo.USP_Ca_ThuHoaDon @ca,2,1;
EXEC dbo.USP_Ca_DeNghiPhieu @ca,2,'CHI',20000,'test',@id,0,NULL;
EXEC dbo.USP_Ca_DuyetPhieu @ca,1,@id,1;
EXEC dbo.USP_Ca_BanGiao @ca,2,'kiemDem';

EXEC dbo.USP_Ca_BanGiao @ca,2,'baoCao',1029000,'test shortage';
EXEC dbo.USP_Ca_BanGiao @ca,1,'chot',29000;
IF NOT EXISTS(SELECT 1 FROM dbo.v_CaBanHang WHERE DangMo=0 AND TienKetDuKien=1030000 AND ChenhLech=-1000 AND TienNop=29000)
 THROW 51998,'close balance mismatch',1;
EXEC dbo.USP_Ca_Mo 1,1000000,'Ca 2',3;
DECLARE @ca2 int=(SELECT MaCa FROM dbo.CaBanHang WHERE DangMo=1);
EXEC dbo.USP_Ca_BanGiao @ca2,3,'nhan';
UPDATE dbo.HoaDon SET TrangThai=N'Đã hoàn tất' WHERE MaDatVe=2;
EXEC dbo.USP_Ca_ThuHoaDon @ca2,3,2;
EXEC dbo.USP_Ca_ThuHoaDon @ca2,3,2;
IF NOT EXISTS(SELECT 1 FROM dbo.v_CaBanHang WHERE MaCa=@ca2 AND SoHoaDonLap=0 AND SoHoaDonDaThu=1 AND TienKetDuKien=1000000 AND ThuKhongTienMat=75000)
 THROW 51998,'late non-cash payment or retry changed balance',1;
BEGIN TRY
    EXEC dbo.USP_Ca_Khoa 2,@ca2;
    THROW 51998,'wrong employee can operate another shift',1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER()<>51003 THROW;
END CATCH;
IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;
PRINT 'SHIFT CHECK PASSED';
