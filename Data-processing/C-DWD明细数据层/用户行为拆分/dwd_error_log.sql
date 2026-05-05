-- ============================================================
-- DWD层 - 错误日志明细表
-- 来源：ods_log（err字段不为空的记录）
-- 粒度：每条错误日志一条记录
-- 说明：错误可能伴随启动或页面浏览，因此同时保留page和start信息
-- ============================================================

USE hdo_dwd;

DROP TABLE IF EXISTS hdo_dwd.dwd_error_log;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_dwd.dwd_error_log
(
    mid          STRING COMMENT '设备id',
    uid          STRING COMMENT '用户id',
    ar           STRING COMMENT '地区',
    ba           STRING COMMENT '手机品牌',
    ch           STRING COMMENT '渠道',
    is_new       STRING COMMENT '是否新用户',
    md           STRING COMMENT '手机型号',
    os           STRING COMMENT '操作系统',
    vc           STRING COMMENT '版本号',
    page_id      STRING COMMENT '错误发生页面id',
    entry        STRING COMMENT '启动入口（错误发生在启动阶段时有值）',
    error_code   BIGINT COMMENT '错误码',
    error_msg    STRING COMMENT '错误信息',
    ts           BIGINT COMMENT '时间戳'
)PARTITIONED BY (dt STRING COMMENT '分区日期')
    STORED AS PARQUET
    TBLPROPERTIES ('parquet.compression' = 'snappy')
    LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_dwd/dwd_error_log';



-- 开启动态分区
SET hive.exec.dynamic.partition=true;
SET hive.exec.dynamic.partition.mode=nonstrict;

INSERT OVERWRITE TABLE hdo_dwd.dwd_error_log PARTITION (dt)
SELECT
    common.mid           AS mid,
    common.uid           AS uid,
    common.ar            AS ar,
    common.ba            AS ba,
    common.ch            AS ch,
    common.is_new        AS is_new,
    common.md            AS md,
    common.os            AS os,
    common.vc            AS vc,
    page.page_id         AS page_id,
    start.entry          AS entry,
    err.error_code       AS error_code,
    err.msg              AS error_msg,
    ts,
    dt
FROM hdo_ods.ods_log
WHERE dt BETWEEN '2026-04-20' AND '2026-04-26'
    AND err IS NOT NULL;


SELECT COUNT(*) FROM hdo_dwd.dwd_error_log WHERE dt BETWEEN '2026-04-20' AND '2026-04-26';
