DROP DATABASE IF EXISTS hdo_ods;
CREATE DATABASE IF NOT EXISTS hdo_ods
    LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_ods';

USE hdo_ods;


DROP TABLE IF EXISTS ods_order_info;
CREATE EXTERNAL TABLE IF NOT EXISTS ods_order_info
(
    `id`                      BIGINT COMMENT '编号',
    `consignee`               STRING COMMENT '收货人',
    `consignee_tel`           STRING COMMENT '收件人电话',
    `total_amount`            DECIMAL(10,2) COMMENT '总金额',
    `order_status`            STRING COMMENT '订单状态',
    `user_id`                 BIGINT COMMENT '用户id',
    `payment_way`             STRING COMMENT '付款方式',
    `delivery_address`        STRING COMMENT '送货地址',
    `order_comment`           STRING COMMENT '订单备注',
    `out_trade_no`            STRING COMMENT '订单交易编号（第三方支付用)',
    `trade_body`              STRING COMMENT '订单描述(第三方支付用)',
    `create_time`             STRING COMMENT '创建时间',
    `operate_time`            STRING COMMENT '操作时间',
    `expire_time`             STRING COMMENT '失效时间',
    `process_status`          STRING COMMENT '进度状态',
    `tracking_no`             STRING COMMENT '物流单编号',
    `parent_order_id`         BIGINT COMMENT '父订单编号',
    `img_url`                 STRING COMMENT '图片路径',
    `province_id`             INT COMMENT '地区',
    `activity_reduce_amount`  DECIMAL(16,2) COMMENT '促销金额',
    `coupon_reduce_amount`    DECIMAL(16,2) COMMENT '优惠券',
    `original_total_amount`   DECIMAL(16,2) COMMENT '原价金额',
    `feight_fee`              DECIMAL(16,2) COMMENT '运费',
    `feight_fee_reduce`       DECIMAL(16,2) COMMENT '运费减免',
    `refundable_time`         STRING COMMENT '可退款日期（签收后30天）'
)
PARTITIONED BY (dt STRING COMMENT '分区日期')
ROW FORMAT DELIMITED
FIELDS TERMINATED BY '\t'
LINES TERMINATED BY '\n'
    NULL DEFINED AS '\\N'
STORED AS TEXTFILE
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_ods/ods_order_info';

LOAD DATA INPATH '/datas/gmall/order_info/!{to_date}/'
    OVERWRITE INTO TABLE hdo_ods.ods_order_info PARTITION (dt = '${to_date}');


SELECT * FROM hdo_ods.ods_order_info;
