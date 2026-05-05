-- ============================================================
-- DWS - 交易域 - 用户粒度下单1日汇总
-- 来源: dwd_trade_order_detail_inc
-- 粒度: 一行 = 一个用户一天的下单汇总
-- ============================================================

CREATE DATABASE IF NOT EXISTS hdo_dws
    LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_dws';

USE hdo_dws;

DROP TABLE IF EXISTS hdo_dws.dws_trade_user_order_1d;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_dws.dws_trade_user_order_1d
(
    user_id                  BIGINT         COMMENT '用户id',
    order_count              BIGINT         COMMENT '下单次数',
    order_sku_count          BIGINT         COMMENT '下单商品件数',
    order_original_amount    DECIMAL(16,2)  COMMENT '原始金额',
    activity_reduce_amount   DECIMAL(16,2)  COMMENT '活动优惠金额',
    coupon_reduce_amount     DECIMAL(16,2)  COMMENT '优惠券优惠金额',
    order_total_amount       DECIMAL(16,2)  COMMENT '实付金额'
)
COMMENT 'DWS 用户粒度下单1日汇总'
PARTITIONED BY (dt STRING COMMENT '统计日期')
STORED AS ORC
TBLPROPERTIES ('orc.compress' = 'snappy')
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_dws/dws_trade_user_order_1d';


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


INSERT OVERWRITE TABLE hdo_dws.dws_trade_user_order_1d PARTITION (dt)
SELECT
    user_id,
    COUNT(DISTINCT order_id)                   AS order_count,
    SUM(sku_num)                               AS order_sku_count,
    SUM(original_amount)                       AS order_original_amount,
    SUM(split_activity_amount)                 AS activity_reduce_amount,
    SUM(split_coupon_amount)                   AS coupon_reduce_amount,
    SUM(split_total_amount)                    AS order_total_amount,
    dt
FROM hdo_dwd.dwd_trade_order_detail_inc
WHERE dt BETWEEN '2026-04-20' AND '2026-04-26'
GROUP BY user_id, dt;
