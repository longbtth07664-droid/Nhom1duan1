package util;

import java.math.BigDecimal;

/** Giới hạn thực của DECIMAL(18,2) trong SQL Server. */
public final class GiaDanhMuc {
    public static final BigDecimal TOI_DA = new BigDecimal("9999999999999999.99");
    private GiaDanhMuc() {}
}
