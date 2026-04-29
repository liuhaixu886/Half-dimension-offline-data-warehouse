
USE hdo_ods;

DROP TABLE IF EXISTS ods_base_attr_info;
CREATE EXTERNAL TABLE IF NOT EXISTS ods_base_attr_info
(
    `id`             BIGINT COMMENT '编号',
    `attr_name`      STRING COMMENT '属性名称',
    `category_id`    BIGINT COMMENT '分类id',
    `category_level` INT COMMENT '分类层级'
)
PARTITIONED BY (dt STRING COMMENT '分区日期')
ROW FORMAT DELIMITED
FIELDS TERMINATED BY '\t'
LINES TERMINATED BY '\n'
    NULL DEFINED AS '\\N'
STORED AS TEXTFILE
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_ods/ods_base_attr_info';

LOAD DATA INPATH '/datas/gmall/base_attr_info/!{to_date}/'
    OVERWRITE INTO TABLE hdo_ods.ods_base_attr_info PARTITION (dt = '${to_date}');

SELECT * FROM hdo_ods.ods_base_attr_info;