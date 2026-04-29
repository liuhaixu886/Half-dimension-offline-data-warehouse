USE hdo_ods;

DROP TABLE IF EXISTS ods_log;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_ods.ods_log
(
    common   STRUCT<ar          : STRING,
                 ba          : STRING,
                 ch          : STRING,
                 is_new      : STRING,
                 md          : STRING,
                 mid         : STRING,
                 os          : STRING,
                 uid         : STRING,
                 vc          : STRING>,

    start    STRUCT<entry          : STRING,
                 loading_time   : BIGINT,
                 open_ad_id     : BIGINT,
                 open_ad_ms     : BIGINT,
                 open_ad_skip_ms: BIGINT>,

    page     STRUCT<during_time  : BIGINT,
                 item         : STRING,
                 item_type    : STRING,
                 last_page_id : STRING,
                 page_id      : STRING,
                 source_type  : STRING>,

    displays ARRAY<STRUCT<display_type : STRING,
        item         : STRING,
        item_type    : STRING,
        `order`      : BIGINT,
        pos_id       : BIGINT>>,

    actions  ARRAY<STRUCT<action_id  : STRING,
        item       : STRING,
        item_type  : STRING,
        ts         : BIGINT>>,

    err      STRUCT<error_code : BIGINT,
                 msg        : STRING>,

    ts       BIGINT
)
    PARTITIONED BY (dt STRING)
    ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.JsonSerDe'
    STORED AS INPUTFORMAT 'org.apache.hadoop.mapred.TextInputFormat'
        OUTPUTFORMAT 'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
    LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_ods/ods_log';

LOAD DATA INPATH '/datas/logs/!{to_date}/'
    OVERWRITE INTO TABLE hdo_ods.ods_log PARTITION (dt = '${to_date}');

SELECT * FROM hdo_ods.ods_log;
