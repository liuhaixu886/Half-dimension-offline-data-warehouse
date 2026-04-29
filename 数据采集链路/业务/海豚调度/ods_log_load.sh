#!/bin/bash
# ODS日志表分区加载脚本（海豚调度Shell节点）
# 数据源: /datas/logs/{日期}/
# 目标表: hdo_ods.ods_log (JsonSerDe, LOAD DATA INPATH 会移动文件)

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
HDFS_LOG_PATH=/datas/logs/${DT}

echo "=========================================="
echo " ODS 日志表加载"
echo " 日期: ${DT}"
echo " 数据源: ${HDFS_LOG_PATH}/"
echo " 目标表: ${HIVE_DB}.ods_log"
echo "=========================================="

# 检查HDFS日志路径是否存在
hadoop fs -test -d "${HDFS_LOG_PATH}" 2>/dev/null
if [ $? -ne 0 ]; then
    echo "[FAIL] HDFS路径不存在: ${HDFS_LOG_PATH}"
    exit 1
fi

# 检查目录下是否有文件
file_count=$(hadoop fs -ls "${HDFS_LOG_PATH}/" 2>/dev/null | grep -c "^-")
if [ "${file_count}" == "0" ]; then
    echo "[FAIL] HDFS路径下无文件: ${HDFS_LOG_PATH}"
    exit 1
fi
echo "检测到 ${file_count} 个日志文件"

# LOAD DATA INPATH（注意：会将文件从源路径移动到Hive表目录）
hive -e "
    LOAD DATA INPATH '${HDFS_LOG_PATH}/'
    OVERWRITE INTO TABLE ${HIVE_DB}.ods_log
    PARTITION (dt = '${DT}');
" 2>/dev/null

if [ $? -eq 0 ]; then
    # 校验行数
    count=$(hive -S -e "SELECT COUNT(1) FROM ${HIVE_DB}.ods_log WHERE dt='${DT}';" 2>/dev/null | tr -d '[:space:]')
    echo ""
    echo "[OK] ods_log 加载成功, dt=${DT}, ${count} 条"
else
    echo ""
    echo "[FAIL] ods_log 加载失败"
    exit 1
fi

echo "=========================================="
