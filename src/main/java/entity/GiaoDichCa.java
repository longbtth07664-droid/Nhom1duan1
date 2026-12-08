package entity;

import java.math.BigDecimal;
import java.text.DecimalFormat;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.ZoneOffset;
import java.time.format.DateTimeFormatter;

public class GiaoDichCa {
    private Long maGiaoDich;
    private Integer maCa;
    private Integer maTK;
    private String tenNhanVien;
    private LocalDateTime ghiLucUtc;
    private String loai; // BAN, THU, CHI
    private BigDecimal soTien = BigDecimal.ZERO;
    private boolean tienMat;
    private String noiDung;
    private boolean laTienCoc;
    private String maYeuCau;
    private Long maPhieuCoc;
    private Integer maDatVe;
    private Integer maThanhToan;
    private BigDecimal tongHoaDon;
    private String phuongThuc;

    public String getGhiLucVnFormatted() {
        if (ghiLucUtc == null) return "";
        return ghiLucUtc.atZone(ZoneOffset.UTC)
                .withZoneSameInstant(ZoneId.of("Asia/Ho_Chi_Minh"))
                .format(DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm:ss"));
    }

    public String getSoTienFormatted() {
        if (soTien == null) return "0 đ";
        return new DecimalFormat("#,##0").format(soTien) + " đ";
    }

    public String getTongHoaDonFormatted() {
        if (tongHoaDon == null) return "";
        return new DecimalFormat("#,##0").format(tongHoaDon) + " đ";
    }

    public Long getMaGiaoDich() { return maGiaoDich; }
    public void setMaGiaoDich(Long maGiaoDich) { this.maGiaoDich = maGiaoDich; }

    public Integer getMaCa() { return maCa; }
    public void setMaCa(Integer maCa) { this.maCa = maCa; }

    public Integer getMaTK() { return maTK; }
    public void setMaTK(Integer maTK) { this.maTK = maTK; }

    public String getTenNhanVien() { return tenNhanVien; }
    public void setTenNhanVien(String tenNhanVien) { this.tenNhanVien = tenNhanVien; }

    public LocalDateTime getGhiLucUtc() { return ghiLucUtc; }
    public void setGhiLucUtc(LocalDateTime ghiLucUtc) { this.ghiLucUtc = ghiLucUtc; }

    public String getLoai() { return loai; }
    public void setLoai(String loai) { this.loai = loai; }

    public BigDecimal getSoTien() { return soTien; }
    public void setSoTien(BigDecimal soTien) { this.soTien = soTien; }

    public boolean isTienMat() { return tienMat; }
    public void setTienMat(boolean tienMat) { this.tienMat = tienMat; }

    public String getNoiDung() { return noiDung; }
    public void setNoiDung(String noiDung) { this.noiDung = noiDung; }

    public boolean isLaTienCoc() { return laTienCoc; }
    public void setLaTienCoc(boolean laTienCoc) { this.laTienCoc = laTienCoc; }

    public String getMaYeuCau() { return maYeuCau; }
    public void setMaYeuCau(String maYeuCau) { this.maYeuCau = maYeuCau; }

    public Long getMaPhieuCoc() { return maPhieuCoc; }
    public void setMaPhieuCoc(Long maPhieuCoc) { this.maPhieuCoc = maPhieuCoc; }

    public Integer getMaDatVe() { return maDatVe; }
    public void setMaDatVe(Integer maDatVe) { this.maDatVe = maDatVe; }

    public Integer getMaThanhToan() { return maThanhToan; }
    public void setMaThanhToan(Integer maThanhToan) { this.maThanhToan = maThanhToan; }

    public BigDecimal getTongHoaDon() { return tongHoaDon; }
    public void setTongHoaDon(BigDecimal tongHoaDon) { this.tongHoaDon = tongHoaDon; }

    public String getPhuongThuc() { return phuongThuc; }
    public void setPhuongThuc(String phuongThuc) { this.phuongThuc = phuongThuc; }
}
