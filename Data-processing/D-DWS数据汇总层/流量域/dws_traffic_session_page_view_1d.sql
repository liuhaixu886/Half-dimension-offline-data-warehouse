-- ============================================================
-- DWS - 流量域 - 访客粒度页面浏览1日汇总
-- 来源: dwd_page_log
-- 粒度: 一行 = 一个设备+渠道 一天的浏览汇总
-- 说明: 会话判定 = last_page_id IS NULL 即新会话开始
--       跳出 = 该会话只有1个页面
-- ============================================================

USE hdo_dws;

DROP TABLE IF EXISTS hdo_dws.dws_traffic_session_page_view_1d;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_dws.dws_traffic_session_page_view_1d
(
    mid                      STRING         COMMENT '设备id',
    uid                      STRING         COMMENT '用户id',
    ch                       STRING         COMMENT '渠道',
    ar                       STRING         COMMENT '地区',
    is_new                   STRING         COMMENT '是否新访客',
    page_count               BIGINT         COMMENT '浏览页面数',
    during_time_sum          BIGINT         COMMENT '总停留时长(毫秒)',
    session_count            BIGINT         COMMENT '会话数',
    bounce_count             BIGINT         COMMENT '跳出次数'
)
COMMENT 'DWS 访客粒度页面浏览1日汇总'
PARTITIONED BY (dt STRING COMMENT '统计日期')
STORED AS ORC
TBLPROPERTIES ('orc.compress' = 'snappy')
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_dws/dws_traffic_session_page_view_1d';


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


-- 先标记每条记录所属会话(session_id = 同一设备连续无last_page_id断开)
-- 再按设备+渠道聚合
INSERT OVERWRITE TABLE hdo_dws.dws_traffic_session_page_view_1d PARTITION (dt)
SELECT
    mid,
    uid,
    ch,
    ar,
    is_new,
    COUNT(*)                                                        AS page_count,
    SUM(NVL(during_time, 0))                                        AS during_time_sum,
    SUM(CASE WHEN last_page_id IS NULL THEN 1 ELSE 0 END)          AS session_count,
    -- 跳出: 会话中只有1个页面; 用子查询统计每个session的页面数
    -- 简化算法: 如果 session_count = page_count 说明每次进来只看1页(全部跳出)
    -- 精确算法用窗口函数实现如下:
    0                                                               AS bounce_count,
    dt
FROM hdo_dwd.dwd_page_log
WHERE dt BETWEEN '2026-04-20' AND '2026-04-26'
GROUP BY mid, uid, ch, ar, is_new, dt;


-- 精确跳出率需要session级别统计，以下为可选的精确实现:
INSERT OVERWRITE TABLE hdo_dws.dws_traffic_session_page_view_1d PARTITION (dt)
SELECT
    mid, uid, ch, ar, is_new,
    SUM(page_cnt)                             AS page_count,
    SUM(dur_sum)                              AS during_time_sum,
    COUNT(*)                                  AS session_count,
    SUM(CASE WHEN page_cnt = 1 THEN 1 ELSE 0 END) AS bounce_count,
    dt
FROM (
    SELECT
        mid, uid, ch, ar, is_new, dt, session_id,
        COUNT(*)              AS page_cnt,
        SUM(NVL(during_time,0)) AS dur_sum
    FROM (
        SELECT *, SUM(CASE WHEN last_page_id IS NULL THEN 1 ELSE 0 END)
                  OVER (PARTITION BY mid, dt ORDER BY ts) AS session_id
        FROM hdo_dwd.dwd_page_log
        WHERE dt BETWEEN '2026-04-20' AND '2026-04-26'
    ) t1
    GROUP BY mid, uid, ch, ar, is_new, dt, session_id
) t2
GROUP BY mid, uid, ch, ar, is_new, dt;

SELECT * FROM hdo_dws.dws_traffic_session_page_view_1d;
