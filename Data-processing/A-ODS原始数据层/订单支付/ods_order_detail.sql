USE hdo_ods;

DROP TABLE IF EXISTS ods_order_detail;
CREATE EXTERNAL TABLE IF NOT EXISTS ods_order_detail
(
    `id`                   BIGINT COMMENT '编号',
    `order_id`             BIGINT COMMENT '订单编号',
    `sku_id`               BIGINT COMMENT 'sku_id',
    `sku_name`             STRING COMMENT 'sku名称（冗余)',
    `img_url`              STRING COMMENT '图片名称（冗余)',
    `order_price`          DECIMAL(10,2) COMMENT '购买价格(下单时sku价格）',
    `sku_num`              BIGINT COMMENT '购买个数',
    `create_time`          STRING COMMENT '创建时间',
    `source_type`          STRING COMMENT '来源类型',
    `source_id`            BIGINT COMMENT '来源编号',
    `split_total_amount`   DECIMAL(16,2),
    `split_activity_amount` DECIMAL(16,2),
    `split_coupon_amount`  DECIMAL(16,2)
)
    PARTITIONED BY (dt STRING COMMENT '分区日期')
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
        LINES TERMINATED BY '\n'
        NULL DEFINED AS '\\N'
    STORED AS TEXTFILE
    LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_ods/ods_order_detail';

LOAD DATA INPATH '/datas/gmall/order_detail/!{to_date}/'
    OVERWRITE INTO TABLE hdo_ods.ods_order_detail PARTITION (dt = '${to_date}');