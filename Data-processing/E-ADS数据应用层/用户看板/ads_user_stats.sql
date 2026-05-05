-- ============================================================
-- ADS - 用户看板 - 用户综合统计
-- 来源: dws_trade_user_order_1d / payment_1d / register_1d
-- 粒度: 一行 = 一天的用户维度汇总
-- FineBI: 新注册趋势 / 下单用户数 / 支付转化率
-- ============================================================

USE hdo_ads;

DROP TABLE IF EXISTS hdo_ads.ads_user_stats;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_ads.ads_user_stats
(
    dt                       STRING         COMMENT '统计日期',
    register_count           BIGINT         COMMENT '注册人数',
    order_user_count         BIGINT         COMMENT '下单人数',
    payment_user_count       BIGINT         COMMENT '支付人数',
    order_to_payment_rate    DECIMAL(16,4)  COMMENT '下单-支付转化率'
)
COMMENT 'ADS 用户综合统计(FineBI用户看板)'
ROW FORMAT DELIMITED FIELDS TERMINATED BY '\t'
STORED AS TEXTFILE
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_ads/ads_user_stats';


INSERT OVERWRITE TABLE hdo_ads.ads_user_stats
SELECT
    r.dt,
    NVL(r.register_count, 0)                        AS register_count,
    NVL(o.order_user_count, 0)                       AS order_user_count,
    NVL(p.payment_user_count, 0)                     AS payment_user_count,
    CASE WHEN NVL(o.order_user_count, 0) > 0
         THEN ROUND(p.payment_user_count / o.order_user_count, 4)
         ELSE 0 END                                  AS order_to_payment_rate
FROM (
    SELECT dt, register_count
    FROM hdo_dws.dws_user_user_register_1d
    WHERE dt BETWEEN '2026-04-20' AND '2026-04-26'
) r
LEFT JOIN (
    SELECT dt, COUNT(*) AS order_user_count
    FROM hdo_dws.dws_trade_user_order_1d
    WHERE dt BETWEEN '2026-04-20' AND '2026-04-26'
    GROUP BY dt
) o ON r.dt = o.dt
LEFT JOIN (
    SELECT dt, COUNT(*) AS payment_user_count
    FROM hdo_dws.dws_trade_user_payment_1d
    WHERE dt BETWEEN '2026-04-20' AND '2026-04-26'
    GROUP BY dt
) p ON r.dt = p.dt;


SELECT * FROM hdo_ads.ads_user_stats;