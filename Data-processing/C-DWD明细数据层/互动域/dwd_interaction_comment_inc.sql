-- ============================================================
-- DWD - 互动域 - 评论事务事实表
-- 来源: ods_comment_info ⨝ ods_order_info(取省份)
-- 粒度: 一行 = 一条评论
-- 刷新: 增量,按评论日期 dt 分区
-- ============================================================

USE hdo_dwd;

DROP TABLE IF EXISTS hdo_dwd.dwd_interaction_comment_inc;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_dwd.dwd_interaction_comment_inc
(
    id              BIGINT         COMMENT '评论id(主键)',
    user_id         BIGINT         COMMENT '用户id',
    sku_id          BIGINT         COMMENT 'sku id',
    spu_id          BIGINT         COMMENT 'spu id',
    order_id        BIGINT         COMMENT '订单id',
    province_id     INT            COMMENT '省份id(来自订单)',
    appraise        STRING         COMMENT '评价等级(1好评 2中评 3差评)',
    comment_txt     STRING         COMMENT '评价内容',
    create_time     STRING         COMMENT '评论时间'
)
COMMENT 'DWD 评论事务事实表'
PARTITIONED BY (dt STRING COMMENT '评论日期')
STORED AS ORC
TBLPROPERTIES ('orc.compress' = 'snappy')
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_dwd/dwd_interaction_comment_inc';


-- ═══════════════════════════════════════════════════════════
-- ETL 预处理：防数据倾斜 + 防小文件 + 动态分区
-- ═══════════════════════════════════════════════════════════

-- ① 动态分区
SET hive.exec.dynamic.partition=true;
SET hive.exec.dynamic.partition.mode=nonstrict;

-- ② 数据倾斜防护
SET hive.optimize.skewjoin=true;
SET hive.skewjoin.key=100000;
SET hive.optimize.skewjoin.compiletime=true;
SET hive.auto.convert.join=true;
SET hive.mapjoin.smalltable.filesize=50000000;
SET hive.optimize.dynamic.partition.hashjoin=true;

-- ③ 小文件合并
SET hive.merge.mapfiles=true;
SET hive.merge.mapredfiles=true;
SET hive.merge.size.per.task=256000000;
SET hive.merge.smallfiles.avgsize=128000000;

-- ④ Reducer 并行度控制
SET hive.exec.reducers.bytes.per.reducer=256000000;
SET hive.exec.reducers.max=200;

-- ⑤ 输出压缩
SET hive.exec.compress.output=true;
SET mapreduce.output.fileoutputformat.compress.codec=org.apache.hadoop.io.compress.SnappyCodec;


INSERT OVERWRITE TABLE hdo_dwd.dwd_interaction_comment_inc PARTITION (dt)
SELECT
    ci.id,
    ci.user_id,
    ci.sku_id,
    ci.spu_id,
    ci.order_id,
    oi.province_id,
    ci.appraise,
    ci.comment_txt,
    ci.create_time,
    SUBSTR(ci.create_time, 1, 10)             AS dt
FROM hdo_ods.ods_comment_info ci
LEFT JOIN hdo_ods.ods_order_info oi
  ON ci.order_id = oi.id
 AND oi.dt = ci.dt
WHERE ci.dt BETWEEN '2026-04-20' AND '2026-04-26'
  AND SUBSTR(ci.create_time, 1, 10) BETWEEN '2026-04-20' AND '2026-04-26';


SELECT COUNT(*) FROM hdo_dwd.dwd_interaction_comment_inc WHERE dt BETWEEN '2026-04-20' AND '2026-04-26';
