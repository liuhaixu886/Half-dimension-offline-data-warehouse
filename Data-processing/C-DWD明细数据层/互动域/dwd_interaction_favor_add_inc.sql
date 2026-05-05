-- ============================================================
-- DWD - 互动域 - 收藏事务事实表
-- 来源: ods_favor_info
-- 粒度: 一行 = 一次收藏操作(新增收藏, is_cancel='0')
-- 刷新: 增量,按收藏日期 dt 分区
-- ============================================================

USE hdo_dwd;

DROP TABLE IF EXISTS hdo_dwd.dwd_interaction_favor_add_inc;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_dwd.dwd_interaction_favor_add_inc
(
    id              BIGINT         COMMENT '收藏id(主键)',
    user_id         BIGINT         COMMENT '用户id',
    sku_id          BIGINT         COMMENT 'sku id',
    spu_id          BIGINT         COMMENT 'spu id',
    create_time     STRING         COMMENT '收藏时间'
)
COMMENT 'DWD 收藏事务事实表'
PARTITIONED BY (dt STRING COMMENT '收藏日期')
STORED AS ORC
TBLPROPERTIES ('orc.compress' = 'snappy')
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_dwd/dwd_interaction_favor_add_inc';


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


INSERT OVERWRITE TABLE hdo_dwd.dwd_interaction_favor_add_inc PARTITION (dt)
SELECT
    id,
    user_id,
    sku_id,
    spu_id,
    create_time,
    SUBSTR(create_time, 1, 10)                AS dt
FROM hdo_ods.ods_favor_info
WHERE dt BETWEEN '2026-04-20' AND '2026-04-26'
  AND is_cancel = '0'
  AND SUBSTR(create_time, 1, 10) BETWEEN '2026-04-20' AND '2026-04-26';


SELECT COUNT(*) FROM hdo_dwd.dwd_interaction_favor_add_inc WHERE dt BETWEEN '2026-04-20' AND '2026-04-26';
