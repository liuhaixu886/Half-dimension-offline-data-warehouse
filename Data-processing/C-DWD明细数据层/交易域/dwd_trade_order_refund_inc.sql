-- ============================================================
-- DWD - 交易域 - 退单申请事务事实表
-- 来源: ods_order_refund_info ⨝ ods_order_info(取省份等)
-- 粒度: 一行 = 一笔退单申请(订单 + sku 级)
-- 分区: 按退单申请日期 create_time
-- ============================================================

USE hdo_dwd;

DROP TABLE IF EXISTS hdo_dwd.dwd_trade_order_refund_inc;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_dwd.dwd_trade_order_refund_inc
(
    id                  BIGINT         COMMENT '退单id(主键)',
    order_id            BIGINT         COMMENT '订单id',
    user_id             BIGINT         COMMENT '用户id',
    sku_id              BIGINT         COMMENT 'sku id',
    province_id         INT            COMMENT '省份id',
    refund_type         STRING         COMMENT '退款类型编码(仅退款/退货退款)',
    refund_reason_type  STRING         COMMENT '退款原因类型编码',
    refund_reason_txt   STRING         COMMENT '退款原因内容',
    refund_num          BIGINT         COMMENT '退货件数',
    refund_amount       DECIMAL(16,2)  COMMENT '退款金额',
    refund_status       STRING         COMMENT '退款状态(0待审批 1已退款)',
    create_time         STRING         COMMENT '退单申请时间'
)
COMMENT 'DWD 退单申请事务事实'
PARTITIONED BY (dt STRING COMMENT '退单申请日期')
STORED AS ORC
TBLPROPERTIES ('orc.compress' = 'snappy')
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_dwd/dwd_trade_order_refund_inc';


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


INSERT OVERWRITE TABLE hdo_dwd.dwd_trade_order_refund_inc PARTITION (dt)
SELECT
    ri.id,
    ri.order_id,
    ri.user_id,
    ri.sku_id,
    oi.province_id,
    ri.refund_type,
    ri.refund_reason_type,
    ri.refund_reason_txt,
    ri.refund_num,
    ri.refund_amount,
    ri.refund_status,
    ri.create_time,
    SUBSTR(ri.create_time, 1, 10) AS dt
FROM hdo_ods.ods_order_refund_info ri
LEFT JOIN hdo_ods.ods_order_info oi
  ON ri.order_id = oi.id
 AND oi.dt = ri.dt
WHERE ri.dt BETWEEN '2026-04-20' AND '2026-04-26'
  AND SUBSTR(ri.create_time, 1, 10) BETWEEN '2026-04-20' AND '2026-04-26';

SELECT * FROM hdo_dwd.dwd_trade_order_refund_inc WHERE dt BETWEEN '2026-04-20' AND '2026-04-26';
