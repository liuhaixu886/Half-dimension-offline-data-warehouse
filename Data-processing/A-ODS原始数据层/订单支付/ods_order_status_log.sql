
USE hdo_ods;

DROP TABLE IF EXISTS ods_order_status_log;
CREATE EXTERNAL TABLE IF NOT EXISTS ods_order_status_log
(
    `id`           BIGINT,
    `order_id`     BIGINT,
    `order_status` STRING,
    `operate_time` STRING
)
PARTITIONED BY (dt STRING COMMENT '分区日期')
ROW FORMAT DELIMITED
FIELDS TERMINATED BY '\t'
LINES TERMINATED BY '\n'
    NULL DEFINED AS '\\N'
STORED AS TEXTFILE
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_ods/ods_order_status_log';

LOAD DATA INPATH '/datas/gmall/order_status_log/!{to_date}/'
    OVERWRITE INTO TABLE hdo_ods.ods_order_status_log PARTITION (dt = '${to_date}');