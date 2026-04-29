USE hdo_ods;

DROP TABLE IF EXISTS ods_base_dic;
CREATE EXTERNAL TABLE IF NOT EXISTS ods_base_dic
(
    `dic_code`     STRING COMMENT '编号',
    `dic_name`     STRING COMMENT '编码名称',
    `parent_code`  STRING COMMENT '父编号',
    `create_time`  STRING COMMENT '创建日期',
    `operate_time` STRING COMMENT '修改日期'
)
PARTITIONED BY (dt STRING COMMENT '分区日期')
ROW FORMAT DELIMITED
FIELDS TERMINATED BY '\t'
LINES TERMINATED BY '\n'
    NULL DEFINED AS '\\N'
STORED AS TEXTFILE
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_ods/ods_base_dic';

LOAD DATA INPATH '/datas/gmall/base_dic/!{to_date}/'
    OVERWRITE INTO TABLE hdo_ods.ods_base_dic PARTITION (dt = '${to_date}');

SELECT * FROM hdo_ods.ods_base_dic;