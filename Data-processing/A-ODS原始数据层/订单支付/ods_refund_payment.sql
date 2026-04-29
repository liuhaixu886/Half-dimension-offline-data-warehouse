
USE hdo_ods;

DROP TABLE IF EXISTS ods_refund_payment;
CREATE EXTERNAL TABLE IF NOT EXISTS ods_refund_payment
(
    `id`               INT COMMENT '编号',
    `out_trade_no`     STRING COMMENT '对外业务编号',
    `order_id`         BIGINT COMMENT '订单编号',
    `sku_id`           BIGINT,
    `payment_type`     STRING COMMENT '支付类型（微信 支付宝）',
    `trade_no`         STRING COMMENT '交易编号',
    `total_amount`     DECIMAL(10,2) COMMENT '退款金额',
    `subject`          STRING COMMENT '交易内容',
    `refund_status`    STRING COMMENT '退款状态',
    `create_time`      STRING COMMENT '创建时间',
    `callback_time`    STRING COMMENT '回调时间',
    `callback_content` STRING COMMENT '回调信息'
)
PARTITIONED BY (dt STRING COMMENT '分区日期')
ROW FORMAT DELIMITED
FIELDS TERMINATED BY '\t'
LINES TERMINATED BY '\n'
    NULL DEFINED AS '\\N'
STORED AS TEXTFILE
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_ods/ods_refund_payment';

LOAD DATA INPATH '/datas/gmall/refund_payment/!{to_date}/'
    OVERWRITE INTO TABLE hdo_ods.ods_refund_payment PARTITION (dt = '${to_date}');