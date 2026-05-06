package com.lhx.hdw.entity;

import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDate;

@Data
public class SkuCartFavorTop {
    private LocalDate dt;
    private Long skuId;
    private String skuName;
    private Long tmId;
    private String tmName;
    private Long category1Id;
    private String category1Name;
    private Long favorAddCount;
    private Long cartAddCount;
    private Long cartAddNum;
    private Long commentCount;
    private Long goodCommentCount;
    private BigDecimal goodCommentRate;
    private BigDecimal price;
}
