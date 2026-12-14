package entity;

import java.math.BigDecimal;
import java.text.DecimalFormat;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.ZoneOffset;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;

public class CaBanHang {
    private Integer maCa;
    private boolean kiemDem;
    private BigDecimal tienBaoCao;
    private BigDecimal tienNop;
    private String lyDoLech;
    public boolean isKiemDem() { return kiemDem; }
    public void setKiemDem(boolean v) { kiemDem = v; }
    public boolean isBanDuoc() { return dangMo && !kiemDem; }
    public BigDecimal getTienBaoCao() { return tienBaoCao; }
    public void setTienBaoCao(BigDecimal v) { tienBaoCao = v; }
    public String getLyDoLech() { return lyDoLech; }
    public void setLyDoLech(String v) { lyDoLech = v; }
    public BigDecimal getTienNop() { return tienNop; }
    public void setTienNop(BigDecimal v) { tienNop = v; }
    public BigDecimal getTienGiuLai() {
        if (tienThucDem == null) return null;
        return tienNop == null ? tienThucDem : tienThucDem.subtract(tienNop);
    }
    public String getTienNopFormatted() { return tienNop == null ? "-" : fmtMoney(tienNop); }
    public String getTienGiuLaiFormatted() {
        BigDecimal giuLai = getTienGiuLai();
        return giuLai == null ? "-" : fmtMoney(giuLai);
    }
    public String getTienBanGiaoFormatted() { return getTienGiuLaiFormatted(); }
    public String getTrangThaiCa() {
        if (!dangMo) return "Đã chốt";
        if (!kiemDem) return "Đang bán";
        return tienBaoCao == null ? "Đang kiểm đếm" : "Chờ quản lý chốt";
    }

    private LocalDate ngayKinhDoanh;
    private String tenCa;
    private boolean dangMo;
    private LocalDateTime moLucUtc;
    private LocalDateTime chotLucUtc;
    private Integer maTKMo;
    private String tenNguoiMo;
    private Integer maNhanVien;
    private String tenNhanVien;
    private List<Integer> dsMaNhanVien = new ArrayList<>();
    private List<String> dsTenNhanVien = new ArrayList<>();
    private Integer maTKChot;
    private String tenNguoiChot;
    private BigDecimal tienDauCa = BigDecimal.ZERO;
    private long soHoaDonLap;
    private long soHoaDonDaThu;
    private BigDecimal tongHoaDonDaThu = BigDecimal.ZERO;
    private BigDecimal tongGiamGia = BigDecimal.ZERO;
    private BigDecimal doanhThuGross = BigDecimal.ZERO;
    private BigDecimal tienCocDaDoiTru = BigDecimal.ZERO;
    private BigDecimal tienMatHoaDon = BigDecimal.ZERO;
    private BigDecimal thuKhongTienMat = BigDecimal.ZERO;
    private BigDecimal thuChuyenKhoan = BigDecimal.ZERO;
    private BigDecimal thuThePOS = BigDecimal.ZERO;
    private BigDecimal tongPhieuThu = BigDecimal.ZERO;
    private BigDecimal tongPhieuChi = BigDecimal.ZERO;
    private BigDecimal tienKetDuKien = BigDecimal.ZERO;
    private BigDecimal tienThucDem;
    private BigDecimal chenhLech;
    private String ghiChuChot;

    private static String fmtMoney(BigDecimal val) {
        if (val == null) return "0 đ";
        DecimalFormat df = new DecimalFormat("#,##0");
        return df.format(val) + " đ";
    }

    private static String fmtUtcToVn(LocalDateTime utcTime) {
        if (utcTime == null) return "";
        return utcTime.atZone(ZoneOffset.UTC)
                .withZoneSameInstant(ZoneId.of("Asia/Ho_Chi_Minh"))
                .format(DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm"));
    }

    public String getNgayKinhDoanhFormatted() {
        return ngayKinhDoanh != null ? ngayKinhDoanh.format(DateTimeFormatter.ofPattern("dd/MM/yyyy")) : "";
    }

    public String getMoLucVnFormatted() { return fmtUtcToVn(moLucUtc); }
    public String getChotLucVnFormatted() { return fmtUtcToVn(chotLucUtc); }

    public String getTienDauCaFormatted() { return fmtMoney(tienDauCa); }
    public String getTongHoaDonDaThuFormatted() { return fmtMoney(tongHoaDonDaThu); }
    public String getTongGiamGiaFormatted() { return fmtMoney(tongGiamGia); }
    public String getDoanhThuGrossFormatted() { return fmtMoney(doanhThuGross); }
    public String getTienCocDaDoiTruFormatted() { return fmtMoney(tienCocDaDoiTru); }
    public String getTienMatHoaDonFormatted() { return fmtMoney(tienMatHoaDon); }
    public String getThuKhongTienMatFormatted() { return fmtMoney(thuKhongTienMat); }
    public String getThuChuyenKhoanFormatted() { return fmtMoney(thuChuyenKhoan); }
    public String getThuThePOSFormatted() { return fmtMoney(thuThePOS); }
    public String getTongPhieuThuFormatted() { return fmtMoney(tongPhieuThu); }
    public String getTongPhieuChiFormatted() { return fmtMoney(tongPhieuChi); }
    public String getTienKetDuKienFormatted() { return fmtMoney(tienKetDuKien); }
    public String getTienThucDemFormatted() { return tienThucDem != null ? fmtMoney(tienThucDem) : "-"; }
    public String getChenhLechFormatted() { return chenhLech != null ? fmtMoney(chenhLech) : "-"; }

    public Integer getMaCa() { return maCa; }
    public void setMaCa(Integer maCa) { this.maCa = maCa; }

    public LocalDate getNgayKinhDoanh() { return ngayKinhDoanh; }
    public void setNgayKinhDoanh(LocalDate ngayKinhDoanh) { this.ngayKinhDoanh = ngayKinhDoanh; }

    public String getTenCa() { return (tenCa != null && !tenCa.trim().isEmpty()) ? tenCa : ("Ca #" + maCa); }
    public void setTenCa(String tenCa) { this.tenCa = tenCa; }

    public boolean isDangMo() { return dangMo; }
    public void setDangMo(boolean dangMo) { this.dangMo = dangMo; }

    public LocalDateTime getMoLucUtc() { return moLucUtc; }
    public void setMoLucUtc(LocalDateTime moLucUtc) { this.moLucUtc = moLucUtc; }

    public LocalDateTime getChotLucUtc() { return chotLucUtc; }
    public void setChotLucUtc(LocalDateTime chotLucUtc) { this.chotLucUtc = chotLucUtc; }

    public Integer getMaTKMo() { return maTKMo; }
    public void setMaTKMo(Integer maTKMo) { this.maTKMo = maTKMo; }

    public String getTenNguoiMo() { return tenNguoiMo; }
    public void setTenNguoiMo(String tenNguoiMo) { this.tenNguoiMo = tenNguoiMo; }

    public Integer getMaNhanVien() { return maNhanVien; }
    public void setMaNhanVien(Integer maNhanVien) { this.maNhanVien = maNhanVien; }

    public String getTenNhanVien() {
        if (dsTenNhanVien != null && !dsTenNhanVien.isEmpty()) {
            return String.join(", ", dsTenNhanVien);
        }
        return (tenNhanVien != null && !tenNhanVien.trim().isEmpty()) ? tenNhanVien : tenNguoiMo;
    }
    public void setTenNhanVien(String tenNhanVien) { this.tenNhanVien = tenNhanVien; }

    public List<Integer> getDsMaNhanVien() { return dsMaNhanVien; }
    public void setDsMaNhanVien(List<Integer> dsMaNhanVien) {
        this.dsMaNhanVien = dsMaNhanVien != null ? dsMaNhanVien : new ArrayList<>();
    }

    public List<String> getDsTenNhanVien() { return dsTenNhanVien; }
    public void setDsTenNhanVien(List<String> dsTenNhanVien) {
        this.dsTenNhanVien = dsTenNhanVien != null ? dsTenNhanVien : new ArrayList<>();
    }

    public int getSoLuongNhanVien() {
        if (dsMaNhanVien != null && !dsMaNhanVien.isEmpty()) return dsMaNhanVien.size();
        return maNhanVien != null ? 1 : 0;
    }

    public String getDanhSachNhanVienLabel() {
        if (dsTenNhanVien != null && !dsTenNhanVien.isEmpty()) {
            return dsTenNhanVien.size() + " NV: " + String.join(", ", dsTenNhanVien);
        }
        if (maNhanVien != null && tenNhanVien != null && !tenNhanVien.trim().isEmpty()) {
            return "1 NV: " + tenNhanVien;
        }
        return (tenNguoiMo != null && !tenNguoiMo.trim().isEmpty()) ? tenNguoiMo : "Quầy bán vé";
    }

    public Integer getMaTKChot() { return maTKChot; }
    public void setMaTKChot(Integer maTKChot) { this.maTKChot = maTKChot; }

    public String getTenNguoiChot() { return tenNguoiChot; }
    public void setTenNguoiChot(String tenNguoiChot) { this.tenNguoiChot = tenNguoiChot; }

    public BigDecimal getTienDauCa() { return tienDauCa; }
    public void setTienDauCa(BigDecimal tienDauCa) { this.tienDauCa = tienDauCa; }

    public long getSoHoaDonLap() { return soHoaDonLap; }
    public void setSoHoaDonLap(long soHoaDonLap) { this.soHoaDonLap = soHoaDonLap; }

    public long getSoHoaDonDaThu() { return soHoaDonDaThu; }
    public void setSoHoaDonDaThu(long soHoaDonDaThu) { this.soHoaDonDaThu = soHoaDonDaThu; }

    public BigDecimal getTongHoaDonDaThu() { return tongHoaDonDaThu; }
    public void setTongHoaDonDaThu(BigDecimal tongHoaDonDaThu) { this.tongHoaDonDaThu = tongHoaDonDaThu; }

    public BigDecimal getTongGiamGia() { return tongGiamGia; }
    public void setTongGiamGia(BigDecimal tongGiamGia) { this.tongGiamGia = tongGiamGia; }

    public BigDecimal getDoanhThuGross() { return doanhThuGross; }
    public void setDoanhThuGross(BigDecimal doanhThuGross) { this.doanhThuGross = doanhThuGross; }

    public BigDecimal getTienCocDaDoiTru() { return tienCocDaDoiTru; }
    public void setTienCocDaDoiTru(BigDecimal tienCocDaDoiTru) { this.tienCocDaDoiTru = tienCocDaDoiTru; }

    public BigDecimal getTienMatHoaDon() { return tienMatHoaDon; }
    public void setTienMatHoaDon(BigDecimal tienMatHoaDon) { this.tienMatHoaDon = tienMatHoaDon; }

    public BigDecimal getThuKhongTienMat() { return thuKhongTienMat; }
    public void setThuKhongTienMat(BigDecimal thuKhongTienMat) { this.thuKhongTienMat = thuKhongTienMat; }

    public BigDecimal getThuChuyenKhoan() { return thuChuyenKhoan; }
    public void setThuChuyenKhoan(BigDecimal thuChuyenKhoan) { this.thuChuyenKhoan = thuChuyenKhoan; }

    public BigDecimal getThuThePOS() { return thuThePOS; }
    public void setThuThePOS(BigDecimal thuThePOS) { this.thuThePOS = thuThePOS; }

    public BigDecimal getTongPhieuThu() { return tongPhieuThu; }
    public void setTongPhieuThu(BigDecimal tongPhieuThu) { this.tongPhieuThu = tongPhieuThu; }

    public BigDecimal getTongPhieuChi() { return tongPhieuChi; }
    public void setTongPhieuChi(BigDecimal tongPhieuChi) { this.tongPhieuChi = tongPhieuChi; }

    public BigDecimal getTienKetDuKien() { return tienKetDuKien; }
    public void setTienKetDuKien(BigDecimal tienKetDuKien) { this.tienKetDuKien = tienKetDuKien; }

    public BigDecimal getTienThucDem() { return tienThucDem; }
    public void setTienThucDem(BigDecimal tienThucDem) { this.tienThucDem = tienThucDem; }

    public BigDecimal getChenhLech() { return chenhLech; }
    public void setChenhLech(BigDecimal chenhLech) { this.chenhLech = chenhLech; }

    public String getGhiChuChot() { return ghiChuChot; }
    public void setGhiChuChot(String ghiChuChot) { this.ghiChuChot = ghiChuChot; }
}
