#!/bin/bash
# Sqoop 全量初始化脚本: MySQL gmall -> HDFS
# 用途: 首次数据加载，所有表均以全量方式导入
# 用法: ./sqoop_full_init.sh [日期，默认昨天]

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
echo " 采集模式: 全量初始化（首次加载）"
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

# ========== 全量同步表列表（包含所有维度表与事实表）==========
all_tables=(
    # ---------- 维度表 ----------
    activity_info
    activity_rule
    activity_sku
    base_attr_info
    base_attr_value
    base_category1
    base_category2
    base_category3
    base_dic
    base_province
    base_region
    base_sale_attr
    base_trademark
    coupon_info
    coupon_range
    sku_attr_value
    sku_image
    sku_info
    sku_sale_attr_value
    spu_image
    spu_info
    spu_sale_attr
    spu_sale_attr_value
    user_info
    # ---------- 事实表 ----------
    cart_info
    comment_info
    coupon_use
    favor_info
    order_detail
    order_detail_activity
    order_detail_coupon
    order_info
    order_refund_info
    order_status_log
    payment_info
    refund_payment
)

echo ""
echo "--- 开始全量同步所有表 ---"
for table in "${all_tables[@]}"; do
    import_full $table
done

echo ""
echo "=========================================="
echo " 全量初始化完成！"
echo " HDFS 路径: $HDFS_BASE"
echo "=========================================="

# 清理 Sqoop 自动生成的临时 Java 文件
rm -f "$PWD"/*.java "$PWD"/*.jar "$PWD"/*.class 2>/dev/null
echo " 已清理 Sqoop 生成的临时 Java 文件"
