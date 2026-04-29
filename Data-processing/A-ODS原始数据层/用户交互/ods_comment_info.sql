
USE hdo_ods;

DROP TABLE IF EXISTS ods_comment_info;
CREATE EXTERNAL TABLE IF NOT EXISTS ods_comment_info
(
    `id`           BIGINT COMMENT '编号',
    `user_id`      BIGINT COMMENT '用户id',
    `nick_name`    STRING COMMENT '用户昵称',
    `head_img`     STRING,
    `sku_id`       BIGINT COMMENT 'skuid',
    `spu_id`       BIGINT COMMENT '商品id',
    `order_id`     BIGINT COMMENT '订单编号',
    `appraise`     STRING COMMENT '评价 1 好评 2 中评 3 差评',
    `comment_txt`  STRING COMMENT '评价内容',
    `create_time`  STRING COMMENT '创建时间',
    `operate_time` STRING COMMENT '修改时间'
)
PARTITIONED BY (dt STRING COMMENT '分区日期')
ROW FORMAT DELIMITED
FIELDS TERMINATED BY '\t'
LINES TERMINATED BY '\n'
    NULL DEFINED AS '\\N'
STORED AS TEXTFILE
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_ods/ods_comment_info';

LOAD DATA INPATH '/datas/gmall/comment_info/!{to_date}/'
    OVERWRITE INTO TABLE hdo_ods.ods_comment_info PARTITION (dt = '${to_date}');