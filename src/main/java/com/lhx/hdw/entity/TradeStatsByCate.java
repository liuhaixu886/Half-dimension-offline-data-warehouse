package com.lhx.hdw.entity;

import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDate;

@Data
public class TradeStatsByCate {
    private LocalDate dt;
    private Long category1Id;
    private String category1Name;
    private Long category2Id;
    private String category2Name;
    private Long category3Id;
    private String category3Name;
    private Long orderCount;
    private Long orderSkuCount;
    private Long orderUserCount;
    private BigDecimal orderTotalAmount;
}
