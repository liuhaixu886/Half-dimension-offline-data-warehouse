package com.lhx.hdw.entity;

import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDate;

@Data
public class TrafficStatsByChannel {
    private LocalDate dt;
    private String ch;
    private Long uvCount;
    private Long newUvCount;
    private Long sessionCount;
    private Long pageCount;
    private Long duringTimeSum;
    private BigDecimal avgPagePerSession;
    private BigDecimal avgDuringPerSession;
    private Long bounceCount;
    private BigDecimal bounceRate;
}
