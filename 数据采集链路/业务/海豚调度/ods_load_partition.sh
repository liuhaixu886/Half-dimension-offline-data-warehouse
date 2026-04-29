#!/bin/bash
# ODS层分区加载脚本（海豚调度Shell节点）
# 用法: ./ods_load_partition.sh [日期，默认昨天]
# HDFS数据路径: /datas/gmall/{表名}/{日期}
# Hive分区路径: ALTER TABLE hdo_ods.ods_{表名} ADD PARTITION(dt='日期') LOCATION '...'

export JAVA_HOME=/opt/module/jdk
export PATH=$JAVA_HOME/bin:/opt/module/hadoop/bin:/opt/module/hive/bin:$PATH

# ========== 日期参数 ==========
# 优先使用海豚调度项目参数 to_date，其次取命令行参数，最后默认昨天
if [ "${to_date}" != "" ]; then
    DT=${to_date}
elif [ "$1" != "" ]; then
    DT=$1
else
    DT=$(date -d '-1 day' +%F)
fi

HIVE_DB=hdo_ods
HDFS_BASE=/datas/gmall

echo "=========================================="
echo " ODS 分区加载"
echo " 日期: ${DT}"
echo " HDFS: ${HDFS_BASE}/{table}/${DT}"
echo "=========================================="

# ========== 22张ODS表（ODS表名:HDFS目录名）==========
tables=(
    # 订单支付
    "ods_order_info:order_info"
    "ods_order_detail:order_detail"
    "ods_order_status_log:order_status_log"
    "ods_payment_info:payment_info"
    "ods_order_refund_info:order_refund_info"
    "ods_refund_payment:refund_payment"
    # 用户交互
    "ods_user_info:user_info"
    "ods_cart_info:cart_info"
    "ods_comment_info:comment_info"
    "ods_favor_info:favor_info"
    # 地址字典
    "ods_base_region:base_region"
    "ods_base_province:base_province"
    "ods_base_dic:base_dic"
    # 平台属性
    "ods_base_attr_info:base_attr_info"
    "ods_base_attr_value:base_attr_value"
    "ods_sku_attr_value:sku_attr_value"
    # 商品体系
    "ods_spu_info:spu_info"
    "ods_sku_info:sku_info"
    # 类目品牌
    "ods_base_category1:base_category1"
    "ods_base_category2:base_category2"
    "ods_base_category3:base_category3"
    "ods_base_trademark:base_trademark"
)

# ========== 加载分区 ==========
fail_count=0
success_count=0

for item in "${tables[@]}"; do
    hive_table=$(echo "${item}" | cut -d':' -f1)
    hdfs_dir=$(echo "${item}" | cut -d':' -f2)
    hdfs_path="${HDFS_BASE}/${hdfs_dir}/${DT}"

    # 检查HDFS路径是否存在
    hadoop fs -test -d "${hdfs_path}" 2>/dev/null
    if [ $? -ne 0 ]; then
        echo "[SKIP] ${hive_table} - HDFS路径不存在: ${hdfs_path}"
        continue
    fi

    # 添加分区
    hive -e "
        ALTER TABLE ${HIVE_DB}.${hive_table}
        ADD IF NOT EXISTS PARTITION(dt='${DT}')
        LOCATION '${hdfs_path}';
    " 2>/dev/null

    if [ $? -eq 0 ]; then
        echo "[OK]   ${hive_table}  <--  ${hdfs_path}"
        ((success_count++))
    else
        echo "[FAIL] ${hive_table}"
        ((fail_count++))
    fi
done

echo ""
echo "=========================================="
echo " 加载完成: 成功 ${success_count} 张, 失败 ${fail_count} 张"
echo "=========================================="

if [ ${fail_count} -gt 0 ]; then
    exit 1
fi
