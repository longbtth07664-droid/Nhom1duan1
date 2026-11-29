package entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@Entity
@Table(name = "DinhDang")
public class DinhDang {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "MaDinhDang", nullable = false)
    private Integer maDinhDang;

    @Column(name = "TenDinhDang", length = 50, nullable = false)
    private String tenDinhDang;

    @Column(name = "PhuThu", precision = 18, scale = 2)
    private BigDecimal phuThu = BigDecimal.ZERO;
}
