<template>
  <div class="dashboard-page">
    <!-- KPI 指标卡 -->
    <div class="dashboard-row row-4">
      <div class="kpi-card" v-for="kpi in kpiList" :key="kpi.label">
        <div class="kpi-icon"><el-icon :size="24"><component :is="kpi.icon" /></el-icon></div>
        <div class="kpi-value">{{ kpi.value }}</div>
        <div class="kpi-label">{{ kpi.label }}</div>
      </div>
    </div>

    <!-- GMV趋势 + 订单趋势 -->
    <div class="dashboard-row row-6-4">
      <div class="chart-card">
        <div class="card-title">GMV & 支付金额日趋势</div>
        <div ref="gmvChartRef" style="height: 280px"></div>
      </div>
      <div class="chart-card">
        <div class="card-title">订单量 & 下单人数趋势</div>
        <div ref="orderChartRef" style="height: 280px"></div>
      </div>
    </div>

    <!-- 优惠构成 + 省份地图 -->
    <div class="dashboard-row row-4-6">
      <div class="chart-card">
        <div class="card-title">每日优惠金额构成</div>
        <div ref="couponChartRef" style="height: 300px"></div>
      </div>
      <div class="chart-card">
        <div class="card-title">各省份 GMV 分布</div>
        <div ref="mapChartRef" style="height: 300px"></div>
      </div>
    </div>

    <!-- 大区排行 -->
    <div class="dashboard-row">
      <div class="chart-card">
        <div class="card-title">七大区 GMV 排行</div>
        <div ref="regionChartRef" style="height: 220px"></div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, watch, nextTick } from 'vue'
import * as echarts from 'echarts'
import { getTradeStats, getTradeByProvince } from '@/api'

const props = defineProps({ dateRange: Array })

const gmvChartRef = ref(null)
const orderChartRef = ref(null)
const couponChartRef = ref(null)
const mapChartRef = ref(null)
const regionChartRef = ref(null)

const kpiList = ref([
  { label: 'GMV (实付总金额)', value: '¥0', icon: 'Wallet' },
  { label: '订单总数', value: '0 单', icon: 'Document' },
  { label: '客单价', value: '¥0', icon: 'PriceTag' },
  { label: '退款率', value: '0%', icon: 'RefreshLeft' }
])

let charts = []

const initCharts = () => {
  charts.forEach(c => c?.dispose())
  charts = [
    echarts.init(gmvChartRef.value),
    echarts.init(orderChartRef.value),
    echarts.init(couponChartRef.value),
    echarts.init(mapChartRef.value),
    echarts.init(regionChartRef.value)
  ]
}

const darkTheme = {
  textStyle: { color: 'rgba(232,234,246,0.8)' },
  axisLine: { lineStyle: { color: 'rgba(65,120,255,0.3)' } },
  splitLine: { lineStyle: { color: 'rgba(65,120,255,0.1)' } }
}

const fetchData = async () => {
  if (!props.dateRange || props.dateRange.length < 2) return
  const [s, e] = props.dateRange

  try {
    const [tradeRes, provRes] = await Promise.all([
      getTradeStats(s, e),
      getTradeByProvince(s, e)
    ])

    const tradeData = tradeRes.data.data || []
    const provData = provRes.data.data || []

    if (tradeData.length > 0) {
      const totalGmv = tradeData.reduce((sum, d) => sum + Number(d.orderTotalAmount || 0), 0)
      const totalOrders = tradeData.reduce((sum, d) => sum + Number(d.orderCount || 0), 0)
      const totalRefund = tradeData.reduce((sum, d) => sum + Number(d.refundAmount || 0), 0)
      const refundRate = totalGmv > 0 ? (totalRefund / totalGmv * 100).toFixed(2) : 0
      // 客单价直接对 avg_order_amount 求和
      const totalAvgOrderAmount = tradeData.reduce((sum, d) => sum + Number(d.avgOrderAmount || 0), 0)

      kpiList.value = [
        { label: 'GMV (实付总金额)', value: `¥${totalGmv.toLocaleString()}`, icon: 'Wallet' },
        { label: '订单总数', value: `${totalOrders.toLocaleString()} 单`, icon: 'Document' },
        { label: '客单价', value: `¥${totalAvgOrderAmount.toLocaleString()}`, icon: 'PriceTag' },
        { label: '退款率', value: `${refundRate}%`, icon: 'RefreshLeft' }
      ]

      // GMV趋势图
      charts[0].setOption({
        tooltip: { trigger: 'axis', backgroundColor: 'rgba(13,18,52,0.9)', borderColor: 'rgba(65,120,255,0.3)', textStyle: { color: '#e8eaf6' } },
        grid: { top: 30, right: 20, bottom: 30, left: 60 },
        xAxis: { type: 'category', data: tradeData.map(d => d.dt), axisLabel: { color: 'rgba(232,234,246,0.6)' }, ...darkTheme },
        yAxis: { type: 'value', axisLabel: { color: 'rgba(232,234,246,0.6)', formatter: v => (v/10000).toFixed(0)+'万' }, splitLine: darkTheme.splitLine },
        series: [
          { name: 'GMV', type: 'line', data: tradeData.map(d => d.orderTotalAmount), smooth: true, lineStyle: { width: 3, color: new echarts.graphic.LinearGradient(0,0,1,0,[{offset:0,color:'#00e5ff'},{offset:1,color:'#4178ff'}]) }, areaStyle: { color: new echarts.graphic.LinearGradient(0,0,0,1,[{offset:0,color:'rgba(0,229,255,0.3)'},{offset:1,color:'rgba(0,229,255,0)'}]) }, symbol: 'circle', symbolSize: 6 },
          { name: '支付金额', type: 'line', data: tradeData.map(d => d.paymentAmount), smooth: true, lineStyle: { width: 2, color: '#ffa726' }, symbol: 'circle', symbolSize: 4 }
        ]
      })

      // 订单趋势图
      charts[1].setOption({
        tooltip: { trigger: 'axis', backgroundColor: 'rgba(13,18,52,0.9)', borderColor: 'rgba(65,120,255,0.3)', textStyle: { color: '#e8eaf6' } },
        grid: { top: 30, right: 60, bottom: 30, left: 50 },
        xAxis: { type: 'category', data: tradeData.map(d => d.dt), axisLabel: { color: 'rgba(232,234,246,0.6)' } },
        yAxis: [
          { type: 'value', axisLabel: { color: 'rgba(232,234,246,0.6)' }, splitLine: darkTheme.splitLine },
          { type: 'value', axisLabel: { color: 'rgba(232,234,246,0.6)' }, splitLine: { show: false } }
        ],
        series: [
          { name: '订单数', type: 'bar', data: tradeData.map(d => d.orderCount), itemStyle: { color: new echarts.graphic.LinearGradient(0,0,0,1,[{offset:0,color:'#667eea'},{offset:1,color:'rgba(102,126,234,0.3)'}]), borderRadius: [4,4,0,0] } },
          { name: '下单人数', type: 'line', yAxisIndex: 1, data: tradeData.map(d => d.orderUserCount), smooth: true, lineStyle: { color: '#00e676', width: 2 }, symbol: 'circle', symbolSize: 5 }
        ]
      })

      // 优惠构成
      charts[2].setOption({
        tooltip: { trigger: 'axis', backgroundColor: 'rgba(13,18,52,0.9)', borderColor: 'rgba(65,120,255,0.3)', textStyle: { color: '#e8eaf6' } },
        grid: { top: 30, right: 20, bottom: 30, left: 60 },
        xAxis: { type: 'category', data: tradeData.map(d => d.dt), axisLabel: { color: 'rgba(232,234,246,0.6)' } },
        yAxis: { type: 'value', axisLabel: { color: 'rgba(232,234,246,0.6)' }, splitLine: darkTheme.splitLine },
        series: [
          { name: '活动优惠', type: 'bar', stack: 'total', data: tradeData.map(d => d.activityReduceAmount), itemStyle: { color: '#ff7043' } },
          { name: '优惠券', type: 'bar', stack: 'total', data: tradeData.map(d => d.couponReduceAmount), itemStyle: { color: '#42a5f5' } }
        ]
      })
    }

    // 省份数据 - 用柱状图替代地图(不需要注册地图JSON)
    if (provData.length > 0) {
      const top10Prov = provData.slice(0, 15)
      charts[3].setOption({
        tooltip: { trigger: 'axis', backgroundColor: 'rgba(13,18,52,0.9)', borderColor: 'rgba(65,120,255,0.3)', textStyle: { color: '#e8eaf6' } },
        grid: { top: 10, right: 20, bottom: 30, left: 80 },
        xAxis: { type: 'value', axisLabel: { color: 'rgba(232,234,246,0.6)' }, splitLine: darkTheme.splitLine },
        yAxis: { type: 'category', data: top10Prov.map(d => d.provinceName).reverse(), axisLabel: { color: 'rgba(232,234,246,0.8)' } },
        series: [{
          type: 'bar', data: top10Prov.map(d => d.orderTotalAmount).reverse(),
          itemStyle: { color: new echarts.graphic.LinearGradient(0,0,1,0,[{offset:0,color:'rgba(0,229,255,0.2)'},{offset:1,color:'#00e5ff'}]), borderRadius: [0,4,4,0] },
          barWidth: 16
        }]
      })

      // 大区排行
      const regionMap = {}
      provData.forEach(d => {
        if (!regionMap[d.regionName]) regionMap[d.regionName] = 0
        regionMap[d.regionName] += Number(d.orderTotalAmount || 0)
      })
      const regionList = Object.entries(regionMap).sort((a, b) => b[1] - a[1])

      charts[4].setOption({
        tooltip: { trigger: 'axis', backgroundColor: 'rgba(13,18,52,0.9)', borderColor: 'rgba(65,120,255,0.3)', textStyle: { color: '#e8eaf6' } },
        grid: { top: 10, right: 20, bottom: 30, left: 80 },
        xAxis: { type: 'value', axisLabel: { color: 'rgba(232,234,246,0.6)' }, splitLine: darkTheme.splitLine },
        yAxis: { type: 'category', data: regionList.map(r => r[0]).reverse(), axisLabel: { color: 'rgba(232,234,246,0.8)' } },
        series: [{
          type: 'bar', data: regionList.map(r => r[1]).reverse(),
          itemStyle: { color: new echarts.graphic.LinearGradient(0,0,1,0,[{offset:0,color:'rgba(102,126,234,0.3)'},{offset:1,color:'#667eea'}]), borderRadius: [0,6,6,0] },
          barWidth: 20,
          label: { show: true, position: 'right', color: 'rgba(232,234,246,0.8)', formatter: p => '¥' + (p.value/10000).toFixed(1) + '万' }
        }]
      })
    }
  } catch (err) {
    console.error('加载交易数据失败', err)
  }
}

onMounted(async () => {
  await nextTick()
  initCharts()
  fetchData()
  window.addEventListener('resize', () => charts.forEach(c => c?.resize()))
})

watch(() => props.dateRange, fetchData, { deep: true })
</script>
