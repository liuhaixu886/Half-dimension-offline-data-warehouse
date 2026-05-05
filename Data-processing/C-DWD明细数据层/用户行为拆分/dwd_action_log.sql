-- ============================================================
-- DWD层 - 动作明细表
-- 来源：ods_log（actions数组不为空的记录，explode展开）
-- 粒度：每个用户动作一条记录（点击、收藏、加购等）
-- ============================================================

USE hdo_dwd;

DROP TABLE IF EXISTS hdo_dwd.dwd_action_log;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_dwd.dwd_action_log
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
    page_id      STRING COMMENT '动作所在页面id',
    action_id    STRING COMMENT '动作id（favor_add/cart_add/get_coupon等）',
    item         STRING COMMENT '动作目标id',
    item_type    STRING COMMENT '动作目标类型（sku_id/coupon_id等）',
    action_ts    BIGINT COMMENT '动作发生时间戳',
    ts           BIGINT COMMENT '日志时间戳'
)PARTITIONED BY (dt STRING COMMENT '分区日期')
    STORED AS PARQUET
    TBLPROPERTIES ('parquet.compression' = 'snappy')
    LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_dwd/dwd_action_log';



-- 开启动态分区
SET hive.exec.dynamic.partition=true;
SET hive.exec.dynamic.partition.mode=nonstrict;

INSERT OVERWRITE TABLE hdo_dwd.dwd_action_log PARTITION (dt)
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
    act.action_id        AS action_id,
    act.item             AS item,
    act.item_type        AS item_type,
    act.ts               AS action_ts,
    ts,
    dt
FROM hdo_ods.ods_log
    LATERAL VIEW explode(actions) tmp AS act
WHERE dt BETWEEN '2026-04-20' AND '2026-04-26'
    AND actions IS NOT NULL;


SELECT * FROM hdo_dwd.dwd_action_log WHERE dt BETWEEN '2026-04-20' AND '2026-04-26';
