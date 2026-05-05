USE hdo_dim;

DROP TABLE IF EXISTS hdo_dim.dim_date_info;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_dim.dim_date_info
(
    date_id    STRING COMMENT '日期 yyyy-MM-dd',
    year_id    INT COMMENT '年',
    quarter_id INT COMMENT '季度（1-4）',
    month_id   INT COMMENT '月（1-12）',
    week_id    INT COMMENT '年内第几周',
    day_id     INT COMMENT '日（1-31）',
    day_of_week INT COMMENT '星期几（1=周一，7=周日）',
    is_weekend  INT COMMENT '是否周末（1：是 0：否）'
)STORED AS PARQUET
    TBLPROPERTIES ('parquet.compression' = 'snappy')
    LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_dim/dim_date_info';


-- 生成2026年全年日期（365天），可按需调整范围
-- 利用 posexplode + split 生成序列
INSERT OVERWRITE TABLE hdo_dim.dim_date_info
SELECT
    date_add('2026-01-01', idx)                                         AS date_id,
    year(date_add('2026-01-01', idx))                                   AS year_id,
    quarter(date_add('2026-01-01', idx))                                AS quarter_id,
    month(date_add('2026-01-01', idx))                                  AS month_id,
    weekofyear(date_add('2026-01-01', idx))                             AS week_id,
    day(date_add('2026-01-01', idx))                                    AS day_id,
    IF(pmod(datediff(date_add('2026-01-01', idx), '1900-01-01') - 1, 7) = 0, 7,
       pmod(datediff(date_add('2026-01-01', idx), '1900-01-01') - 1, 7)) AS day_of_week,
    IF(pmod(datediff(date_add('2026-01-01', idx), '1900-01-01') - 1, 7) >= 6
       OR pmod(datediff(date_add('2026-01-01', idx), '1900-01-01') - 1, 7) = 0, 1, 0) AS is_weekend
FROM (
    SELECT posexplode(split(space(364), ' ')) AS (idx, val)
) t;


SELECT * FROM hdo_dim.dim_date_info LIMIT 10;
SELECT COUNT(*) FROM hdo_dim.dim_date_info;
