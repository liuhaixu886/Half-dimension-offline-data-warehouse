
USE hdo_ods;

DROP TABLE IF EXISTS ods_order_refund_info;
CREATE EXTERNAL TABLE IF NOT EXISTS ods_order_refund_info
(
    `id`                 BIGINT COMMENT '编号',
    `user_id`            BIGINT COMMENT '用户id',
    `order_id`           BIGINT COMMENT '订单id',
    `sku_id`             BIGINT COMMENT 'skuid',
    `refund_type`        STRING COMMENT '退款类型',
    `refund_num`         BIGINT COMMENT '退货件数',
    `refund_amount`      DECIMAL(16,2) COMMENT '退款金额',
    `refund_reason_type` STRING COMMENT '原因类型',
    `refund_reason_txt`  STRING COMMENT '原因内容',
    `refund_status`      STRING COMMENT '退款状态（0：待审批 1：已退款）',
    `create_time`        STRING COMMENT '创建时间'
)
PARTITIONED BY (dt STRING COMMENT '分区日期')
ROW FORMAT DELIMITED
FIELDS TERMINATED BY '\t'
LINES TERMINATED BY '\n'
    NULL DEFINED AS '\\N'
STORED AS TEXTFILE
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_ods/ods_order_refund_info';

LOAD DATA INPATH '/datas/gmall/order_refund_info/!{to_date}/'
    OVERWRITE INTO TABLE hdo_ods.ods_order_refund_info PARTITION (dt = '${to_date}');