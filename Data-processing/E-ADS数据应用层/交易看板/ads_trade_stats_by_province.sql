-- ============================================================
-- ADS - 交易看板 - 各省份交易统计
-- 来源: dws_trade_province_order_1d
-- FineBI: 省份地图热力 / 大区柱状对比
-- ============================================================

USE hdo_ads;

DROP TABLE IF EXISTS hdo_ads.ads_trade_stats_by_province;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_ads.ads_trade_stats_by_province
(
    dt                       STRING         COMMENT '统计日期',
    province_id              INT            COMMENT '省份id',
    province_name            STRING         COMMENT '省份名称',
    region_id                STRING         COMMENT '大区id',
    region_name              STRING         COMMENT '大区名称',
    order_count              BIGINT         COMMENT '下单数',
    order_user_count         BIGINT         COMMENT '下单人数',
    order_total_amount       DECIMAL(16,2)  COMMENT 'GMV'
)
COMMENT 'ADS 各省份交易统计(FineBI地区看板)'
ROW FORMAT DELIMITED FIELDS TERMINATED BY '\t'
STORED AS TEXTFILE
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_ads/ads_trade_stats_by_province';


INSERT OVERWRITE TABLE hdo_ads.ads_trade_stats_by_province
SELECT
    dt,
    province_id,
    province_name,
    region_id,
    region_name,
    order_count,
    order_user_count,
    order_total_amount
FROM hdo_dws.dws_trade_province_order_1d
WHERE dt BETWEEN '2026-04-20' AND '2026-04-26';


SELECT province_id,
       province_name,
       sum(order_count),
       sum(order_user_count),
       sum(order_total_amount)
    FROM hdo_ads.ads_trade_stats_by_province
    WHERE dt = '2026-04-25'
    GROUP BY province_id,province_name
;

