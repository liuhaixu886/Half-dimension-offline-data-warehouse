-- ============================================================
-- DIM - 用户维度(拉链表 SCD2)
-- 设计:
--   ① start_date 表示该版本生效起始日, end_date='9999-12-31' 表示当前最新
--   ② 用户级别/状态/手机号/昵称等变更可被完整追溯
--   ③ 派生字段: age / age_range / gender_name
-- 区间内一次性重建; 后续接日调度时改为"昨日拉链表 ⨝ 当日变更"滚动更新
-- ============================================================

USE hdo_dim;

DROP TABLE IF EXISTS hdo_dim.dim_user_zip;
CREATE EXTERNAL TABLE IF NOT EXISTS hdo_dim.dim_user_zip
(
    user_id      BIGINT  COMMENT '用户id',
    login_name   STRING  COMMENT '用户名称',
    nick_name    STRING  COMMENT '用户昵称',
    name         STRING  COMMENT '用户姓名',
    phone_num    STRING  COMMENT '手机号',
    email        STRING  COMMENT '邮箱',
    head_img     STRING  COMMENT '头像',
    user_level   STRING  COMMENT '用户级别',
    birthday     STRING  COMMENT '用户生日',
    age          INT     COMMENT '年龄',
    age_range    STRING  COMMENT '年龄段',
    gender       STRING  COMMENT '性别 M男,F女',
    gender_name  STRING  COMMENT '性别中文',
    status       STRING  COMMENT '状态',
    create_time  STRING  COMMENT '创建时间',
    operate_time STRING  COMMENT '修改时间',
    start_date   STRING  COMMENT '该版本生效起始日'
)COMMENT '用户拉链维度表'
PARTITIONED BY (end_date STRING COMMENT '该版本生效结束日,9999-12-31=当前')
    STORED AS PARQUET
    TBLPROPERTIES ('parquet.compression' = 'snappy')
    LOCATION 'hdfs://node101:8020/datas/demo/Half-dimension-offline/hdo_dim/dim_user_zip';



-- 开启动态分区
SET hive.exec.dynamic.partition=true;
SET hive.exec.dynamic.partition.mode=nonstrict;

-- 区间内一次性构建拉链:
--   对每个 user_id,按 dt 升序排列各版本,
--   end_date = 下一版本的 dt - 1; 最末版本 end_date = 9999-12-31
INSERT OVERWRITE TABLE hdo_dim.dim_user_zip PARTITION (end_date)
SELECT
    user_id,
    login_name,
    nick_name,
    name,
    phone_num,
    email,
    head_img,
    user_level,
    birthday,
    age,
    CASE
        WHEN age IS NULL          THEN '未知'
        WHEN age < 18             THEN '17岁及以下'
        WHEN age BETWEEN 18 AND 24 THEN '18-24岁'
        WHEN age BETWEEN 25 AND 29 THEN '25-29岁'
        WHEN age BETWEEN 30 AND 34 THEN '30-34岁'
        WHEN age BETWEEN 35 AND 39 THEN '35-39岁'
        WHEN age BETWEEN 40 AND 49 THEN '40-49岁'
        ELSE '50岁及以上'
    END AS age_range,
    gender,
    CASE gender WHEN 'M' THEN '男' WHEN 'F' THEN '女' ELSE '未知' END AS gender_name,
    status,
    create_time,
    operate_time,
    start_date,
    end_date
FROM (
    SELECT
        u.id          AS user_id,
        u.login_name,
        u.nick_name,
        u.name,
        u.phone_num,
        u.email,
        u.head_img,
        u.user_level,
        u.birthday,
        CASE
            WHEN u.birthday IS NULL OR u.birthday = '' THEN NULL
            ELSE CAST(FLOOR(MONTHS_BETWEEN(CURRENT_DATE(), u.birthday) / 12) AS INT)
        END AS age,
        u.gender,
        u.status,
        u.create_time,
        u.operate_time,
        u.dt          AS start_date,
        NVL(
            DATE_SUB(LEAD(u.dt) OVER (PARTITION BY u.id ORDER BY u.dt), 1),
            '9999-12-31'
        )            AS end_date
    FROM hdo_ods.ods_user_info u
    WHERE u.dt BETWEEN '2026-04-20' AND '2026-04-26'
) t;


SELECT COUNT(*) FROM hdo_dim.dim_user_zip;
SELECT * FROM hdo_dim.dim_user_zip;
