DROP DATABASE IF EXISTS hdo_dim;
CREATE DATABASE IF NOT EXISTS hdo_dim
LOCATION 'hdfs://node101:8020//datas/demo/Half-dimension-offline/hdo_dim';

USE hdo_dim;

DROP TABLE IF EXISTS dim_province;
CREATE EXTERNAL TABLE IF NOT EXISTS dim_province
(
    province_id BIGINT COMMENT '省级id',
    province_name STRING COMMENT '省级名称',
    region_id STRING COMMENT '大区id',
    region_name STRING COMMENT '大区名称',
    area_code STRING COMMENT '行政区位码',
    iso_code   STRING COMMENT '国际编码',
    iso_3166_2 STRING COMMENT 'ISO3166编码'
)PARTITIONED BY (dt STRING COMMENT '分区日期')
STORED AS PARQUET
    TBLPROPERTIES ('parquet.compression' = 'snappy')
LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_dim/dim_province';



-- 开启动态分区
SET hive.exec.dynamic.partition=true;
SET hive.exec.dynamic.partition.mode=nonstrict;

INSERT OVERWRITE TABLE hdo_dim.dim_province PARTITION (dt)
SELECT
    p.id         AS province_id,
    p.name       AS province_name,
    p.region_id  AS region_id,
    r.region_name AS region_name,
    p.area_code  AS area_code,
    p.iso_code   AS iso_code,
    p.iso_3166_2 AS iso_3166_2,
    p.dt         AS dt
FROM hdo_ods.ods_base_province p
LEFT JOIN hdo_ods.ods_base_region r
    ON p.region_id = r.id AND r.dt = p.dt
WHERE p.dt BETWEEN '2026-04-20' AND '2026-04-26';

SELECT * FROM hdo_dim.dim_province;
