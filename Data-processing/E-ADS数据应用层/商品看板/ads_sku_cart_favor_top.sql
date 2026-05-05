-- ============================================================
-- ADS - 商品看板 - 商品互动TOP排行
-- 来源: dws_interaction_sku_favor_add_1d
-- 粒度: 一行 = 一个SKU一天的互动汇总
-- FineBI: 收藏TOP10 / 加购TOP10 / 好评率排行
-- ============================================================

USE hdo_ads;

DROP TABLE IF EXISTS hdo_ads.ads_sku_cart_favor_top;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_ads.ads_sku_cart_favor_top
(
    dt                       STRING         COMMENT '统计日期',
    sku_id                   BIGINT         COMMENT 'SKU id',
    sku_name                 STRING         COMMENT 'SKU名称',
    tm_id                    BIGINT         COMMENT '品牌id',
    tm_name                  STRING         COMMENT '品牌名称',
    category1_id             BIGINT         COMMENT '一级分类id',
    category1_name           STRING         COMMENT '一级分类名',
    favor_add_count          BIGINT         COMMENT '收藏数',
    cart_add_count           BIGINT         COMMENT '加购次数',
    cart_add_num             BIGINT         COMMENT '加购件数',
    comment_count            BIGINT         COMMENT '评论数',
    good_comment_count       BIGINT         COMMENT '好评数',
    good_comment_rate        DECIMAL(16,4)  COMMENT '好评率'
)
COMMENT 'ADS 商品互动TOP排行(FineBI商品看板)'
ROW FORMAT DELIMITED FIELDS TERMINATED BY '\t'
STORED AS TEXTFILE
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_ads/ads_sku_cart_favor_top';


INSERT OVERWRITE TABLE hdo_ads.ads_sku_cart_favor_top
SELECT
    dt,
    sku_id,
    sku_name,
    tm_id,
    tm_name,
    category1_id,
    category1_name,
    favor_add_count,
    cart_add_count,
    cart_add_num,
    comment_count,
    good_comment_count,
    CASE WHEN NVL(comment_count, 0) > 0
         THEN ROUND(good_comment_count / comment_count, 4)
         ELSE 0 END                        AS good_comment_rate
FROM hdo_dws.dws_interaction_sku_favor_add_1d
WHERE dt BETWEEN '2026-04-20' AND '2026-04-26';


SELECT * FROM hdo_ads.ads_sku_cart_favor_top;
