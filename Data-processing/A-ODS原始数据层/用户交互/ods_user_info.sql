
USE hdo_ods;

DROP TABLE IF EXISTS ods_user_info;
CREATE EXTERNAL TABLE IF NOT EXISTS ods_user_info
(
    `id`           BIGINT COMMENT '编号',
    `login_name`   STRING COMMENT '用户名称',
    `nick_name`    STRING COMMENT '用户昵称',
    `passwd`       STRING COMMENT '用户密码',
    `name`         STRING COMMENT '用户姓名',
    `phone_num`    STRING COMMENT '手机号',
    `email`        STRING COMMENT '邮箱',
    `head_img`     STRING COMMENT '头像',
    `user_level`   STRING COMMENT '用户级别',
    `birthday`     STRING COMMENT '用户生日',
    `gender`       STRING COMMENT '性别 M男,F女',
    `create_time`  STRING COMMENT '创建时间',
    `operate_time` STRING COMMENT '修改时间',
    `status`       STRING COMMENT '状态'
)
PARTITIONED BY (dt STRING COMMENT '分区日期')
ROW FORMAT DELIMITED
FIELDS TERMINATED BY '\t'
LINES TERMINATED BY '\n'
    NULL DEFINED AS '\\N'
STORED AS TEXTFILE
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_ods/ods_user_info';

LOAD DATA INPATH '/datas/gmall/user_info/!{to_date}/'
    OVERWRITE INTO TABLE hdo_ods.ods_user_info PARTITION (dt = '${to_date}');

SELECT * FROM hdo_ods.ods_user_info;