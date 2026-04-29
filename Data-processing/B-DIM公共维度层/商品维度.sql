USE hdo_dim;

DROP TABLE IF EXISTS hdo_dim.dim_sku_trademark;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_dim.dim_sku_trademark
(
    spu_id STRING COMMENT '商品id',
    spu_name STRING COMMENT '商品名称',
    category3_id STRING COMMENT '三级分类名称',
    category3_name STRING COMMENT '三级分类名称',
    tm_id STRING COMMENT '品牌id',
    tm_name STRING COMMENT '品牌名称',
    category2_id STRING COMMENT '二级分类id',
    category2_name STRING COMMENT '二级分类名称',
    category1_id STRING COMMENT '一级分类id',
    category1_name STRING COMMENT '一级分类名称'
)PARTITIONED BY (dt STRING COMMENT '分区日期')
    STORED AS PARQUET
    TBLPROPERTIES ('parquet.compression' = 'snappy')
    LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_dim/dim_sku_trademark';

