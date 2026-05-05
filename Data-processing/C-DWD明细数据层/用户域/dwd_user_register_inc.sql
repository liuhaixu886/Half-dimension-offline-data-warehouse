-- ============================================================
-- DWD - 用户域 - 用户注册事务事实表
-- 来源: ods_user_info(首次出现即注册)
-- 粒度: 一行 = 一个新注册用户
-- 刷新: 增量,按注册日期 dt 分区
-- 说明: 以 create_time 所在日期等于分区日期作为当日新注册用户
-- ============================================================

USE hdo_dwd;

DROP TABLE IF EXISTS hdo_dwd.dwd_user_register_inc;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_dwd.dwd_user_register_inc
(
    user_id         BIGINT         COMMENT '用户id(主键)',
    login_name      STRING         COMMENT '用户名称',
    nick_name       STRING         COMMENT '用户昵称',
    name            STRING         COMMENT '用户姓名',
    phone_num       STRING         COMMENT '手机号',
    email           STRING         COMMENT '邮箱',
    user_level      STRING         COMMENT '用户级别',
    birthday        STRING         COMMENT '用户生日',
    gender          STRING         COMMENT '性别(M男 F女)',
    create_time     STRING         COMMENT '注册时间'
)
COMMENT 'DWD 用户注册事务事实表'
PARTITIONED BY (dt STRING COMMENT '注册日期')
STORED AS ORC
TBLPROPERTIES ('orc.compress' = 'snappy')
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_dwd/dwd_user_register_inc';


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


INSERT OVERWRITE TABLE hdo_dwd.dwd_user_register_inc PARTITION (dt)
SELECT
    id                                        AS user_id,
    login_name,
    nick_name,
    name,
    phone_num,
    email,
    user_level,
    birthday,
    gender,
    create_time,
    SUBSTR(create_time, 1, 10)                AS dt
FROM hdo_ods.ods_user_info
WHERE dt BETWEEN '2026-04-20' AND '2026-04-26'
  AND SUBSTR(create_time, 1, 10) BETWEEN '2026-04-20' AND '2026-04-26';


SELECT COUNT(*) FROM hdo_dwd.dwd_user_register_inc WHERE dt BETWEEN '2026-04-20' AND '2026-04-26';
