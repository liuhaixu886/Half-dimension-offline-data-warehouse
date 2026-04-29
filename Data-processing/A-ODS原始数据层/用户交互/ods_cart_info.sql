
USE hdo_ods;

DROP TABLE IF EXISTS ods_cart_info;
CREATE EXTERNAL TABLE IF NOT EXISTS ods_cart_info
(
    `id`           BIGINT COMMENT '编号',
    `user_id`      STRING COMMENT '用户id',
    `sku_id`       BIGINT COMMENT 'skuid',
    `cart_price`   DECIMAL(10,2) COMMENT '放入购物车时价格',
    `sku_num`      INT COMMENT '数量',
    `img_url`      STRING COMMENT '图片文件',
    `sku_name`     STRING COMMENT 'sku名称 (冗余)',
    `is_checked`   INT,
    `create_time`  STRING COMMENT '创建时间',
    `operate_time` STRING COMMENT '修改时间',
    `is_ordered`   BIGINT COMMENT '是否已经下单',
    `order_time`   STRING COMMENT '下单时间',
    `source_type`  STRING COMMENT '来源类型',
    `source_id`    BIGINT COMMENT '来源编号'
)
PARTITIONED BY (dt STRING COMMENT '分区日期')
ROW FORMAT DELIMITED
FIELDS TERMINATED BY '\t'
LINES TERMINATED BY '\n'
    NULL DEFINED AS '\\N'
STORED AS TEXTFILE
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_ods/ods_cart_info';

LOAD DATA INPATH '/datas/gmall/cart_info/!{to_date}/'
    OVERWRITE INTO TABLE hdo_ods.ods_cart_info PARTITION (dt = '${to_date}');