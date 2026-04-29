
USE hdo_ods;

DROP TABLE IF EXISTS ods_base_attr_value;
CREATE EXTERNAL TABLE IF NOT EXISTS ods_base_attr_value
(
    `id`         BIGINT COMMENT '编号',
    `value_name` STRING COMMENT '属性值名称',
    `attr_id`    BIGINT COMMENT '属性id'
)
PARTITIONED BY (dt STRING COMMENT '分区日期')
ROW FORMAT DELIMITED
FIELDS TERMINATED BY '\t'
LINES TERMINATED BY '\n'
    NULL DEFINED AS '\\N'
STORED AS TEXTFILE
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_ods/ods_base_attr_value';

LOAD DATA INPATH '/datas/gmall/base_attr_value/!{to_date}/'
    OVERWRITE INTO TABLE hdo_ods.ods_base_attr_value PARTITION (dt = '${to_date}');

SELECT * FROM hdo_ods.ods_base_attr_value;