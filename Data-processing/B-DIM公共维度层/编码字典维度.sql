USE hdo_dim;

DROP TABLE IF EXISTS hdo_dim.dim_base_dic;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_dim.dim_base_dic
(
    dic_code     STRING COMMENT '编码',
    dic_name     STRING COMMENT '编码名称',
    parent_code  STRING COMMENT '父编码',
    parent_name  STRING COMMENT '父编码名称'
)PARTITIONED BY (dt STRING COMMENT '分区日期')
    STORED AS PARQUET
    TBLPROPERTIES ('parquet.compression' = 'snappy')
    LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_dim/dim_base_dic';



-- 开启动态分区
SET hive.exec.dynamic.partition=true;
SET hive.exec.dynamic.partition.mode=nonstrict;

INSERT OVERWRITE TABLE hdo_dim.dim_base_dic PARTITION (dt)
SELECT
    child.dic_code    AS dic_code,
    child.dic_name    AS dic_name,
    child.parent_code AS parent_code,
    parent.dic_name   AS parent_name,
    child.dt
FROM hdo_ods.ods_base_dic child
    LEFT JOIN hdo_ods.ods_base_dic parent
        ON child.parent_code = parent.dic_code AND parent.dt = child.dt
WHERE child.dt BETWEEN '2026-04-20' AND '2026-04-26';


SELECT COUNT(*) FROM hdo_dim.dim_base_dic WHERE dt BETWEEN '2026-04-20' AND '2026-04-26';
