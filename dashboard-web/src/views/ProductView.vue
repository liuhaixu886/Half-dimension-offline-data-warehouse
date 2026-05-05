<template>
  <div class="dashboard-page">
    <!-- 品牌TOP10 + 品类饼图 -->
    <div class="dashboard-row row-6-4">
      <div class="chart-card">
        <div class="card-title">品牌 GMV TOP 10</div>
        <div ref="tmChartRef" style="height: 320px"></div>
      </div>
      <div class="chart-card">
        <div class="card-title">一级品类 GMV 占比</div>
        <div ref="pieChartRef" style="height: 320px"></div>
      </div>
    </div>

    <!-- 品类明细表 -->
    <div class="dashboard-row">
      <div class="chart-card">
        <div class="card-title">品类交易明细</div>
        <el-table :data="cateTableData" style="width: 100%" max-height="280"
          :header-cell-style="{background:'#1a2147',color:'#e8eaf6',border:'none'}"
          :cell-style="{background:'#131836',color:'rgba(232,234,246,0.8)',borderColor:'rgba(65,120,255,0.1)'}">
          <el-table-column prop="category1Name" label="一级品类" width="120" />
          <el-table-column prop="category2Name" label="二级品类" width="140" />
          <el-table-column prop="category3Name" label="三级品类" width="160" />
          <el-table-column prop="orderCount" label="下单数" sortable />
          <el-table-column prop="orderSkuCount" label="下单件数" sortable />
          <el-table-column prop="orderUserCount" label="下单人数" sortable />
          <el-table-column prop="orderTotalAmount" label="GMV" sortable>
            <template #default="{ row }">¥{{ Number(row.orderTotalAmount).toLocaleString() }}</template>
          </el-table-column>
        </el-table>
      </div>
    </div>

    <!-- 收藏加购TOP -->
    <div class="dashboard-row">
      <div class="chart-card">
        <div class="card-title">商品收藏 & 加购 TOP 10</div>
        <div ref="cartChartRef" style="height: 300px"></div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, watch, nextTick } from 'vue'
import * as echarts from 'echarts'
import { getProductByTm, getProductByCate, getSkuTop } from '@/api'

const props = defineProps({ dateRange: Array })

const tmChartRef = ref(null)
const pieChartRef = ref(null)
const cartChartRef = ref(null)
const cateTableData = ref([])

let charts = []

const initCharts = () => {
  charts.forEach(c => c?.dispose())
  charts = [
    echarts.init(tmChartRef.value),
    echarts.init(pieChartRef.value),
    echarts.init(cartChartRef.value)
  ]
}

const fetchData = async () => {
  if (!props.dateRange || props.dateRange.length < 2) return
  const [s, e] = props.dateRange

  try {
    const [tmRes, cateRes, skuRes] = await Promise.all([
      getProductByTm(s, e), getProductByCate(s, e), getSkuTop(s, e)
    ])

    const tmData = (tmRes.data.data || []).slice(0, 10)
    const cateData = cateRes.data.data || []
    const skuData = (skuRes.data.data || []).slice(0, 10)

    cateTableData.value = cateData.slice(0, 50)

    // 品牌TOP10
    charts[0].setOption({
      tooltip: { backgroundColor: 'rgba(13,18,52,0.9)', borderColor: 'rgba(65,120,255,0.3)', textStyle: { color: '#e8eaf6' } },
      grid: { top: 10, right: 40, bottom: 10, left: 100 },
      xAxis: { type: 'value', axisLabel: { color: 'rgba(232,234,246,0.6)' }, splitLine: { lineStyle: { color: 'rgba(65,120,255,0.1)' } } },
      yAxis: { type: 'category', data: tmData.map(d => d.tmName).reverse(), axisLabel: { color: 'rgba(232,234,246,0.8)' } },
      series: [{
        type: 'bar', data: tmData.map(d => d.orderTotalAmount).reverse(),
        itemStyle: { color: new echarts.graphic.LinearGradient(0,0,1,0,[{offset:0,color:'rgba(102,126,234,0.3)'},{offset:1,color:'#667eea'}]), borderRadius: [0,6,6,0] },
        barWidth: 22,
        label: { show: true, position: 'right', color: 'rgba(232,234,246,0.7)', formatter: p => '¥'+(p.value/10000).toFixed(1)+'万' }
      }]
    })

    // 品类饼图
    const cate1Map = {}
    cateData.forEach(d => {
      if (!cate1Map[d.category1Name]) cate1Map[d.category1Name] = 0
      cate1Map[d.category1Name] += d.orderTotalAmount || 0
    })
    const pieData = Object.entries(cate1Map).map(([name, value]) => ({ name, value }))

    charts[1].setOption({
      tooltip: { backgroundColor: 'rgba(13,18,52,0.9)', borderColor: 'rgba(65,120,255,0.3)', textStyle: { color: '#e8eaf6' } },
      series: [{
        type: 'pie', radius: ['45%', '72%'], center: ['50%', '50%'],
        data: pieData,
        label: { color: 'rgba(232,234,246,0.8)', formatter: '{b}\n{d}%' },
        itemStyle: { borderColor: '#131836', borderWidth: 2 },
        emphasis: { itemStyle: { shadowBlur: 20, shadowColor: 'rgba(0,229,255,0.3)' } }
      }]
    })

    // 收藏加购TOP10
    charts[2].setOption({
      tooltip: { backgroundColor: 'rgba(13,18,52,0.9)', borderColor: 'rgba(65,120,255,0.3)', textStyle: { color: '#e8eaf6' } },
      grid: { top: 30, right: 20, bottom: 50, left: 20 },
      xAxis: { type: 'category', data: skuData.map(d => d.skuName?.substring(0, 8)), axisLabel: { color: 'rgba(232,234,246,0.6)', rotate: 30 } },
      yAxis: { type: 'value', axisLabel: { color: 'rgba(232,234,246,0.6)' }, splitLine: { lineStyle: { color: 'rgba(65,120,255,0.1)' } } },
      series: [
        { name: '收藏数', type: 'bar', data: skuData.map(d => d.favorAddCount), itemStyle: { color: '#ef5350' } },
        { name: '加购次数', type: 'bar', data: skuData.map(d => d.cartAddCount), itemStyle: { color: '#ffa726' } }
      ]
    })

  } catch (err) { console.error('加载商品数据失败', err) }
}

onMounted(async () => {
  await nextTick()
  initCharts()
  fetchData()
  window.addEventListener('resize', () => charts.forEach(c => c?.resize()))
})

watch(() => props.dateRange, fetchData, { deep: true })
</script>
