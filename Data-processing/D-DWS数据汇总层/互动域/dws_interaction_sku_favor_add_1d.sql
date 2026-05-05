-- ============================================================
-- DWS - 互动域 - SKU粒度互动1日汇总
-- 来源: dwd_interaction_favor_add_inc / cart_add / comment ⨝ dim_sku_info
-- 粒度: 一行 = 一个SKU一天的互动汇总(收藏+加购+评论)
-- ============================================================
CREATE DATABASE IF NOT EXISTS hdo_dws
    LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_dws';


USE hdo_dws;

DROP TABLE IF EXISTS hdo_dws.dws_interaction_sku_favor_add_1d;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_dws.dws_interaction_sku_favor_add_1d
(
    sku_id                   BIGINT         COMMENT 'SKU id',
    sku_name                 STRING         COMMENT 'SKU名称',
    tm_id                    BIGINT         COMMENT '品牌id',
    tm_name                  STRING         COMMENT '品牌名称',
    category1_id             BIGINT         COMMENT '一级分类id',
    category1_name           STRING         COMMENT '一级分类名',
    favor_add_count          BIGINT         COMMENT '收藏数',
    cart_add_count           BIGINT         COMMENT '加购次数',
    cart_add_num             BIGINT         COMMENT '加购件数',
    comment_count            BIGINT         COMMENT '评论数',
    good_comment_count       BIGINT         COMMENT '好评数'
)
COMMENT 'DWS SKU粒度互动1日汇总'
PARTITIONED BY (dt STRING COMMENT '统计日期')
STORED AS ORC
TBLPROPERTIES ('orc.compress' = 'snappy')
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_dws/dws_interaction_sku_favor_add_1d';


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


INSERT OVERWRITE TABLE hdo_dws.dws_interaction_sku_favor_add_1d PARTITION (dt)
SELECT
    agg.sku_id,
    sku.sku_name,
    sku.tm_id,
    sku.tm_name,
    sku.category1_id,
    sku.category1_name,
    agg.favor_add_count,
    agg.cart_add_count,
    agg.cart_add_num,
    agg.comment_count,
    agg.good_comment_count,
    agg.dt
FROM (
    SELECT
        COALESCE(f.sku_id, c.sku_id, cm.sku_id) AS sku_id,
        COALESCE(f.dt, c.dt, cm.dt)              AS dt,
        NVL(f.favor_cnt, 0)                       AS favor_add_count,
        NVL(c.cart_cnt, 0)                         AS cart_add_count,
        NVL(c.cart_num, 0)                         AS cart_add_num,
        NVL(cm.comment_cnt, 0)                     AS comment_count,
        NVL(cm.good_cnt, 0)                        AS good_comment_count
    FROM (
        SELECT sku_id, dt, COUNT(*) AS favor_cnt
        FROM hdo_dwd.dwd_interaction_favor_add_inc
        WHERE dt BETWEEN '2026-04-20' AND '2026-04-26'
        GROUP BY sku_id, dt
    ) f
    FULL OUTER JOIN (
        SELECT sku_id, dt, COUNT(*) AS cart_cnt, SUM(sku_num) AS cart_num
        FROM hdo_dwd.dwd_interaction_cart_add_inc
        WHERE dt BETWEEN '2026-04-20' AND '2026-04-26'
        GROUP BY sku_id, dt
    ) c ON f.sku_id = c.sku_id AND f.dt = c.dt
    FULL OUTER JOIN (
        SELECT sku_id, dt,
               COUNT(*) AS comment_cnt,
               SUM(CASE WHEN appraise = '1' THEN 1 ELSE 0 END) AS good_cnt
        FROM hdo_dwd.dwd_interaction_comment_inc
        WHERE dt BETWEEN '2026-04-20' AND '2026-04-26'
        GROUP BY sku_id, dt
    ) cm ON COALESCE(f.sku_id, c.sku_id) = cm.sku_id
        AND COALESCE(f.dt, c.dt) = cm.dt
) agg
LEFT JOIN hdo_dim.dim_sku_info sku
  ON agg.sku_id = sku.sku_id
 AND sku.dt = agg.dt;



SELECT * FROM hdo_dws.dws_interaction_sku_favor_add_1d;