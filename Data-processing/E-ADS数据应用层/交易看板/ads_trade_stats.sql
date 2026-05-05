-- ============================================================
-- ADS - 交易看板 - 交易综合统计
-- 来源: dws_trade_user_order_1d / payment_1d / refund_1d
-- 粒度: 一行 = 一天的全平台交易汇总
-- FineBI: GMV趋势线 / 订单数柱状图 / 客单价 / 退款率
-- ============================================================

CREATE DATABASE IF NOT EXISTS hdo_ads
    LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_ads';

USE hdo_ads;

DROP TABLE IF EXISTS hdo_ads.ads_trade_stats;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_ads.ads_trade_stats
(
    dt                       STRING         COMMENT '统计日期',
    order_count              BIGINT         COMMENT '下单数',
    order_user_count         BIGINT         COMMENT '下单人数',
    order_original_amount    DECIMAL(16,2)  COMMENT '原始总金额',
    activity_reduce_amount   DECIMAL(16,2)  COMMENT '活动优惠总额',
    coupon_reduce_amount     DECIMAL(16,2)  COMMENT '优惠券优惠总额',
    order_total_amount       DECIMAL(16,2)  COMMENT 'GMV(实付总金额)',
    avg_order_amount         DECIMAL(16,2)  COMMENT '客单价(GMV/下单人数)',
    payment_count            BIGINT         COMMENT '支付订单数',
    payment_user_count       BIGINT         COMMENT '支付人数',
    payment_amount           DECIMAL(16,2)  COMMENT '支付总金额',
    refund_order_count       BIGINT         COMMENT '退单数',
    refund_user_count        BIGINT         COMMENT '退单人数',
    refund_amount            DECIMAL(16,2)  COMMENT '退款总额'
)
COMMENT 'ADS 交易综合统计(FineBI交易看板)'
ROW FORMAT DELIMITED FIELDS TERMINATED BY '\t'
STORED AS TEXTFILE
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_ads/ads_trade_stats';


INSERT OVERWRITE TABLE hdo_ads.ads_trade_stats
SELECT
    o.dt,
    NVL(o.order_count, 0),
    NVL(o.order_user_count, 0),
    NVL(o.order_original_amount, 0),
    NVL(o.activity_reduce_amount, 0),
    NVL(o.coupon_reduce_amount, 0),
    NVL(o.order_total_amount, 0),
    CASE WHEN NVL(o.order_user_count, 0) > 0
         THEN ROUND(o.order_total_amount / o.order_user_count, 2)
         ELSE 0 END                            AS avg_order_amount,
    NVL(p.payment_count, 0),
    NVL(p.payment_user_count, 0),
    NVL(p.payment_amount, 0),
    NVL(r.refund_order_count, 0),
    NVL(r.refund_user_count, 0),
    NVL(r.refund_amount, 0)
FROM (
    SELECT
        dt,
        SUM(order_count)              AS order_count,
        COUNT(*)                      AS order_user_count,
        SUM(order_original_amount)    AS order_original_amount,
        SUM(activity_reduce_amount)   AS activity_reduce_amount,
        SUM(coupon_reduce_amount)     AS coupon_reduce_amount,
        SUM(order_total_amount)       AS order_total_amount
    FROM hdo_dws.dws_trade_user_order_1d
    WHERE dt BETWEEN '2026-04-20' AND '2026-04-26'
    GROUP BY dt
) o
LEFT JOIN (
    SELECT
        dt,
        SUM(payment_count)            AS payment_count,
        COUNT(*)                      AS payment_user_count,
        SUM(payment_amount)           AS payment_amount
    FROM hdo_dws.dws_trade_user_payment_1d
    WHERE dt BETWEEN '2026-04-20' AND '2026-04-26'
    GROUP BY dt
) p ON o.dt = p.dt
LEFT JOIN (
    SELECT
        dt,
        SUM(refund_order_count)       AS refund_order_count,
        COUNT(*)                      AS refund_user_count,
        SUM(refund_amount)            AS refund_amount
    FROM hdo_dws.dws_trade_user_order_refund_1d
    WHERE dt BETWEEN '2026-04-20' AND '2026-04-26'
    GROUP BY dt
) r ON o.dt = r.dt;


SELECT * FROM hdo_ads.ads_trade_stats;