-- ============================================================
-- DWD层 - 曝光明细表
-- 来源：ods_log（displays数组不为空的记录，explode展开）
-- 粒度：每个曝光事件一条记录（一次页面浏览可产生多条曝光）
-- ============================================================

USE hdo_dwd;

DROP TABLE IF EXISTS hdo_dwd.dwd_display_log;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_dwd.dwd_display_log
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
    page_id      STRING COMMENT '曝光所在页面id',
    display_type STRING COMMENT '曝光类型（promotion/recommend等）',
    item         STRING COMMENT '曝光对象id',
    item_type    STRING COMMENT '曝光对象类型（sku_id/activity_id等）',
    display_order BIGINT COMMENT '曝光排序位置',
    pos_id       BIGINT COMMENT '曝光位置id',
    ts           BIGINT COMMENT '时间戳'
)PARTITIONED BY (dt STRING COMMENT '分区日期')
    STORED AS PARQUET
    TBLPROPERTIES ('parquet.compression' = 'snappy')
    LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_dwd/dwd_display_log';



-- 开启动态分区
SET hive.exec.dynamic.partition=true;
SET hive.exec.dynamic.partition.mode=nonstrict;

INSERT OVERWRITE TABLE hdo_dwd.dwd_display_log PARTITION (dt)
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
    disp.display_type    AS display_type,
    disp.item            AS item,
    disp.item_type       AS item_type,
    disp.`order`         AS display_order,
    disp.pos_id          AS pos_id,
    ts,
    dt
FROM hdo_ods.ods_log
    LATERAL VIEW explode(displays) tmp AS disp
WHERE dt BETWEEN '2026-04-20' AND '2026-04-26'
    AND displays IS NOT NULL;


SELECT COUNT(*) FROM hdo_dwd.dwd_display_log WHERE dt BETWEEN '2026-04-20' AND '2026-04-26';
