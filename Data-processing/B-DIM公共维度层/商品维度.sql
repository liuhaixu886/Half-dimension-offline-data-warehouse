USE hdo_dim;

DROP TABLE IF EXISTS hdo_dim.dim_sku_info;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_dim.dim_sku_info
(
    sku_id          BIGINT  COMMENT 'SKU id',
    sku_name        STRING  COMMENT 'SKU名称',
    sku_desc        STRING  COMMENT '商品规格描述',
    price           DECIMAL(10,0) COMMENT '价格',
    weight          DECIMAL(10,2) COMMENT '重量',
    is_sale         INT     COMMENT '是否销售（1：是 0：否）',
    sku_default_img STRING  COMMENT '默认显示图片',
    create_time     STRING  COMMENT '创建时间',
    spu_id          BIGINT  COMMENT 'SPU id',
    spu_name        STRING  COMMENT 'SPU名称',
    category3_id    BIGINT  COMMENT '三级分类id',
    category3_name  STRING  COMMENT '三级分类名称',
    category2_id    BIGINT  COMMENT '二级分类id',
    category2_name  STRING  COMMENT '二级分类名称',
    category1_id    BIGINT  COMMENT '一级分类id',
    category1_name  STRING  COMMENT '一级分类名称',
    tm_id           BIGINT  COMMENT '品牌id',
    tm_name         STRING  COMMENT '品牌名称',
    tm_logo_url     STRING  COMMENT '品牌logo路径',
    sku_attr_values ARRAY<STRUCT<
                        attr_id    : BIGINT,
                        attr_name  : STRING,
                        value_id   : BIGINT,
                        value_name : STRING
                    >> COMMENT '平台属性数组(可用于商品筛选)'
)PARTITIONED BY (dt STRING COMMENT '分区日期')
    STORED AS PARQUET
    TBLPROPERTIES ('parquet.compression' = 'snappy')
    LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_dim/dim_sku_info';



-- 开启动态分区
SET hive.exec.dynamic.partition=true;
SET hive.exec.dynamic.partition.mode=nonstrict;

INSERT OVERWRITE TABLE hdo_dim.dim_sku_info PARTITION (dt)
SELECT
    sku.id              AS sku_id,
    sku.sku_name        AS sku_name,
    sku.sku_desc        AS sku_desc,
    sku.price           AS price,
    sku.weight          AS weight,
    sku.is_sale         AS is_sale,
    sku.sku_default_img AS sku_default_img,
    sku.create_time     AS create_time,
    sku.spu_id          AS spu_id,
    spu.spu_name        AS spu_name,
    sku.category3_id    AS category3_id,
    bc3.name            AS category3_name,
    bc3.category2_id    AS category2_id,
    bc2.name            AS category2_name,
    bc2.category1_id    AS category1_id,
    bc1.name            AS category1_name,
    sku.tm_id           AS tm_id,
    bt.tm_name          AS tm_name,
    bt.logo_url         AS tm_logo_url,
    attr.sku_attr_values,
    sku.dt
FROM hdo_ods.ods_sku_info sku
    LEFT JOIN hdo_ods.ods_spu_info spu
        ON sku.spu_id = spu.id AND spu.dt = sku.dt
    LEFT JOIN hdo_ods.ods_base_category3 bc3
        ON sku.category3_id = bc3.id AND bc3.dt = sku.dt
    LEFT JOIN hdo_ods.ods_base_category2 bc2
        ON bc3.category2_id = bc2.id AND bc2.dt = sku.dt
    LEFT JOIN hdo_ods.ods_base_category1 bc1
        ON bc2.category1_id = bc1.id AND bc1.dt = sku.dt
    LEFT JOIN hdo_ods.ods_base_trademark bt
        ON sku.tm_id = bt.id AND bt.dt = sku.dt
    -- 平台属性聚合: 一个 sku 对应多条 (attr,value),用 collect_list 折叠成 array<struct>
    LEFT JOIN (
        SELECT
            sav.sku_id,
            sav.dt,
            collect_list(named_struct(
                'attr_id',    sav.attr_id,
                'attr_name',  ai.attr_name,
                'value_id',   sav.value_id,
                'value_name', av.value_name
            )) AS sku_attr_values
        FROM hdo_ods.ods_sku_attr_value sav
        LEFT JOIN hdo_ods.ods_base_attr_info ai
            ON sav.attr_id = ai.id AND ai.dt = sav.dt
        LEFT JOIN hdo_ods.ods_base_attr_value av
            ON sav.value_id = av.id AND av.dt = sav.dt
        WHERE sav.dt BETWEEN '2026-04-20' AND '2026-04-26'
        GROUP BY sav.sku_id, sav.dt
    ) attr
        ON sku.id = attr.sku_id AND sku.dt = attr.dt
WHERE sku.dt BETWEEN '2026-04-20' AND '2026-04-26';


SELECT COUNT(*) FROM hdo_dim.dim_sku_info WHERE dt BETWEEN '2026-04-20' AND '2026-04-26';
