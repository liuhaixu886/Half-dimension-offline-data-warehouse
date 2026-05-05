-- ============================================================
-- ADS - 商品看板 - 品类交易统计
-- 来源: dws_trade_sku_order_1d
-- 粒度: 一行 = 一个一级品类一天的交易汇总
-- FineBI: 品类GMV占比饼图 / 品类趋势对比
-- ============================================================

USE hdo_ads;

DROP TABLE IF EXISTS hdo_ads.ads_trade_stats_by_cate;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_ads.ads_trade_stats_by_cate
(
    dt                       STRING         COMMENT '统计日期',
    category1_id             BIGINT         COMMENT '一级分类id',
    category1_name           STRING         COMMENT '一级分类名',
    category2_id             BIGINT         COMMENT '二级分类id',
    category2_name           STRING         COMMENT '二级分类名',
    category3_id             BIGINT         COMMENT '三级分类id',
    category3_name           STRING         COMMENT '三级分类名',
    order_count              BIGINT         COMMENT '下单数',
    order_sku_count          BIGINT         COMMENT '下单件数',
    order_user_count         BIGINT         COMMENT '下单人数',
    order_total_amount       DECIMAL(16,2)  COMMENT 'GMV(实付金额)'
)
COMMENT 'ADS 品类交易统计(FineBI商品看板)'
ROW FORMAT DELIMITED FIELDS TERMINATED BY '\t'
STORED AS TEXTFILE
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_ads/ads_trade_stats_by_cate';


INSERT OVERWRITE TABLE hdo_ads.ads_trade_stats_by_cate
SELECT
    dt,
    category1_id,
    category1_name,
    category2_id,
    category2_name,
    category3_id,
    category3_name,
    SUM(order_count)              AS order_count,
    SUM(order_sku_count)          AS order_sku_count,
    SUM(order_user_count)         AS order_user_count,
    SUM(order_total_amount)       AS order_total_amount
FROM hdo_dws.dws_trade_sku_order_1d
WHERE dt BETWEEN '2026-04-20' AND '2026-04-26'
GROUP BY dt, category1_id, category1_name, category2_id, category2_name, category3_id, category3_name;


SELECT * FROM hdo_ads.ads_trade_stats_by_cate;
