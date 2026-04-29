
USE hdo_ods;

DROP TABLE IF EXISTS ods_favor_info;
CREATE EXTERNAL TABLE IF NOT EXISTS ods_favor_info
(
    `id`           BIGINT COMMENT '编号',
    `user_id`      BIGINT COMMENT '用户名称',
    `sku_id`       BIGINT COMMENT 'skuid',
    `spu_id`       BIGINT COMMENT '商品id',
    `is_cancel`    STRING COMMENT '是否已取消 0 正常 1 已取消',
    `create_time`  STRING COMMENT '创建时间',
    `cancel_time`  STRING COMMENT '修改时间'
)
PARTITIONED BY (dt STRING COMMENT '分区日期')
ROW FORMAT DELIMITED
FIELDS TERMINATED BY '\t'
LINES TERMINATED BY '\n'
    NULL DEFINED AS '\\N'
STORED AS TEXTFILE
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_ods/ods_favor_info';

LOAD DATA INPATH '/datas/gmall/favor_info/!{to_date}/'
    OVERWRITE INTO TABLE hdo_ods.ods_favor_info PARTITION (dt = '${to_date}');