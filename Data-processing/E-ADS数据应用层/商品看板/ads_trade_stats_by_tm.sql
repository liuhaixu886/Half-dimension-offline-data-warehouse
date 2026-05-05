-- ============================================================
-- ADS - 商品看板 - 品牌交易统计
-- 来源: dws_trade_sku_order_1d
-- 粒度: 一行 = 一个品牌一天的交易汇总
-- FineBI: 品牌GMV排行 / 品牌订单量柱状图
-- ============================================================

USE hdo_ads;

DROP TABLE IF EXISTS hdo_ads.ads_trade_stats_by_tm;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_ads.ads_trade_stats_by_tm
(
    dt                       STRING         COMMENT '统计日期',
    tm_id                    BIGINT         COMMENT '品牌id',
    tm_name                  STRING         COMMENT '品牌名称',
    order_count              BIGINT         COMMENT '下单数',
    order_sku_count          BIGINT         COMMENT '下单件数',
    order_user_count         BIGINT         COMMENT '下单人数',
    order_original_amount    DECIMAL(16,2)  COMMENT '原始金额',
    activity_reduce_amount   DECIMAL(16,2)  COMMENT '活动优惠金额',
    coupon_reduce_amount     DECIMAL(16,2)  COMMENT '优惠券优惠金额',
    order_total_amount       DECIMAL(16,2)  COMMENT 'GMV(实付金额)'
)
COMMENT 'ADS 品牌交易统计(FineBI商品看板)'
ROW FORMAT DELIMITED FIELDS TERMINATED BY '\t'
STORED AS TEXTFILE
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_ads/ads_trade_stats_by_tm';


INSERT OVERWRITE TABLE hdo_ads.ads_trade_stats_by_tm
SELECT
    dt,
    tm_id,
    tm_name,
    SUM(order_count)              AS order_count,
    SUM(order_sku_count)          AS order_sku_count,
    SUM(order_user_count)         AS order_user_count,
    SUM(order_original_amount)    AS order_original_amount,
    SUM(activity_reduce_amount)   AS activity_reduce_amount,
    SUM(coupon_reduce_amount)     AS coupon_reduce_amount,
    SUM(order_total_amount)       AS order_total_amount
FROM hdo_dws.dws_trade_sku_order_1d
WHERE dt BETWEEN '2026-04-20' AND '2026-04-26'
GROUP BY dt, tm_id, tm_name;

SELECT * FROM hdo_ads.ads_trade_stats_by_tm;
