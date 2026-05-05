package com.lhx.hdw.entity;

import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDate;

@Data
public class UserActionConvert {
    private LocalDate dt;
    private Long visitUserCount;
    private Long cartUserCount;
    private Long orderUserCount;
    private Long paymentUserCount;
    private BigDecimal visitToCartRate;
    private BigDecimal cartToOrderRate;
    private BigDecimal orderToPaymentRate;
}
