-- ============================================================
-- ADS - 用户看板 - 行为转化漏斗
-- 来源: dws_traffic_session_page_view_1d / dwd_trade_order_detail_inc / dwd_trade_pay_detail_suc_inc
-- 粒度: 一行 = 一天的全漏斗汇总
-- FineBI: 浏览→下单→支付 转化漏斗图
-- ============================================================

USE hdo_ads;

DROP TABLE IF EXISTS hdo_ads.ads_user_action_convert;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_ads.ads_user_action_convert
(
    dt                       STRING         COMMENT '统计日期',
    visit_user_count         BIGINT         COMMENT '浏览人数(UV)',
    cart_user_count          BIGINT         COMMENT '加购人数',
    order_user_count         BIGINT         COMMENT '下单人数',
    payment_user_count       BIGINT         COMMENT '支付人数',
    visit_to_cart_rate       DECIMAL(16,4)  COMMENT '浏览-加购转化率',
    cart_to_order_rate       DECIMAL(16,4)  COMMENT '加购-下单转化率',
    order_to_payment_rate    DECIMAL(16,4)  COMMENT '下单-支付转化率'
)
COMMENT 'ADS 行为转化漏斗(FineBI用户看板)'
ROW FORMAT DELIMITED FIELDS TERMINATED BY '\t'
STORED AS TEXTFILE
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_ads/ads_user_action_convert';


INSERT OVERWRITE TABLE hdo_ads.ads_user_action_convert
SELECT
    v.dt,
    NVL(v.visit_user_count, 0)                       AS visit_user_count,
    NVL(c.cart_user_count, 0)                         AS cart_user_count,
    NVL(o.order_user_count, 0)                        AS order_user_count,
    NVL(p.payment_user_count, 0)                      AS payment_user_count,
    CASE WHEN NVL(v.visit_user_count, 0) > 0
         THEN ROUND(c.cart_user_count / v.visit_user_count, 4)
         ELSE 0 END                                   AS visit_to_cart_rate,
    CASE WHEN NVL(c.cart_user_count, 0) > 0
         THEN ROUND(o.order_user_count / c.cart_user_count, 4)
         ELSE 0 END                                   AS cart_to_order_rate,
    CASE WHEN NVL(o.order_user_count, 0) > 0
         THEN ROUND(p.payment_user_count / o.order_user_count, 4)
         ELSE 0 END                                   AS order_to_payment_rate
FROM (
    -- 浏览UV: 按设备去重
    SELECT dt, COUNT(DISTINCT mid) AS visit_user_count
    FROM hdo_dws.dws_traffic_session_page_view_1d
    WHERE dt BETWEEN '2026-04-20' AND '2026-04-26'
    GROUP BY dt
) v
LEFT JOIN (
    -- 加购人数
    SELECT dt, COUNT(DISTINCT user_id) AS cart_user_count
    FROM hdo_dwd.dwd_interaction_cart_add_inc
    WHERE dt BETWEEN '2026-04-20' AND '2026-04-26'
    GROUP BY dt
) c ON v.dt = c.dt
LEFT JOIN (
    -- 下单人数
    SELECT dt, COUNT(DISTINCT user_id) AS order_user_count
    FROM hdo_dwd.dwd_trade_order_detail_inc
    WHERE dt BETWEEN '2026-04-20' AND '2026-04-26'
    GROUP BY dt
) o ON v.dt = o.dt
LEFT JOIN (
    -- 支付人数
    SELECT dt, COUNT(DISTINCT user_id) AS payment_user_count
    FROM hdo_dwd.dwd_trade_pay_detail_suc_inc
    WHERE dt BETWEEN '2026-04-20' AND '2026-04-26'
    GROUP BY dt
) p ON v.dt = p.dt;


SELECT * FROM hdo_ads.ads_user_action_convert;
