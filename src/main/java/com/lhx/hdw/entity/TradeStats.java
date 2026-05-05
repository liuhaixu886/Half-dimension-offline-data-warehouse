package com.lhx.hdw.entity;

import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDate;

@Data
public class TradeStats {
    private LocalDate dt;
    private Long orderCount;
    private Long orderUserCount;
    private BigDecimal orderOriginalAmount;
    private BigDecimal activityReduceAmount;
    private BigDecimal couponReduceAmount;
    private BigDecimal orderTotalAmount;
    private BigDecimal avgOrderAmount;
    private Long paymentCount;
    private Long paymentUserCount;
    private BigDecimal paymentAmount;
    private Long refundOrderCount;
    private Long refundUserCount;
    private BigDecimal refundAmount;
}
