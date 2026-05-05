-- ============================================================
-- DWD层 - 页面浏览明细表
-- 来源：ods_log（page字段不为空的记录）
-- 粒度：每次页面浏览一条记录
-- ============================================================

USE hdo_dwd;

DROP TABLE IF EXISTS hdo_dwd.dwd_page_log;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_dwd.dwd_page_log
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
    page_id      STRING COMMENT '页面id',
    last_page_id STRING COMMENT '上一个页面id',
    item         STRING COMMENT '目标id（商品id/搜索词等）',
    item_type    STRING COMMENT '目标类型（sku_id/keyword等）',
    during_time  BIGINT COMMENT '页面停留时长（毫秒）',
    source_type  STRING COMMENT '来源类型（推荐/搜索等）',
    ts           BIGINT COMMENT '时间戳'
)PARTITIONED BY (dt STRING COMMENT '分区日期')
    STORED AS PARQUET
    TBLPROPERTIES ('parquet.compression' = 'snappy')
    LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_dwd/dwd_page_log';



-- 开启动态分区
SET hive.exec.dynamic.partition=true;
SET hive.exec.dynamic.partition.mode=nonstrict;

INSERT OVERWRITE TABLE hdo_dwd.dwd_page_log PARTITION (dt)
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
    page.last_page_id    AS last_page_id,
    page.item            AS item,
    page.item_type       AS item_type,
    page.during_time     AS during_time,
    page.source_type     AS source_type,
    ts,
    dt
FROM hdo_ods.ods_log
WHERE dt BETWEEN '2026-04-20' AND '2026-04-26'
    AND page IS NOT NULL;


SELECT * FROM hdo_dwd.dwd_page_log WHERE dt BETWEEN '2026-04-20' AND '2026-04-26';
