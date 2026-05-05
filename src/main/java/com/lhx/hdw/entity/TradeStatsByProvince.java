package com.lhx.hdw.entity;

import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDate;

@Data
public class TradeStatsByProvince {
    private LocalDate dt;
    private Integer provinceId;
    private String provinceName;
    private String regionId;
    private String regionName;
    private Long orderCount;
    private Long orderUserCount;
    private BigDecimal orderTotalAmount;
}
