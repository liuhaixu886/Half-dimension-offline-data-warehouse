
USE hdo_ods;

DROP TABLE IF EXISTS ods_base_region;
CREATE EXTERNAL TABLE IF NOT EXISTS ods_base_region
(
    `id`          STRING COMMENT '大区id',
    `region_name` STRING COMMENT '大区名称'
)
PARTITIONED BY (dt STRING COMMENT '分区日期')
ROW FORMAT DELIMITED
FIELDS TERMINATED BY '\t'
LINES TERMINATED BY '\n'
    NULL DEFINED AS '\\N'
STORED AS TEXTFILE
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_ods/ods_base_region';

LOAD DATA INPATH '/datas/gmall/base_region/!{to_date}/'
    OVERWRITE INTO TABLE hdo_ods.ods_base_region PARTITION (dt = '${to_date}');