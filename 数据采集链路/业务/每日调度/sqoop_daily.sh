#!/bin/bash
# Sqoop 日调度采集脚本: MySQL gmall -> HDFS
# 用法: ./sqoop_daily.sh [日期，默认昨天]
#
# 策略说明:
#   1. 维度表（数据量小、变化慢）: 每日全量同步，保证最新状态
#   2. 事实表（数据量大、流水型）: 按日期字段增量同步，减少采集压力
#   3. 缓慢变化维（如 user_info）: 日全量同步，避免遗漏状态变更

export JAVA_HOME=/opt/module/jdk
export PATH=$JAVA_HOME/bin:/opt/module/hadoop/bin:/opt/module/sqoop/bin:$PATH

# ========== 配置参数 ==========
MYSQL_HOST=node101
MYSQL_PORT=3306
MYSQL_USER=root
MYSQL_PWD=123456
MYSQL_DB=gmall
HDFS_BASE=/datas/gmall
SQOOP=/opt/module/sqoop/bin/sqoop

# 日期参数（默认昨天）
if [ "$1" != "" ]; then
    DT=$1
else
    DT=$(date -d '-1 day' +%F)
fi

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)

echo "=========================================="
echo " 采集模式: 日调度（维度全量 + 事实增量）"
echo " 采集日期: $DT"
echo " 目标路径: $HDFS_BASE"
echo "=========================================="

# ========== 全量导入函数 ==========
import_full() {
    TABLE=$1
    echo ">>> 全量导入: $TABLE"
    $SQOOP import \
        --connect jdbc:mysql://$MYSQL_HOST:$MYSQL_PORT/$MYSQL_DB?useSSL=false \
        --username $MYSQL_USER \
        --password $MYSQL_PWD \
        --table $TABLE \
        --target-dir $HDFS_BASE/$TABLE/$DT \
        --delete-target-dir \
        --num-mappers 1 \
        --fields-terminated-by '\t' \
        --null-string '\\N' \
        --null-non-string '\\N' 2>/dev/null
    if [ $? -eq 0 ]; then
        echo "    [OK] $TABLE 导入成功"
    else
        echo "    [FAIL] $TABLE 导入失败"
    fi
}

# ========== 增量导入函数（按日期字段过滤）==========
import_increment() {
    TABLE=$1
    DATE_COL=$2
    echo ">>> 增量导入: $TABLE (按 $DATE_COL = $DT)"
    $SQOOP import \
        --connect jdbc:mysql://$MYSQL_HOST:$MYSQL_PORT/$MYSQL_DB?useSSL=false \
        --username $MYSQL_USER \
        --password $MYSQL_PWD \
        --query "SELECT * FROM $TABLE WHERE DATE($DATE_COL) = '$DT' AND \$CONDITIONS" \
        --target-dir $HDFS_BASE/$TABLE/$DT \
        --delete-target-dir \
        --num-mappers 1 \
        --fields-terminated-by '\t' \
        --null-string '\\N' \
        --null-non-string '\\N' 2>/dev/null
    if [ $? -eq 0 ]; then
        echo "    [OK] $TABLE 导入成功"
    else
        echo "    [FAIL] $TABLE 导入失败"
    fi
}

# ========== 维度表列表（每日全量）==========
# 说明: 以下表数据量较小或属于基础维度/配置信息，每日全量可保证数据最新，避免状态变更遗漏
dimension_tables=(
    activity_info           # 活动表
    activity_rule           # 优惠规则表
    activity_sku            # 活动参与商品表
    base_attr_info          # 属性表
    base_attr_value         # 属性值表
    base_category1          # 一级分类表
    base_category2          # 二级分类表
    base_category3          # 三级分类表
    base_dic                # 字典表
    base_province           # 省份表
    base_region             # 大区表
    base_sale_attr          # 销售属性表
    base_trademark          # 品牌表
    coupon_info             # 优惠券表
    coupon_range            # 优惠券范围表
    sku_attr_value          # SKU平台属性值关联表
    sku_image               # 库存单元图片表
    sku_info                # 库存单元表
    sku_sale_attr_value     # SKU销售属性值表
    spu_image               # 商品图片表
    spu_info                # 商品表
    spu_sale_attr           # SPU销售属性表
    spu_sale_attr_value     # SPU销售属性值表
    user_info               # 用户表（缓慢变化维，全量保证状态最新）
)

# ========== 事实表列表（每日增量）==========
# 说明: 以下表为流水型/事务型表，数据量大且持续增长，按时间字段增量采集可大幅降低同步压力
# 增量字段选取原则:
#   - create_time : 记录创建时间，适用于订单、支付、评论等一旦产生极少变更的流水表
#   - operate_time: 操作/变更时间，适用于状态日志类表
#   - get_time    : 领取时间，适用于优惠券领用表
increment_tables_date_col=(
    # "表名:增量字段"
    "cart_info:create_time"
    "comment_info:create_time"
    "coupon_use:get_time"
    "favor_info:create_time"
    "order_detail:create_time"
    "order_detail_activity:create_time"
    "order_detail_coupon:create_time"
    "order_info:create_time"
    "order_refund_info:create_time"
    "order_status_log:operate_time"
    "payment_info:create_time"
    "refund_payment:create_time"
)

# ========== 开始执行: 先增量事实表，后全量维度表 ==========

echo ""
echo "--- 步骤1: 增量同步事实表 (日期: $DT) ---"
for item in "${increment_tables_date_col[@]}"; do
    table_name=$(echo "$item" | cut -d':' -f1)
    date_col=$(echo "$item" | cut -d':' -f2)
    import_increment "$table_name" "$date_col"
done

echo ""
echo "--- 步骤2: 全量同步维度表 ---"
for table in "${dimension_tables[@]}"; do
    import_full "$table"
done

echo ""
echo "=========================================="
echo " 日调度采集完成！"
echo " HDFS 路径: $HDFS_BASE"
echo "=========================================="

# 清理 Sqoop 自动生成的临时 Java 文件
rm -f "$PWD"/*.java "$PWD"/*.jar "$PWD"/*.class 2>/dev/null
echo " 已清理 Sqoop 生成的临时 Java 文件"
