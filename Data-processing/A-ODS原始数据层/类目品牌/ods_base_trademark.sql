
USE hdo_ods;

DROP TABLE IF EXISTS ods_base_trademark;
CREATE EXTERNAL TABLE IF NOT EXISTS ods_base_trademark
(
    `id`       BIGINT COMMENT '编号',
    `tm_name`  STRING COMMENT '属性值',
    `logo_url` STRING COMMENT '品牌logo的图片路径'
)
PARTITIONED BY (dt STRING COMMENT '分区日期')
ROW FORMAT DELIMITED
FIELDS TERMINATED BY '\t'
LINES TERMINATED BY '\n'
    NULL DEFINED AS '\\N'
STORED AS TEXTFILE
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_ods/ods_base_trademark';

LOAD DATA INPATH '/datas/gmall/base_trademark/!{to_date}/'
    OVERWRITE INTO TABLE hdo_ods.ods_base_trademark PARTITION (dt = '${to_date}');


SELECT * FROM hdo_ods.ods_base_trademark WHERE dt = '2026-04-20';