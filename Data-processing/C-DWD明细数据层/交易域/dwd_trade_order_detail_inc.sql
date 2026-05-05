
-- ============================================================
-- DWD - 交易域 - 下单事务事实表
-- 来源: ods_order_detail ⨝ ods_order_info
-- 粒度: 一行 = 一个订单中的一个 SKU
-- 刷新: 增量,按下单日期 dt 分区
-- ============================================================

CREATE DATABASE IF NOT EXISTS hdo_dwd
    LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_dwd';

USE hdo_dwd;

DROP TABLE IF EXISTS hdo_dwd.dwd_trade_order_detail_inc;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_dwd.dwd_trade_order_detail_inc
(
    id                       BIGINT         COMMENT '订单明细id(主键)',
    order_id                 BIGINT         COMMENT '订单id',
    user_id                  BIGINT         COMMENT '用户id',
    sku_id                   BIGINT         COMMENT 'sku id',
    province_id              INT            COMMENT '省份id',
    source_type              STRING         COMMENT '来源类型编码',
    source_id                BIGINT         COMMENT '来源编号',
    sku_num                  BIGINT         COMMENT '购买件数',
    original_amount          DECIMAL(16,2)  COMMENT '原始金额(下单价 * 件数)',
    split_activity_amount    DECIMAL(16,2)  COMMENT '活动优惠分摊金额',
    split_coupon_amount      DECIMAL(16,2)  COMMENT '优惠券优惠分摊金额',
    split_total_amount       DECIMAL(16,2)  COMMENT '实付分摊金额',
    order_status             STRING         COMMENT '订单状态(下单时)',
    payment_way              STRING         COMMENT '付款方式',
    create_time              STRING         COMMENT '下单时间',
    operate_time             STRING         COMMENT '订单操作时间',
    expire_time              STRING         COMMENT '订单失效时间',
    out_trade_no             STRING         COMMENT '第三方交易号'
)
COMMENT 'DWD 下单事务事实表'
PARTITIONED BY (dt STRING COMMENT '下单日期')
STORED AS ORC
TBLPROPERTIES ('orc.compress' = 'snappy')
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_dwd/dwd_trade_order_detail_inc';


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


INSERT OVERWRITE TABLE hdo_dwd.dwd_trade_order_detail_inc PARTITION (dt)
SELECT
    od.id,
    od.order_id,
    oi.user_id,
    od.sku_id,
    oi.province_id,
    od.source_type,
    od.source_id,
    od.sku_num,
    od.order_price * od.sku_num                                AS original_amount,
    NVL(od.split_activity_amount, 0)                           AS split_activity_amount,
    NVL(od.split_coupon_amount,   0)                           AS split_coupon_amount,
    NVL(od.split_total_amount,
        od.order_price * od.sku_num)                           AS split_total_amount,
    oi.order_status,
    oi.payment_way,
    od.create_time,
    oi.operate_time,
    oi.expire_time,
    oi.out_trade_no,
    SUBSTR(od.create_time, 1, 10)                              AS dt
FROM hdo_ods.ods_order_detail od
JOIN hdo_ods.ods_order_info  oi
  ON od.order_id = oi.id
 AND oi.dt = od.dt
WHERE od.dt BETWEEN '2026-04-20' AND '2026-04-26'
  AND SUBSTR(od.create_time, 1, 10) BETWEEN '2026-04-20' AND '2026-04-26';


SELECT * FROM hdo_dwd.dwd_trade_order_detail_inc WHERE dt BETWEEN '2026-04-20' AND '2026-04-26';
