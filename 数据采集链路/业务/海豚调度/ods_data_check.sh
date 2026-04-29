#!/bin/bash
# ODS层数据校验脚本（海豚调度Shell节点）
# 用法: ./ods_data_check.sh [日期，默认昨天]
# 校验逻辑: 检查核心表当天分区是否有数据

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

echo "=========================================="
echo " ODS 数据校验"
echo " 日期: ${DT}"
echo "=========================================="

# ========== 核心校验表 ==========
check_tables=(
    ods_order_info
    ods_order_detail
    ods_payment_info
    ods_user_info
    ods_sku_info
    ods_base_dic
)

has_error=0

for table in "${check_tables[@]}"; do
    count=$(hive -S -e "SELECT COUNT(1) FROM ${HIVE_DB}.${table} WHERE dt='${DT}';" 2>/dev/null)
    count=$(echo "${count}" | tr -d '[:space:]')

    if [ -z "${count}" ] || [ "${count}" == "0" ]; then
        echo "[WARN] ${table}: 0 条 (分区为空!)"
        has_error=1
    else
        echo "[OK]   ${table}: ${count} 条"
    fi
done

echo ""
echo "=========================================="
if [ ${has_error} -eq 1 ]; then
    echo " 校验未通过，存在空分区!"
    exit 1
else
    echo " 校验通过"
fi
echo "=========================================="
