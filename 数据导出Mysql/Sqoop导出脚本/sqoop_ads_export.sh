#!/bin/bash
# ============================================================
# Sqoop 导出脚本: Hive ADS (HDFS) -> MySQL hdo_ads
# 用途: 将 ADS 层聚合结果从 HDFS 导出到 MySQL，供 FineBI 直连查询
# 用法: ./sqoop_ads_export.sh
#
# 策略说明:
#   1. ADS 表为 TextFile + Tab 分隔，Sqoop 可直接读取
#   2. 每次导出前先 TRUNCATE MySQL 目标表，再全量写入（与 Hive INSERT OVERWRITE 对齐）
#   3. 空值处理: --input-null-string / --input-null-non-string 映射 \N
# ============================================================

export JAVA_HOME=/opt/module/jdk
export PATH=$JAVA_HOME/bin:/opt/module/hadoop/bin:/opt/module/sqoop/bin:$PATH

# ========== 配置参数 ==========
MYSQL_HOST=node101
MYSQL_PORT=3306
MYSQL_USER=root
MYSQL_PWD=123456
MYSQL_DB=hdo_ads
HDFS_ADS_BASE=/datas/demo/Half-dimension-offline/hdo_ads
SQOOP=/opt/module/sqoop/bin/sqoop

echo "=========================================="
echo " 导出模式: ADS 全量导出 (HDFS -> MySQL)"
echo " 目标库  : $MYSQL_DB"
echo " HDFS路径: $HDFS_ADS_BASE"
echo "=========================================="

# ========== 导出函数 ==========
# 参数: $1=表名 $2=列列表(逗号分隔)
export_ads() {
    TABLE=$1
    COLUMNS=$2
    echo ""
    echo ">>> 导出: $TABLE"

    # 先清空 MySQL 目标表
    mysql -h$MYSQL_HOST -P$MYSQL_PORT -u$MYSQL_USER -p$MYSQL_PWD \
        -e "TRUNCATE TABLE $MYSQL_DB.$TABLE;" 2>/dev/null

    $SQOOP export \
        --connect "jdbc:mysql://$MYSQL_HOST:$MYSQL_PORT/$MYSQL_DB?useSSL=false&useUnicode=true&characterEncoding=utf-8" \
        --username $MYSQL_USER \
        --password $MYSQL_PWD \
        --table $TABLE \
        --columns "$COLUMNS" \
        --export-dir $HDFS_ADS_BASE/$TABLE \
        --num-mappers 1 \
        --input-fields-terminated-by '\t' \
        --input-null-string '\\N' \
        --input-null-non-string '\\N' 2>/dev/null

    if [ $? -eq 0 ]; then
        echo "    [OK] $TABLE 导出成功"
    else
        echo "    [FAIL] $TABLE 导出失败"
    fi
}


# ============================================================
# 1. 交易看板 - 交易综合统计
# ============================================================
export_ads "ads_trade_stats" \
    "dt,order_count,order_user_count,order_original_amount,activity_reduce_amount,coupon_reduce_amount,order_total_amount,avg_order_amount,payment_count,payment_user_count,payment_amount,refund_order_count,refund_user_count,refund_amount"

# ============================================================
# 2. 交易看板 - 各省份交易统计
# ============================================================
export_ads "ads_trade_stats_by_province" \
    "dt,province_id,province_name,region_id,region_name,order_count,order_user_count,order_total_amount"

# ============================================================
# 3. 商品看板 - 品牌交易统计
# ============================================================
export_ads "ads_trade_stats_by_tm" \
    "dt,tm_id,tm_name,order_count,order_sku_count,order_user_count,order_original_amount,activity_reduce_amount,coupon_reduce_amount,order_total_amount"

# ============================================================
# 4. 商品看板 - 品类交易统计
# ============================================================
export_ads "ads_trade_stats_by_cate" \
    "dt,category1_id,category1_name,category2_id,category2_name,category3_id,category3_name,order_count,order_sku_count,order_user_count,order_total_amount"

# ============================================================
# 5. 商品看板 - 商品互动TOP排行
# ============================================================
export_ads "ads_sku_cart_favor_top" \
    "dt,sku_id,sku_name,tm_id,tm_name,category1_id,category1_name,favor_add_count,cart_add_count,cart_add_num,comment_count,good_comment_count,good_comment_rate"

# ============================================================
# 6. 用户看板 - 用户综合统计
# ============================================================
export_ads "ads_user_stats" \
    "dt,register_count,order_user_count,payment_user_count,order_to_payment_rate"

# ============================================================
# 7. 用户看板 - 行为转化漏斗
# ============================================================
export_ads "ads_user_action_convert" \
    "dt,visit_user_count,cart_user_count,order_user_count,payment_user_count,visit_to_cart_rate,cart_to_order_rate,order_to_payment_rate"

# ============================================================
# 8. 流量看板 - 渠道流量统计
# ============================================================
export_ads "ads_traffic_stats_by_channel" \
    "dt,ch,uv_count,new_uv_count,session_count,page_count,during_time_sum,avg_page_per_session,avg_during_per_session,bounce_count,bounce_rate"

# ============================================================
# 9. 用户画像看板 - 群体画像分布统计
# ============================================================
export_ads "ads_user_profile_distribution" \
    "dt,tag_category,tag_value,user_count,user_ratio"

# ============================================================
# 10. 用户画像看板 - 单用户画像明细
# ============================================================
export_ads "ads_user_profile_detail" \
    "dt,user_id,nick_name,gender_name,age,age_range,user_level,register_days,activity_level,browse_depth,behavior_type,active_time_slot,purchase_time_slot,weekend_preference,price_preference,purchase_frequency_level,cart_to_buy_level,avg_order_amount,total_order_amount,rfm_level,lifecycle_stage,churn_risk,conversion_stage,top1_category,top2_category,top3_category,top1_brand,top2_brand,top3_brand,top_search_keywords,category_diversity,comment_tendency,interaction_level,refund_tendency"

# ============================================================
# 11. 用户画像看板 - 用户推荐结果
# ============================================================
export_ads "ads_user_recommend" \
    "dt,user_id,recommend_rank,sku_id,sku_name,tm_name,category1_name,category3_name,price,recommend_score,recommend_strategy,recommend_reason"


echo ""
echo "=========================================="
echo " ADS 全量导出完成！"
echo " MySQL 库: $MYSQL_DB @ $MYSQL_HOST"
echo "=========================================="

# 清理 Sqoop 自动生成的临时 Java 文件
rm -f "$PWD"/*.java "$PWD"/*.jar "$PWD"/*.class 2>/dev/null
echo " 已清理 Sqoop 生成的临时 Java 文件"
