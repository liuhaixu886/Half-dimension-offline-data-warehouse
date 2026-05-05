-- ============================================================
-- DWD - 交易域 - 退款成功事务事实表
-- 来源: ods_refund_payment(退款成功) ⨝ ods_order_info
-- 粒度: 一行 = 一次退款成功记录
-- 分区: 按退款回调日期 callback_time
-- 说明: refund_status 编码约定 0701=退款成功
-- ============================================================

USE hdo_dwd;

DROP TABLE IF EXISTS hdo_dwd.dwd_trade_refund_pay_suc_inc;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_dwd.dwd_trade_refund_pay_suc_inc
(
    id              INT            COMMENT '退款流水id',
    order_id        BIGINT         COMMENT '订单id',
    user_id         BIGINT         COMMENT '用户id',
    sku_id          BIGINT         COMMENT 'sku id',
    province_id     INT            COMMENT '省份id',
    payment_type    STRING         COMMENT '支付方式编码',
    out_trade_no    STRING         COMMENT '对外业务编号',
    trade_no        STRING         COMMENT '第三方交易号',
    refund_amount   DECIMAL(10,2)  COMMENT '退款金额',
    create_time     STRING         COMMENT '退款发起时间',
    callback_time   STRING         COMMENT '退款回调时间(到账时间)'
)
COMMENT 'DWD 退款成功事务事实'
PARTITIONED BY (dt STRING COMMENT '退款到账日期')
STORED AS ORC
TBLPROPERTIES ('orc.compress' = 'snappy')
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_dwd/dwd_trade_refund_pay_suc_inc';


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


INSERT OVERWRITE TABLE hdo_dwd.dwd_trade_refund_pay_suc_inc PARTITION (dt)
SELECT
    rp.id,
    rp.order_id,
    oi.user_id,
    rp.sku_id,
    oi.province_id,
    rp.payment_type,
    rp.out_trade_no,
    rp.trade_no,
    rp.total_amount         AS refund_amount,
    rp.create_time,
    rp.callback_time,
    SUBSTR(rp.callback_time, 1, 10) AS dt
FROM hdo_ods.ods_refund_payment rp
LEFT JOIN hdo_ods.ods_order_info oi
  ON rp.order_id = oi.id
 AND oi.dt = rp.dt
WHERE rp.dt BETWEEN '2026-04-20' AND '2026-04-26'
  AND rp.refund_status = '0701'
  AND SUBSTR(rp.callback_time, 1, 10) BETWEEN '2026-04-20' AND '2026-04-26';


SELECT * FROM hdo_dwd.dwd_trade_refund_pay_suc_inc WHERE dt BETWEEN '2026-04-20' AND '2026-04-26';
