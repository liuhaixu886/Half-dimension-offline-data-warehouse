package com.lhx.hdw.entity;

import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDate;

@Data
public class TradeStatsByTm {
    private LocalDate dt;
    private Long tmId;
    private String tmName;
    private Long orderCount;
    private Long orderSkuCount;
    private Long orderUserCount;
    private BigDecimal orderOriginalAmount;
    private BigDecimal activityReduceAmount;
    private BigDecimal couponReduceAmount;
    private BigDecimal orderTotalAmount;
}
