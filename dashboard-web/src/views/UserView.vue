<template>
  <div class="dashboard-page">
    <!-- KPI 指标卡 -->
    <div class="dashboard-row row-3">
      <div class="kpi-card">
        <div class="kpi-icon"><el-icon :size="24"><UserFilled /></el-icon></div>
        <div class="kpi-value">{{ kpis.register }}</div>
        <div class="kpi-label">今日注册</div>
      </div>
      <div class="kpi-card">
        <div class="kpi-icon"><el-icon :size="24"><ShoppingCart /></el-icon></div>
        <div class="kpi-value">{{ kpis.orderUser }}</div>
        <div class="kpi-label">今日下单人数</div>
      </div>
      <div class="kpi-card">
        <div class="kpi-icon"><el-icon :size="24"><Finished /></el-icon></div>
        <div class="kpi-value">{{ kpis.convertRate }}</div>
        <div class="kpi-label">下单→支付转化率</div>
      </div>
    </div>

    <!-- 人数趋势 -->
    <div class="dashboard-row">
      <div class="chart-card">
        <div class="card-title">用户漏斗各环节人数趋势</div>
        <div ref="trendChartRef" style="height: 280px"></div>
      </div>
    </div>

    <!-- 漏斗 + 转化率趋势 -->
    <div class="dashboard-row row-2">
      <div class="chart-card">
        <div class="card-title">用户行为转化漏斗</div>
        <div ref="funnelChartRef" style="height: 320px"></div>
      </div>
      <div class="chart-card">
        <div class="card-title">各环节转化率日趋势</div>
        <div ref="rateChartRef" style="height: 320px"></div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, watch, nextTick } from 'vue'
import * as echarts from 'echarts'
import { getUserStats, getUserConvert } from '@/api'
import { UserFilled, ShoppingCart, Finished } from '@element-plus/icons-vue'

const props = defineProps({ dateRange: Array })

const trendChartRef = ref(null)
const funnelChartRef = ref(null)
const rateChartRef = ref(null)

const kpis = ref({ register: '0 人', orderUser: '0 人', convertRate: '0%' })

let charts = []

const initCharts = () => {
  charts.forEach(c => c?.dispose())
  charts = [
    echarts.init(trendChartRef.value),
    echarts.init(funnelChartRef.value),
    echarts.init(rateChartRef.value)
  ]
}

const fetchData = async () => {
  if (!props.dateRange || props.dateRange.length < 2) return
  const [s, e] = props.dateRange

  try {
    const [statsRes, convertRes] = await Promise.all([
      getUserStats(s, e), getUserConvert(s, e)
    ])

    const statsData = statsRes.data.data || []
    const convertData = convertRes.data.data || []

    // KPI
    if (statsData.length > 0) {
      const latest = statsData[statsData.length - 1]
      kpis.value = {
        register: `${latest.registerCount || 0} 人`,
        orderUser: `${latest.orderUserCount || 0} 人`,
        convertRate: `${((latest.orderToPaymentRate || 0) * 100).toFixed(1)}%`
      }
    }

    // 人数趋势
    charts[0].setOption({
      tooltip: { trigger: 'axis', backgroundColor: 'rgba(13,18,52,0.9)', borderColor: 'rgba(65,120,255,0.3)', textStyle: { color: '#e8eaf6' } },
      legend: { data: ['注册人数', '下单人数', '支付人数'], textStyle: { color: 'rgba(232,234,246,0.7)' }, top: 0 },
      grid: { top: 40, right: 20, bottom: 30, left: 50 },
      xAxis: { type: 'category', data: statsData.map(d => d.dt), axisLabel: { color: 'rgba(232,234,246,0.6)' } },
      yAxis: { type: 'value', axisLabel: { color: 'rgba(232,234,246,0.6)' }, splitLine: { lineStyle: { color: 'rgba(65,120,255,0.1)' } } },
      series: [
        { name: '注册人数', type: 'line', data: statsData.map(d => d.registerCount), smooth: true, lineStyle: { color: '#00e676', width: 2 }, symbol: 'circle', symbolSize: 5 },
        { name: '下单人数', type: 'line', data: statsData.map(d => d.orderUserCount), smooth: true, lineStyle: { color: '#42a5f5', width: 2 }, symbol: 'circle', symbolSize: 5 },
        { name: '支付人数', type: 'line', data: statsData.map(d => d.paymentUserCount), smooth: true, lineStyle: { color: '#ffa726', width: 2 }, symbol: 'circle', symbolSize: 5 }
      ]
    })

    // 漏斗图
    if (convertData.length > 0) {
      const latest = convertData[convertData.length - 1]
      charts[1].setOption({
        tooltip: { backgroundColor: 'rgba(13,18,52,0.9)', borderColor: 'rgba(65,120,255,0.3)', textStyle: { color: '#e8eaf6' } },
        series: [{
          type: 'funnel', left: '15%', right: '15%', top: 20, bottom: 20,
          min: 0, max: latest.visitUserCount || 100,
          sort: 'descending', gap: 4,
          label: { show: true, position: 'inside', color: '#fff', formatter: '{b}\n{c}人' },
          itemStyle: { borderWidth: 0 },
          data: [
            { value: latest.visitUserCount, name: '浏览', itemStyle: { color: new echarts.graphic.LinearGradient(0,0,1,0,[{offset:0,color:'#64b5f6'},{offset:1,color:'#42a5f5'}]) } },
            { value: latest.cartUserCount, name: '加购', itemStyle: { color: new echarts.graphic.LinearGradient(0,0,1,0,[{offset:0,color:'#4dd0e1'},{offset:1,color:'#00bcd4'}]) } },
            { value: latest.orderUserCount, name: '下单', itemStyle: { color: new echarts.graphic.LinearGradient(0,0,1,0,[{offset:0,color:'#81c784'},{offset:1,color:'#4caf50'}]) } },
            { value: latest.paymentUserCount, name: '支付', itemStyle: { color: new echarts.graphic.LinearGradient(0,0,1,0,[{offset:0,color:'#ffb74d'},{offset:1,color:'#ff9800'}]) } }
          ]
        }]
      })

      // 转化率趋势
      charts[2].setOption({
        tooltip: { trigger: 'axis', backgroundColor: 'rgba(13,18,52,0.9)', borderColor: 'rgba(65,120,255,0.3)', textStyle: { color: '#e8eaf6' } },
        legend: { data: ['浏览→加购', '加购→下单', '下单→支付'], textStyle: { color: 'rgba(232,234,246,0.7)' }, top: 0 },
        grid: { top: 40, right: 20, bottom: 30, left: 50 },
        xAxis: { type: 'category', data: convertData.map(d => d.dt), axisLabel: { color: 'rgba(232,234,246,0.6)' } },
        yAxis: { type: 'value', axisLabel: { color: 'rgba(232,234,246,0.6)', formatter: '{value}%' }, splitLine: { lineStyle: { color: 'rgba(65,120,255,0.1)' } }, max: 100 },
        series: [
          { name: '浏览→加购', type: 'line', data: convertData.map(d => ((d.visitToCartRate||0)*100).toFixed(1)), smooth: true, lineStyle: { color: '#64b5f6', width: 2 } },
          { name: '加购→下单', type: 'line', data: convertData.map(d => ((d.cartToOrderRate||0)*100).toFixed(1)), smooth: true, lineStyle: { color: '#4dd0e1', width: 2 } },
          { name: '下单→支付', type: 'line', data: convertData.map(d => ((d.orderToPaymentRate||0)*100).toFixed(1)), smooth: true, lineStyle: { color: '#ffb74d', width: 2 } }
        ]
      })
    }
  } catch (err) { console.error('加载用户数据失败', err) }
}

onMounted(async () => {
  await nextTick()
  initCharts()
  fetchData()
  window.addEventListener('resize', () => charts.forEach(c => c?.resize()))
})

watch(() => props.dateRange, fetchData, { deep: true })
</script>
