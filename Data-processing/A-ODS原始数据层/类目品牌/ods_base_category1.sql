
USE hdo_ods;

DROP TABLE IF EXISTS ods_base_category1;
CREATE EXTERNAL TABLE IF NOT EXISTS ods_base_category1
(
    `id`   BIGINT COMMENT '编号',
    `name` STRING COMMENT '分类名称'
)
PARTITIONED BY (dt STRING COMMENT '分区日期')
ROW FORMAT DELIMITED
FIELDS TERMINATED BY '\t'
LINES TERMINATED BY '\n'
    NULL DEFINED AS '\\N'
STORED AS TEXTFILE
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_ods/ods_base_category1';

LOAD DATA INPATH '/datas/gmall/base_category1/!{to_date}/'
    OVERWRITE INTO TABLE hdo_ods.ods_base_category1 PARTITION (dt = '${to_date}');


SELECT * FROM hdo_ods.ods_base_category1;