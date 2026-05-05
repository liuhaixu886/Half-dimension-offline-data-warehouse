-- ============================================================
-- MySQL 建库建表 —— ADS 层 Hive → MySQL 映射
-- 用于 DataX / Sqoop 从 HDFS 导出后落地，供 FineBI 直连查询
-- ============================================================

CREATE DATABASE IF NOT EXISTS hdo_ads DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;

USE hdo_ads;


-- ============================================================
-- 1. 交易看板 - 交易综合统计
-- 对应 Hive: hdo_ads.ads_trade_stats
-- ============================================================
DROP TABLE IF EXISTS ads_trade_stats;
CREATE TABLE ads_trade_stats
(
    dt                       DATE            NOT NULL  COMMENT '统计日期',
    order_count              BIGINT          NOT NULL  DEFAULT 0  COMMENT '下单数',
    order_user_count         BIGINT          NOT NULL  DEFAULT 0  COMMENT '下单人数',
    order_original_amount    DECIMAL(16,2)   NOT NULL  DEFAULT 0  COMMENT '原始总金额',
    activity_reduce_amount   DECIMAL(16,2)   NOT NULL  DEFAULT 0  COMMENT '活动优惠总额',
    coupon_reduce_amount     DECIMAL(16,2)   NOT NULL  DEFAULT 0  COMMENT '优惠券优惠总额',
    order_total_amount       DECIMAL(16,2)   NOT NULL  DEFAULT 0  COMMENT 'GMV(实付总金额)',
    avg_order_amount         DECIMAL(16,2)   NOT NULL  DEFAULT 0  COMMENT '客单价(GMV/下单人数)',
    payment_count            BIGINT          NOT NULL  DEFAULT 0  COMMENT '支付订单数',
    payment_user_count       BIGINT          NOT NULL  DEFAULT 0  COMMENT '支付人数',
    payment_amount           DECIMAL(16,2)   NOT NULL  DEFAULT 0  COMMENT '支付总金额',
    refund_order_count       BIGINT          NOT NULL  DEFAULT 0  COMMENT '退单数',
    refund_user_count        BIGINT          NOT NULL  DEFAULT 0  COMMENT '退单人数',
    refund_amount            DECIMAL(16,2)   NOT NULL  DEFAULT 0  COMMENT '退款总额',
    PRIMARY KEY (dt)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='ADS 交易综合统计(FineBI交易看板)';


-- ============================================================
-- 2. 交易看板 - 各省份交易统计
-- 对应 Hive: hdo_ads.ads_trade_stats_by_province
-- ============================================================
DROP TABLE IF EXISTS ads_trade_stats_by_province;
CREATE TABLE ads_trade_stats_by_province
(
    dt                       DATE            NOT NULL  COMMENT '统计日期',
    province_id              INT             NOT NULL  COMMENT '省份id',
    province_name            VARCHAR(50)     NOT NULL  COMMENT '省份名称',
    region_id                VARCHAR(20)     NOT NULL  COMMENT '大区id',
    region_name              VARCHAR(50)     NOT NULL  COMMENT '大区名称',
    order_count              BIGINT          NOT NULL  DEFAULT 0  COMMENT '下单数',
    order_user_count         BIGINT          NOT NULL  DEFAULT 0  COMMENT '下单人数',
    order_total_amount       DECIMAL(16,2)   NOT NULL  DEFAULT 0  COMMENT 'GMV',
    PRIMARY KEY (dt, province_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='ADS 各省份交易统计(FineBI地区看板)';


-- ============================================================
-- 3. 商品看板 - 品牌交易统计
-- 对应 Hive: hdo_ads.ads_trade_stats_by_tm
-- ============================================================
DROP TABLE IF EXISTS ads_trade_stats_by_tm;
CREATE TABLE ads_trade_stats_by_tm
(
    dt                       DATE            NOT NULL  COMMENT '统计日期',
    tm_id                    BIGINT          NOT NULL  COMMENT '品牌id',
    tm_name                  VARCHAR(200)    NOT NULL  COMMENT '品牌名称',
    order_count              BIGINT          NOT NULL  DEFAULT 0  COMMENT '下单数',
    order_sku_count          BIGINT          NOT NULL  DEFAULT 0  COMMENT '下单件数',
    order_user_count         BIGINT          NOT NULL  DEFAULT 0  COMMENT '下单人数',
    order_original_amount    DECIMAL(16,2)   NOT NULL  DEFAULT 0  COMMENT '原始金额',
    activity_reduce_amount   DECIMAL(16,2)   NOT NULL  DEFAULT 0  COMMENT '活动优惠金额',
    coupon_reduce_amount     DECIMAL(16,2)   NOT NULL  DEFAULT 0  COMMENT '优惠券优惠金额',
    order_total_amount       DECIMAL(16,2)   NOT NULL  DEFAULT 0  COMMENT 'GMV(实付金额)',
    PRIMARY KEY (dt, tm_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='ADS 品牌交易统计(FineBI商品看板)';


-- ============================================================
-- 4. 商品看板 - 品类交易统计
-- 对应 Hive: hdo_ads.ads_trade_stats_by_cate
-- ============================================================
DROP TABLE IF EXISTS ads_trade_stats_by_cate;
CREATE TABLE ads_trade_stats_by_cate
(
    dt                       DATE            NOT NULL  COMMENT '统计日期',
    category1_id             BIGINT          NOT NULL  COMMENT '一级分类id',
    category1_name           VARCHAR(200)    NOT NULL  COMMENT '一级分类名',
    category2_id             BIGINT          NOT NULL  COMMENT '二级分类id',
    category2_name           VARCHAR(200)    NOT NULL  COMMENT '二级分类名',
    category3_id             BIGINT          NOT NULL  COMMENT '三级分类id',
    category3_name           VARCHAR(200)    NOT NULL  COMMENT '三级分类名',
    order_count              BIGINT          NOT NULL  DEFAULT 0  COMMENT '下单数',
    order_sku_count          BIGINT          NOT NULL  DEFAULT 0  COMMENT '下单件数',
    order_user_count         BIGINT          NOT NULL  DEFAULT 0  COMMENT '下单人数',
    order_total_amount       DECIMAL(16,2)   NOT NULL  DEFAULT 0  COMMENT 'GMV(实付金额)',
    PRIMARY KEY (dt, category3_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='ADS 品类交易统计(FineBI商品看板)';


-- ============================================================
-- 5. 商品看板 - 商品互动TOP排行
-- 对应 Hive: hdo_ads.ads_sku_cart_favor_top
-- ============================================================
DROP TABLE IF EXISTS ads_sku_cart_favor_top;
CREATE TABLE ads_sku_cart_favor_top
(
    dt                       DATE            NOT NULL  COMMENT '统计日期',
    sku_id                   BIGINT          NOT NULL  COMMENT 'SKU id',
    sku_name                 VARCHAR(500)    NOT NULL  COMMENT 'SKU名称',
    tm_id                    BIGINT          NOT NULL  COMMENT '品牌id',
    tm_name                  VARCHAR(200)    NOT NULL  COMMENT '品牌名称',
    category1_id             BIGINT          NOT NULL  COMMENT '一级分类id',
    category1_name           VARCHAR(200)    NOT NULL  COMMENT '一级分类名',
    favor_add_count          BIGINT          NOT NULL  DEFAULT 0  COMMENT '收藏数',
    cart_add_count           BIGINT          NOT NULL  DEFAULT 0  COMMENT '加购次数',
    cart_add_num             BIGINT          NOT NULL  DEFAULT 0  COMMENT '加购件数',
    comment_count            BIGINT          NOT NULL  DEFAULT 0  COMMENT '评论数',
    good_comment_count       BIGINT          NOT NULL  DEFAULT 0  COMMENT '好评数',
    good_comment_rate        DECIMAL(16,4)   NOT NULL  DEFAULT 0  COMMENT '好评率',
    PRIMARY KEY (dt, sku_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='ADS 商品互动TOP排行(FineBI商品看板)';


-- ============================================================
-- 6. 用户看板 - 用户综合统计
-- 对应 Hive: hdo_ads.ads_user_stats
-- ============================================================
DROP TABLE IF EXISTS ads_user_stats;
CREATE TABLE ads_user_stats
(
    dt                       DATE            NOT NULL  COMMENT '统计日期',
    register_count           BIGINT          NOT NULL  DEFAULT 0  COMMENT '注册人数',
    order_user_count         BIGINT          NOT NULL  DEFAULT 0  COMMENT '下单人数',
    payment_user_count       BIGINT          NOT NULL  DEFAULT 0  COMMENT '支付人数',
    order_to_payment_rate    DECIMAL(16,4)   NOT NULL  DEFAULT 0  COMMENT '下单-支付转化率',
    PRIMARY KEY (dt)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='ADS 用户综合统计(FineBI用户看板)';


-- ============================================================
-- 7. 用户看板 - 行为转化漏斗
-- 对应 Hive: hdo_ads.ads_user_action_convert
-- ============================================================
DROP TABLE IF EXISTS ads_user_action_convert;
CREATE TABLE ads_user_action_convert
(
    dt                       DATE            NOT NULL  COMMENT '统计日期',
    visit_user_count         BIGINT          NOT NULL  DEFAULT 0  COMMENT '浏览人数(UV)',
    cart_user_count          BIGINT          NOT NULL  DEFAULT 0  COMMENT '加购人数',
    order_user_count         BIGINT          NOT NULL  DEFAULT 0  COMMENT '下单人数',
    payment_user_count       BIGINT          NOT NULL  DEFAULT 0  COMMENT '支付人数',
    visit_to_cart_rate       DECIMAL(16,4)   NOT NULL  DEFAULT 0  COMMENT '浏览-加购转化率',
    cart_to_order_rate       DECIMAL(16,4)   NOT NULL  DEFAULT 0  COMMENT '加购-下单转化率',
    order_to_payment_rate    DECIMAL(16,4)   NOT NULL  DEFAULT 0  COMMENT '下单-支付转化率',
    PRIMARY KEY (dt)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='ADS 行为转化漏斗(FineBI用户看板)';


-- ============================================================
-- 8. 流量看板 - 渠道流量统计
-- 对应 Hive: hdo_ads.ads_traffic_stats_by_channel
-- ============================================================
DROP TABLE IF EXISTS ads_traffic_stats_by_channel;
CREATE TABLE ads_traffic_stats_by_channel
(
    dt                       DATE            NOT NULL  COMMENT '统计日期',
    ch                       VARCHAR(100)    NOT NULL  COMMENT '渠道',
    uv_count                 BIGINT          NOT NULL  DEFAULT 0  COMMENT '独立访客数(UV)',
    new_uv_count             BIGINT          NOT NULL  DEFAULT 0  COMMENT '新访客数',
    session_count            BIGINT          NOT NULL  DEFAULT 0  COMMENT '会话数',
    page_count               BIGINT          NOT NULL  DEFAULT 0  COMMENT '浏览页面数',
    during_time_sum          BIGINT          NOT NULL  DEFAULT 0  COMMENT '总停留时长(毫秒)',
    avg_page_per_session     DECIMAL(16,2)   NOT NULL  DEFAULT 0  COMMENT '每次会话平均页面数',
    avg_during_per_session   DECIMAL(16,2)   NOT NULL  DEFAULT 0  COMMENT '每次会话平均停留时长(毫秒)',
    bounce_count             BIGINT          NOT NULL  DEFAULT 0  COMMENT '跳出次数',
    bounce_rate              DECIMAL(16,4)   NOT NULL  DEFAULT 0  COMMENT '跳出率',
    PRIMARY KEY (dt, ch)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='ADS 渠道流量统计(FineBI流量看板)';
