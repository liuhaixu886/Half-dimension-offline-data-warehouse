-- ============================================================
-- DWD - 互动域 - 加购事务事实表
-- 来源: ods_cart_info
-- 粒度: 一行 = 一次加购操作
-- 刷新: 增量,按加购日期 dt 分区
-- ============================================================

USE hdo_dwd;

DROP TABLE IF EXISTS hdo_dwd.dwd_interaction_cart_add_inc;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_dwd.dwd_interaction_cart_add_inc
(
    id              BIGINT         COMMENT '购物车id(主键)',
    user_id         STRING         COMMENT '用户id',
    sku_id          BIGINT         COMMENT 'sku id',
    sku_name        STRING         COMMENT 'sku名称',
    sku_num         INT            COMMENT '加购数量',
    cart_price      DECIMAL(10,2)  COMMENT '加购时价格',
    source_type     STRING         COMMENT '来源类型编码',
    source_id       BIGINT         COMMENT '来源编号',
    is_ordered      BIGINT         COMMENT '是否已下单(0否 1是)',
    create_time     STRING         COMMENT '加购时间'
)
COMMENT 'DWD 加购事务事实表'
PARTITIONED BY (dt STRING COMMENT '加购日期')
STORED AS ORC
TBLPROPERTIES ('orc.compress' = 'snappy')
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_dwd/dwd_interaction_cart_add_inc';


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


INSERT OVERWRITE TABLE hdo_dwd.dwd_interaction_cart_add_inc PARTITION (dt)
SELECT
    id,
    user_id,
    sku_id,
    sku_name,
    sku_num,
    cart_price,
    source_type,
    source_id,
    is_ordered,
    create_time,
    SUBSTR(create_time, 1, 10)                AS dt
FROM hdo_ods.ods_cart_info
WHERE dt BETWEEN '2026-04-20' AND '2026-04-26'
  AND SUBSTR(create_time, 1, 10) BETWEEN '2026-04-20' AND '2026-04-26';


SELECT COUNT(*) FROM hdo_dwd.dwd_interaction_cart_add_inc WHERE dt BETWEEN '2026-04-20' AND '2026-04-26';
