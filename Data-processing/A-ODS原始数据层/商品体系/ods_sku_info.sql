
USE hdo_ods;

DROP TABLE IF EXISTS ods_sku_info;
CREATE EXTERNAL TABLE IF NOT EXISTS ods_sku_info
(
    `id`              BIGINT COMMENT '库存id(itemID)',
    `spu_id`          BIGINT COMMENT '商品id',
    `price`           DECIMAL(10,0) COMMENT '价格',
    `sku_name`        STRING COMMENT 'sku名称',
    `sku_desc`        STRING COMMENT '商品规格描述',
    `weight`          DECIMAL(10,2) COMMENT '重量',
    `tm_id`           BIGINT COMMENT '品牌(冗余)',
    `category3_id`    BIGINT COMMENT '三级分类id（冗余)',
    `sku_default_img` STRING COMMENT '默认显示图片(冗余)',
    `is_sale`         INT COMMENT '是否销售（1：是 0：否）',
    `create_time`     STRING COMMENT '创建时间'
)
PARTITIONED BY (dt STRING COMMENT '分区日期')
ROW FORMAT DELIMITED
FIELDS TERMINATED BY '\t'
LINES TERMINATED BY '\n'
    NULL DEFINED AS '\\N'
STORED AS TEXTFILE
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_ods/ods_sku_info';


LOAD DATA INPATH '/datas/gmall/sku_info/!{to_date}/'
    OVERWRITE INTO TABLE hdo_ods.ods_sku_info PARTITION (dt = '${to_date}');

SELECT * FROM ods_sku_info;
