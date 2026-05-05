
USE hdo_ods;

DROP TABLE IF EXISTS ods_spu_info;
CREATE EXTERNAL TABLE IF NOT EXISTS ods_spu_info
(
    `id`           BIGINT COMMENT '商品id',
    `spu_name`     STRING COMMENT '商品名称',
    `description`  STRING COMMENT '商品描述(后台简述）',
    `category3_id` BIGINT COMMENT '三级分类id',
    `tm_id`        BIGINT COMMENT '品牌id'
)
PARTITIONED BY (dt STRING COMMENT '分区日期')
ROW FORMAT DELIMITED
FIELDS TERMINATED BY '\t'
LINES TERMINATED BY '\n'
    NULL DEFINED AS '\\N'
STORED AS TEXTFILE
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_ods/ods_spu_info';


LOAD DATA INPATH '/datas/gmall/spu_info/!{to_date}/'
    OVERWRITE INTO TABLE hdo_ods.ods_spu_info PARTITION (dt = '${to_date}');


SELECT * FROM hdo_ods.ods_spu_info;