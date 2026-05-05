-- ============================================================
-- DWD层 - 启动日志明细表
-- 来源：ods_log（start字段不为空的记录）
-- 粒度：每次APP启动一条记录
-- ============================================================

CREATE DATABASE IF NOT EXISTS hdo_dwd
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_dwd';

USE hdo_dwd;

DROP TABLE IF EXISTS hdo_dwd.dwd_start_log;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_dwd.dwd_start_log
(
    mid         STRING COMMENT '设备id',
    uid         STRING COMMENT '用户id',
    ar          STRING COMMENT '地区',
    ba          STRING COMMENT '手机品牌',
    ch          STRING COMMENT '渠道',
    is_new      STRING COMMENT '是否新用户',
    md          STRING COMMENT '手机型号',
    os          STRING COMMENT '操作系统',
    vc          STRING COMMENT '版本号',
    entry       STRING COMMENT '启动入口（icon/notice/install）',
    loading_time BIGINT COMMENT '加载时长（毫秒）',
    open_ad_id   BIGINT COMMENT '开屏广告id',
    open_ad_ms   BIGINT COMMENT '广告播放时长（毫秒）',
    open_ad_skip_ms BIGINT COMMENT '广告跳过时间（毫秒）',
    ts          BIGINT COMMENT '时间戳'
)PARTITIONED BY (dt STRING COMMENT '分区日期')
    STORED AS PARQUET
    TBLPROPERTIES ('parquet.compression' = 'snappy')
    LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_dwd/dwd_start_log';



-- 开启动态分区
SET hive.exec.dynamic.partition=true;
SET hive.exec.dynamic.partition.mode=nonstrict;

INSERT OVERWRITE TABLE hdo_dwd.dwd_start_log PARTITION (dt)
SELECT
    common.mid              AS mid,
    common.uid              AS uid,
    common.ar               AS ar,
    common.ba               AS ba,
    common.ch               AS ch,
    common.is_new           AS is_new,
    common.md               AS md,
    common.os               AS os,
    common.vc               AS vc,
    start.entry             AS entry,
    start.loading_time      AS loading_time,
    start.open_ad_id        AS open_ad_id,
    start.open_ad_ms        AS open_ad_ms,
    start.open_ad_skip_ms   AS open_ad_skip_ms,
    ts,
    dt
FROM hdo_ods.ods_log
WHERE dt BETWEEN '2026-04-20' AND '2026-04-26'
    AND start IS NOT NULL;


SELECT COUNT(*) FROM hdo_dwd.dwd_start_log WHERE dt BETWEEN '2026-04-20' AND '2026-04-26';
