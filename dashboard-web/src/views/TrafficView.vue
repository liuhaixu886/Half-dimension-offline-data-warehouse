<template>
  <div class="dashboard-page">
    <!-- 渠道UV对比 -->
    <div class="dashboard-row">
      <div class="chart-card">
        <div class="card-title">各渠道 UV & 新访客对比</div>
        <div ref="uvChartRef" style="height: 280px"></div>
      </div>
    </div>

    <!-- 雷达图 + 明细表 -->
    <div class="dashboard-row row-2">
      <div class="chart-card">
        <div class="card-title">渠道质量雷达图 (TOP5)</div>
        <div ref="radarChartRef" style="height: 360px"></div>
      </div>
      <div class="chart-card">
        <div class="card-title">渠道流量明细数据</div>
        <el-table :data="tableData" style="width: 100%" max-height="340"
          :header-cell-style="{background:'#1a2147',color:'#e8eaf6',border:'none'}"
          :cell-style="{background:'#131836',color:'rgba(232,234,246,0.8)',borderColor:'rgba(65,120,255,0.1)'}">
          <el-table-column prop="ch" label="渠道" width="90" />
          <el-table-column prop="uvCount" label="UV" sortable />
          <el-table-column prop="newUvCount" label="新访客" sortable />
          <el-table-column prop="sessionCount" label="会话数" sortable />
          <el-table-column prop="avgPagePerSession" label="场均页面" />
          <el-table-column label="场均时长(s)">
            <template #default="{ row }">{{ (row.avgDuringPerSession / 1000).toFixed(1) }}</template>
          </el-table-column>
          <el-table-column label="跳出率">
            <template #default="{ row }">
              <span :style="{ color: row.bounceRate > 0.5 ? '#ef5350' : '#00e676' }">
                {{ (row.bounceRate * 100).toFixed(1) }}%
              </span>
            </template>
          </el-table-column>
        </el-table>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, watch, nextTick } from 'vue'
import * as echarts from 'echarts'
import { getTrafficByChannel } from '@/api'

const props = defineProps({ dateRange: Array })

const uvChartRef = ref(null)
const radarChartRef = ref(null)
const tableData = ref([])

let charts = []

const initCharts = () => {
  charts.forEach(c => c?.dispose())
  charts = [
    echarts.init(uvChartRef.value),
    echarts.init(radarChartRef.value)
  ]
}

const fetchData = async () => {
  if (!props.dateRange || props.dateRange.length < 2) return
  const [s, e] = props.dateRange

  try {
    const res = await getTrafficByChannel(s, e)
    const data = res.data.data || []

    // 按渠道聚合
    const chMap = {}
    data.forEach(d => {
      if (!chMap[d.ch]) {
        chMap[d.ch] = { ch: d.ch, uvCount: 0, newUvCount: 0, sessionCount: 0, pageCount: 0, avgPagePerSession: 0, avgDuringPerSession: 0, bounceRate: 0, count: 0 }
      }
      const c = chMap[d.ch]
      c.uvCount += d.uvCount || 0
      c.newUvCount += d.newUvCount || 0
      c.sessionCount += d.sessionCount || 0
      c.pageCount += d.pageCount || 0
      c.avgPagePerSession += d.avgPagePerSession || 0
      c.avgDuringPerSession += d.avgDuringPerSession || 0
      c.bounceRate += d.bounceRate || 0
      c.count++
    })

    const channels = Object.values(chMap).map(c => ({
      ...c,
      avgPagePerSession: c.count > 0 ? (c.avgPagePerSession / c.count).toFixed(1) : 0,
      avgDuringPerSession: c.count > 0 ? (c.avgDuringPerSession / c.count).toFixed(0) : 0,
      bounceRate: c.count > 0 ? c.bounceRate / c.count : 0
    })).sort((a, b) => b.uvCount - a.uvCount)

    tableData.value = channels

    // UV对比柱状图
    charts[0].setOption({
      tooltip: { trigger: 'axis', backgroundColor: 'rgba(13,18,52,0.9)', borderColor: 'rgba(65,120,255,0.3)', textStyle: { color: '#e8eaf6' } },
      legend: { data: ['总UV', '新访客'], textStyle: { color: 'rgba(232,234,246,0.7)' }, top: 0 },
      grid: { top: 40, right: 20, bottom: 30, left: 50 },
      xAxis: { type: 'category', data: channels.map(d => d.ch), axisLabel: { color: 'rgba(232,234,246,0.6)' } },
      yAxis: { type: 'value', axisLabel: { color: 'rgba(232,234,246,0.6)' }, splitLine: { lineStyle: { color: 'rgba(65,120,255,0.1)' } } },
      series: [
        { name: '总UV', type: 'bar', data: channels.map(d => d.uvCount), itemStyle: { color: new echarts.graphic.LinearGradient(0,0,0,1,[{offset:0,color:'#42a5f5'},{offset:1,color:'rgba(66,165,245,0.3)'}]), borderRadius: [4,4,0,0] } },
        { name: '新访客', type: 'bar', data: channels.map(d => d.newUvCount), itemStyle: { color: new echarts.graphic.LinearGradient(0,0,0,1,[{offset:0,color:'#00e676'},{offset:1,color:'rgba(0,230,118,0.3)'}]), borderRadius: [4,4,0,0] } }
      ]
    })

    // 雷达图 - TOP5渠道
    const top5 = channels.slice(0, 5)
    if (top5.length > 0) {
      const maxUv = Math.max(...top5.map(d => d.uvCount))
      const maxSession = Math.max(...top5.map(d => d.sessionCount))
      const maxPage = Math.max(...top5.map(d => Number(d.avgPagePerSession)))
      const maxDuring = Math.max(...top5.map(d => Number(d.avgDuringPerSession)))

      charts[1].setOption({
        tooltip: { backgroundColor: 'rgba(13,18,52,0.9)', borderColor: 'rgba(65,120,255,0.3)', textStyle: { color: '#e8eaf6' } },
        legend: { data: top5.map(d => d.ch), textStyle: { color: 'rgba(232,234,246,0.7)' }, top: 0 },
        radar: {
          indicator: [
            { name: 'UV', max: maxUv * 1.2 },
            { name: '会话数', max: maxSession * 1.2 },
            { name: '场均页面', max: maxPage * 1.5 || 10 },
            { name: '场均时长', max: maxDuring * 1.5 || 10000 },
            { name: '留存质量', max: 100 }
          ],
          shape: 'polygon',
          axisName: { color: 'rgba(232,234,246,0.7)' },
          splitArea: { areaStyle: { color: ['rgba(65,120,255,0.02)', 'rgba(65,120,255,0.05)'] } },
          axisLine: { lineStyle: { color: 'rgba(65,120,255,0.2)' } },
          splitLine: { lineStyle: { color: 'rgba(65,120,255,0.15)' } }
        },
        series: [{
          type: 'radar',
          data: top5.map((d, i) => ({
            name: d.ch,
            value: [d.uvCount, d.sessionCount, Number(d.avgPagePerSession), Number(d.avgDuringPerSession), ((1 - d.bounceRate) * 100).toFixed(0)],
            lineStyle: { width: 2 },
            areaStyle: { opacity: 0.1 }
          }))
        }]
      })
    }
  } catch (err) { console.error('加载流量数据失败', err) }
}

onMounted(async () => {
  await nextTick()
  initCharts()
  fetchData()
  window.addEventListener('resize', () => charts.forEach(c => c?.resize()))
})

watch(() => props.dateRange, fetchData, { deep: true })
</script>
