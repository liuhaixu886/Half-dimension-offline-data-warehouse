-- ============================================================
-- DWD - 交易域 - 交易流程累积快照事实表
-- 粒度: 一行 = 一个订单(订单全生命周期: 下单→支付→完成→退款)
-- 设计:
--   ① 区间内"以下单日为锚"取订单
--   ② 用同区间的支付/完成/退款事件填充各时间点
--   ③ 终态分区:退款日 > 完成日 > 否则 9999-12-31(进行中)
-- 终态约定:
--   order_status 1004 已完成 / 1006 已退款
--   payment_status 1602 已支付; refund_status 0701 退款成功
-- ============================================================

USE hdo_dwd;

DROP TABLE IF EXISTS hdo_dwd.dwd_trade_trade_flow_acc;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_dwd.dwd_trade_trade_flow_acc
(
    order_id        BIGINT         COMMENT '订单id',
    user_id         BIGINT         COMMENT '用户id',
    province_id     INT            COMMENT '省份id',
    order_date      STRING         COMMENT '下单日期',
    order_time      STRING         COMMENT '下单时间',
    pay_date        STRING         COMMENT '支付日期',
    pay_time        STRING         COMMENT '支付时间',
    finish_date     STRING         COMMENT '订单完成日期',
    finish_time     STRING         COMMENT '订单完成时间',
    refund_date     STRING         COMMENT '退款日期',
    refund_time     STRING         COMMENT '退款时间',
    order_amount    DECIMAL(16,2)  COMMENT '下单金额',
    pay_amount      DECIMAL(16,2)  COMMENT '支付金额',
    refund_amount   DECIMAL(16,2)  COMMENT '退款金额',
    final_status    STRING         COMMENT '终态(0进行中 1004已完成 1006已退款)'
)
COMMENT 'DWD 订单全流程累积快照'
PARTITIONED BY (dt STRING COMMENT '终态日期,未终态=9999-12-31')
STORED AS ORC
TBLPROPERTIES ('orc.compress' = 'snappy')
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_dwd/dwd_trade_trade_flow_acc';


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


INSERT OVERWRITE TABLE hdo_dwd.dwd_trade_trade_flow_acc PARTITION (dt)
SELECT
    o.order_id,
    o.user_id,
    o.province_id,
    o.order_date,
    o.order_time,
    pay.pay_date,
    pay.pay_time,
    fin.finish_date,
    fin.finish_time,
    ref.refund_date,
    ref.refund_time,
    o.order_amount,
    pay.pay_amount,
    ref.refund_amount,
    CASE
        WHEN ref.refund_date IS NOT NULL THEN '1006'
        WHEN fin.finish_date IS NOT NULL THEN '1004'
        ELSE '0'
    END AS final_status,
    CASE
        WHEN ref.refund_date IS NOT NULL THEN ref.refund_date
        WHEN fin.finish_date IS NOT NULL THEN fin.finish_date
        ELSE '9999-12-31'
    END AS dt
FROM (
    SELECT
        oi.id                          AS order_id,
        oi.user_id                     AS user_id,
        oi.province_id                 AS province_id,
        SUBSTR(oi.create_time, 1, 10)  AS order_date,
        oi.create_time                 AS order_time,
        oi.total_amount                AS order_amount
    FROM hdo_ods.ods_order_info oi
    WHERE oi.dt BETWEEN '2026-04-20' AND '2026-04-26'
      AND SUBSTR(oi.create_time, 1, 10) BETWEEN '2026-04-20' AND '2026-04-26'
) o
LEFT JOIN (
    SELECT
        order_id,
        SUBSTR(MIN(callback_time), 1, 10) AS pay_date,
        MIN(callback_time)                AS pay_time,
        SUM(total_amount)                 AS pay_amount
    FROM hdo_ods.ods_payment_info
    WHERE dt BETWEEN '2026-04-20' AND '2026-04-26'
      AND payment_status = '1602'
    GROUP BY order_id
) pay ON o.order_id = pay.order_id
LEFT JOIN (
    SELECT
        order_id,
        SUBSTR(MIN(operate_time), 1, 10) AS finish_date,
        MIN(operate_time)                AS finish_time
    FROM hdo_ods.ods_order_status_log
    WHERE dt BETWEEN '2026-04-20' AND '2026-04-26'
      AND order_status = '1004'
    GROUP BY order_id
) fin ON o.order_id = fin.order_id
LEFT JOIN (
    SELECT
        order_id,
        SUBSTR(MIN(callback_time), 1, 10) AS refund_date,
        MIN(callback_time)                AS refund_time,
        SUM(total_amount)                 AS refund_amount
    FROM hdo_ods.ods_refund_payment
    WHERE dt BETWEEN '2026-04-20' AND '2026-04-26'
      AND refund_status = '0701'
    GROUP BY order_id
) ref ON o.order_id = ref.order_id;


SELECT * FROM hdo_dwd.dwd_trade_trade_flow_acc WHERE dt BETWEEN '2026-04-20' AND '2026-04-26';
