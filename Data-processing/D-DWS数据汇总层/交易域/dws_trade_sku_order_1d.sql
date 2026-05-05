-- ============================================================
-- DWS - 交易域 - SKU粒度下单1日汇总
-- 来源: dwd_trade_order_detail_inc ⨝ dim_sku_info
-- 粒度: 一行 = 一个SKU一天的下单汇总(冗余品牌+品类维度)
-- ============================================================

USE hdo_dws;

DROP TABLE IF EXISTS hdo_dws.dws_trade_sku_order_1d;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_dws.dws_trade_sku_order_1d
(
    sku_id                   BIGINT         COMMENT 'SKU id',
    sku_name                 STRING         COMMENT 'SKU名称',
    spu_id                   BIGINT         COMMENT 'SPU id',
    spu_name                 STRING         COMMENT 'SPU名称',
    tm_id                    BIGINT         COMMENT '品牌id',
    tm_name                  STRING         COMMENT '品牌名称',
    category1_id             BIGINT         COMMENT '一级分类id',
    category1_name           STRING         COMMENT '一级分类名',
    category2_id             BIGINT         COMMENT '二级分类id',
    category2_name           STRING         COMMENT '二级分类名',
    category3_id             BIGINT         COMMENT '三级分类id',
    category3_name           STRING         COMMENT '三级分类名',
    order_count              BIGINT         COMMENT '被下单次数(按订单去重)',
    order_sku_count          BIGINT         COMMENT '被下单件数',
    order_user_count         BIGINT         COMMENT '下单用户数',
    order_original_amount    DECIMAL(16,2)  COMMENT '原始金额',
    activity_reduce_amount   DECIMAL(16,2)  COMMENT '活动优惠金额',
    coupon_reduce_amount     DECIMAL(16,2)  COMMENT '优惠券优惠金额',
    order_total_amount       DECIMAL(16,2)  COMMENT '实付金额'
)
COMMENT 'DWS SKU粒度下单1日汇总'
PARTITIONED BY (dt STRING COMMENT '统计日期')
STORED AS ORC
TBLPROPERTIES ('orc.compress' = 'snappy')
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_dws/dws_trade_sku_order_1d';


-- ═══════════════════════════════════════════════════════════
-- ETL 预处理：防数据倾斜 + 防小文件 + 动态分区
-- ═══════════════════════════════════════════════════════════

-- ① 动态分区
SET hive.exec.dynamic.partition=true;
SET hive.exec.dynamic.partition.mode=nonstrict;

-- ② 数据倾斜防护
SET hive.optimize.skewjoin=true;
SET hive.skewjoin.key=100000;
SET hive.optimize.skewjoin.compiletime=true;
SET hive.auto.convert.join=true;
SET hive.mapjoin.smalltable.filesize=50000000;
SET hive.optimize.dynamic.partition.hashjoin=true;

-- ③ 小文件合并
SET hive.merge.mapfiles=true;
SET hive.merge.mapredfiles=true;
SET hive.merge.size.per.task=256000000;
SET hive.merge.smallfiles.avgsize=128000000;

-- ④ Reducer 并行度控制
SET hive.exec.reducers.bytes.per.reducer=256000000;
SET hive.exec.reducers.max=200;

-- ⑤ 输出压缩
SET hive.exec.compress.output=true;
SET mapreduce.output.fileoutputformat.compress.codec=org.apache.hadoop.io.compress.SnappyCodec;


INSERT OVERWRITE TABLE hdo_dws.dws_trade_sku_order_1d PARTITION (dt)
SELECT
    od.sku_id,
    sku.sku_name,
    sku.spu_id,
    sku.spu_name,
    sku.tm_id,
    sku.tm_name,
    sku.category1_id,
    sku.category1_name,
    sku.category2_id,
    sku.category2_name,
    sku.category3_id,
    sku.category3_name,
    COUNT(DISTINCT od.order_id)                AS order_count,
    SUM(od.sku_num)                            AS order_sku_count,
    COUNT(DISTINCT od.user_id)                 AS order_user_count,
    SUM(od.original_amount)                    AS order_original_amount,
    SUM(od.split_activity_amount)              AS activity_reduce_amount,
    SUM(od.split_coupon_amount)                AS coupon_reduce_amount,
    SUM(od.split_total_amount)                 AS order_total_amount,
    od.dt
FROM hdo_dwd.dwd_trade_order_detail_inc od
LEFT JOIN hdo_dim.dim_sku_info sku
  ON od.sku_id = sku.sku_id
 AND sku.dt = od.dt
WHERE od.dt BETWEEN '2026-04-20' AND '2026-04-26'
GROUP BY
    od.sku_id,
    sku.sku_name,
    sku.spu_id,
    sku.spu_name,
    sku.tm_id,
    sku.tm_name,
    sku.category1_id,
    sku.category1_name,
    sku.category2_id,
    sku.category2_name,
    sku.category3_id,
    sku.category3_name,
    od.dt;
