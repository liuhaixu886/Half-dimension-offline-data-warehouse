
USE hdo_ods;

DROP TABLE IF EXISTS ods_base_province;
CREATE EXTERNAL TABLE IF NOT EXISTS ods_base_province
(
    `id`         BIGINT COMMENT 'id',
    `name`       STRING COMMENT '省名称',
    `region_id`  STRING COMMENT '大区id',
    `area_code`  STRING COMMENT '行政区位码',
    `iso_code`   STRING COMMENT '国际编码',
    `iso_3166_2` STRING COMMENT 'ISO3166编码'
)
PARTITIONED BY (dt STRING COMMENT '分区日期')
ROW FORMAT DELIMITED
FIELDS TERMINATED BY '\t'
LINES TERMINATED BY '\n'
    NULL DEFINED AS '\\N'
STORED AS TEXTFILE
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_ods/ods_base_province';

LOAD DATA INPATH '/datas/gmall/base_province/!{to_date}/'
    OVERWRITE INTO TABLE hdo_ods.ods_base_province PARTITION (dt = '${to_date}');

SELECT * FROM hdo_ods.ods_base_province;