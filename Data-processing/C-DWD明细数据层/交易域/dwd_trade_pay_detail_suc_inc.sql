-- ============================================================
-- DWD - 交易域 - 支付成功事务事实表
-- 来源: ods_payment_info(支付成功) ⨝ ods_order_detail ⨝ ods_order_info
-- 粒度: 一行 = 一个订单中的一个 SKU 的支付分摊
-- 分区: 按支付日期(callback_time)
-- 说明: payment_status 编码约定 1602=已支付
-- ============================================================

USE hdo_dwd;

DROP TABLE IF EXISTS hdo_dwd.dwd_trade_pay_detail_suc_inc;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_dwd.dwd_trade_pay_detail_suc_inc
(
    order_detail_id          BIGINT         COMMENT '订单明细id',
    order_id                 BIGINT         COMMENT '订单id',
    user_id                  BIGINT         COMMENT '用户id',
    sku_id                   BIGINT         COMMENT 'sku id',
    province_id              INT            COMMENT '省份id',
    payment_id               INT            COMMENT '支付流水id',
    payment_type             STRING         COMMENT '支付方式编码(微信/支付宝)',
    out_trade_no             STRING         COMMENT '对外业务编号',
    trade_no                 STRING         COMMENT '第三方交易号',
    sku_num                  BIGINT         COMMENT '购买件数',
    split_activity_amount    DECIMAL(16,2)  COMMENT '活动分摊',
    split_coupon_amount      DECIMAL(16,2)  COMMENT '优惠券分摊',
    split_payment_amount     DECIMAL(16,2)  COMMENT '实付分摊金额',
    create_time              STRING         COMMENT '支付发起时间',
    callback_time            STRING         COMMENT '支付回调时间(支付完成时间)'
)
COMMENT 'DWD 支付成功事务事实'
PARTITIONED BY (dt STRING COMMENT '支付完成日期')
STORED AS ORC
TBLPROPERTIES ('orc.compress' = 'snappy')
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_dwd/dwd_trade_pay_detail_suc_inc';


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


INSERT OVERWRITE TABLE hdo_dwd.dwd_trade_pay_detail_suc_inc PARTITION (dt)
SELECT
    od.id                                     AS order_detail_id,
    od.order_id,
    oi.user_id,
    od.sku_id,
    oi.province_id,
    pi.id                                     AS payment_id,
    pi.payment_type,
    pi.out_trade_no,
    pi.trade_no,
    od.sku_num,
    NVL(od.split_activity_amount, 0)          AS split_activity_amount,
    NVL(od.split_coupon_amount,   0)          AS split_coupon_amount,
    NVL(od.split_total_amount,
        od.order_price * od.sku_num)          AS split_payment_amount,
    pi.create_time,
    pi.callback_time,
    SUBSTR(pi.callback_time, 1, 10)           AS dt
FROM hdo_ods.ods_payment_info pi
JOIN hdo_ods.ods_order_info   oi
  ON pi.order_id = oi.id
 AND oi.dt = pi.dt
JOIN hdo_ods.ods_order_detail od
  ON pi.order_id = od.order_id
 AND od.dt = pi.dt
WHERE pi.dt BETWEEN '2026-04-20' AND '2026-04-26'
  AND pi.payment_status = '1602'
  AND SUBSTR(pi.callback_time, 1, 10) BETWEEN '2026-04-20' AND '2026-04-26';

SELECT * FROM hdo_dwd.dwd_trade_pay_detail_suc_inc WHERE dt BETWEEN '2026-04-20' AND '2026-04-26';
