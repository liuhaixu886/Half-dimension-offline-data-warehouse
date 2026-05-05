package com.lhx.hdw.entity;

import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDate;

@Data
public class UserStats {
    private LocalDate dt;
    private Long registerCount;
    private Long orderUserCount;
    private Long paymentUserCount;
    private BigDecimal orderToPaymentRate;
}
