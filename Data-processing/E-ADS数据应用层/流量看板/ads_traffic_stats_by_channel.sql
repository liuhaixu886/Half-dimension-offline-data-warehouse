-- ============================================================
-- ADS - 流量看板 - 渠道流量统计
-- 来源: dws_traffic_session_page_view_1d
-- 粒度: 一行 = 一个渠道一天的流量汇总
-- FineBI: 渠道UV对比 / 渠道跳出率 / 渠道人均页面数
-- ============================================================

USE hdo_ads;

DROP TABLE IF EXISTS hdo_ads.ads_traffic_stats_by_channel;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_ads.ads_traffic_stats_by_channel
(
    dt                       STRING         COMMENT '统计日期',
    ch                       STRING         COMMENT '渠道',
    uv_count                 BIGINT         COMMENT '独立访客数(UV)',
    new_uv_count             BIGINT         COMMENT '新访客数',
    session_count            BIGINT         COMMENT '会话数',
    page_count               BIGINT         COMMENT '浏览页面数',
    during_time_sum          BIGINT         COMMENT '总停留时长(毫秒)',
    avg_page_per_session     DECIMAL(16,2)  COMMENT '每次会话平均页面数',
    avg_during_per_session   DECIMAL(16,2)  COMMENT '每次会话平均停留时长(毫秒)',
    bounce_count             BIGINT         COMMENT '跳出次数',
    bounce_rate              DECIMAL(16,4)  COMMENT '跳出率'
)
COMMENT 'ADS 渠道流量统计(FineBI流量看板)'
ROW FORMAT DELIMITED FIELDS TERMINATED BY '\t'
STORED AS TEXTFILE
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_ads/ads_traffic_stats_by_channel';


INSERT OVERWRITE TABLE hdo_ads.ads_traffic_stats_by_channel
SELECT
    dt,
    ch,
    COUNT(DISTINCT mid)                                              AS uv_count,
    COUNT(DISTINCT CASE WHEN is_new = '1' THEN mid END)             AS new_uv_count,
    SUM(session_count)                                               AS session_count,
    SUM(page_count)                                                  AS page_count,
    SUM(during_time_sum)                                             AS during_time_sum,
    CASE WHEN SUM(session_count) > 0
         THEN ROUND(SUM(page_count) / SUM(session_count), 2)
         ELSE 0 END                                                  AS avg_page_per_session,
    CASE WHEN SUM(session_count) > 0
         THEN ROUND(SUM(during_time_sum) / SUM(session_count), 2)
         ELSE 0 END                                                  AS avg_during_per_session,
    SUM(bounce_count)                                                AS bounce_count,
    CASE WHEN SUM(session_count) > 0
         THEN ROUND(SUM(bounce_count) / SUM(session_count), 4)
         ELSE 0 END                                                  AS bounce_rate
FROM hdo_dws.dws_traffic_session_page_view_1d
WHERE dt BETWEEN '2026-04-20' AND '2026-04-26'
GROUP BY dt, ch;



SELECT * FROM hdo_ads.ads_traffic_stats_by_channel;