<template>
  <div class="dashboard-page">
    <!-- 地图控制栏 -->
    <div class="map-control-bar">
      <div class="breadcrumb">
        <span class="crumb clickable" @click="backToChina">中国</span>
        <template v-if="currentProvince">
          <span class="crumb-sep">›</span>
          <span class="crumb active">{{ currentProvince }}</span>
        </template>
      </div>
      <div class="map-legend">
        <span class="legend-item"><i class="dot" style="background:#00e5ff"></i>GMV分布</span>
        <span class="legend-item"><i class="dot" style="background:#ffa726"></i>订单密度</span>
      </div>
    </div>

    <!-- 地图主体 + 右侧面板 -->
    <div class="map-main-row">
      <div class="chart-card map-card">
        <div ref="mapChartRef" style="height: 100%; width: 100%"></div>
        <div class="map-tip" v-if="!currentProvince">点击省份查看详情看板</div>
        <div class="map-tip" v-else>
          <el-button type="primary" size="small" @click="backToChina" plain>
            <el-icon><Back /></el-icon> 返回全国
          </el-button>
        </div>
      </div>

      <!-- 右侧信息面板 -->
      <div class="map-side-panel">
        <!-- 当前选中区域KPI -->
        <div class="chart-card mini-card">
          <div class="card-title">{{ currentProvince || '全国' }} 核心指标</div>
          <div class="kpi-grid">
            <div class="kpi-mini" v-for="kpi in regionKpis" :key="kpi.label">
              <div class="kpi-mini-value">{{ kpi.value }}</div>
              <div class="kpi-mini-label">{{ kpi.label }}</div>
            </div>
          </div>
        </div>

        <!-- 省份/城市排行 -->
        <div class="chart-card mini-card">
          <div class="card-title">{{ currentProvince ? '区域' : '省份' }} GMV 排行</div>
          <div ref="rankChartRef" style="height: 260px"></div>
        </div>

        <!-- 大区对比 -->
        <div class="chart-card mini-card">
          <div class="card-title">七大区 GMV 占比</div>
          <div ref="regionPieRef" style="height: 220px"></div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, watch, nextTick } from 'vue'
import { useRouter } from 'vue-router'
import * as echarts from 'echarts'
import { getTradeByProvince } from '@/api'
import { Back } from '@element-plus/icons-vue'

const router = useRouter()

const props = defineProps({ dateRange: Array })

const mapChartRef = ref(null)
const rankChartRef = ref(null)
const regionPieRef = ref(null)

const currentProvince = ref('')
const provData = ref([])

const regionKpis = ref([
  { label: 'GMV', value: '¥0' },
  { label: '订单数', value: '0' },
  { label: '下单人数', value: '0' },
  { label: '省份数', value: '0' }
])

let mapChart = null
let rankChart = null
let regionPieChart = null

// 阿里DataV地图JSON接口
const GEOJSON_BASE = 'https://geo.datav.aliyun.com/areas_v3/bound'

// 省份编码映射
const provinceCodeMap = {
  '北京市': '110000', '天津市': '120000', '河北省': '130000', '山西省': '140000',
  '内蒙古自治区': '150000', '辽宁省': '210000', '吉林省': '220000', '黑龙江省': '230000',
  '上海市': '310000', '江苏省': '320000', '浙江省': '330000', '安徽省': '340000',
  '福建省': '350000', '江西省': '360000', '山东省': '370000', '河南省': '410000',
  '湖北省': '420000', '湖南省': '430000', '广东省': '440000', '广西壮族自治区': '450000',
  '海南省': '460000', '重庆市': '500000', '四川省': '510000', '贵州省': '520000',
  '云南省': '530000', '西藏自治区': '540000', '陕西省': '610000', '甘肃省': '620000',
  '青海省': '630000', '宁夏回族自治区': '640000', '新疆维吾尔自治区': '650000',
  '台湾省': '710000', '香港特别行政区': '810000', '澳门特别行政区': '820000'
}

// 省份名简称映射（数据库中可能用简称）
const provinceNameMap = {
  '北京': '北京市', '天津': '天津市', '河北': '河北省', '山西': '山西省',
  '内蒙古': '内蒙古自治区', '辽宁': '辽宁省', '吉林': '吉林省', '黑龙江': '黑龙江省',
  '上海': '上海市', '江苏': '江苏省', '浙江': '浙江省', '安徽': '安徽省',
  '福建': '福建省', '江西': '江西省', '山东': '山东省', '河南': '河南省',
  '湖北': '湖北省', '湖南': '湖南省', '广东': '广东省', '广西': '广西壮族自治区',
  '海南': '海南省', '重庆': '重庆市', '四川': '四川省', '贵州': '贵州省',
  '云南': '云南省', '西藏': '西藏自治区', '陕西': '陕西省', '甘肃': '甘肃省',
  '青海': '青海省', '宁夏': '宁夏回族自治区', '新疆': '新疆维吾尔自治区',
  '台湾': '台湾省', '香港': '香港特别行政区', '澳门': '澳门特别行政区'
}

// 获取地图JSON
const fetchGeoJson = async (code = '100000') => {
  try {
    const url = `${GEOJSON_BASE}/${code}_full.json`
    const res = await fetch(url)
    return await res.json()
  } catch (e) {
    console.error('获取地图数据失败', e)
    return null
  }
}

// 匹配省份全名
const getFullProvinceName = (name) => {
  if (provinceCodeMap[name]) return name
  if (provinceNameMap[name]) return provinceNameMap[name]
  // 模糊匹配
  for (const [short, full] of Object.entries(provinceNameMap)) {
    if (name.includes(short) || short.includes(name)) return full
  }
  return name
}

// 渲染全国地图
const renderChinaMap = async () => {
  const geoJson = await fetchGeoJson('100000')
  if (!geoJson) return

  echarts.registerMap('china', geoJson)

  // 准备数据 - 按多天聚合同一省份
  const provAggMap = {}
  provData.value.forEach(d => {
    const key = d.provinceName
    if (!provAggMap[key]) {
      provAggMap[key] = { ...d, orderTotalAmount: 0, orderCount: 0, orderUserCount: 0 }
    }
    provAggMap[key].orderTotalAmount += Number(d.orderTotalAmount || 0)
    provAggMap[key].orderCount += Number(d.orderCount || 0)
    provAggMap[key].orderUserCount += Number(d.orderUserCount || 0)
  })
  const aggList = Object.values(provAggMap)

  // 匹配 geoJson 中的省份名称
  const geoNames = geoJson.features.map(f => f.properties.name)
  const finalData = geoNames.map(gName => {
    // 用前两个字匹配（如"北京"匹配"北京市"）
    const match = aggList.find(d => {
      const shortGeo = gName.substring(0, 2)
      const shortDb = d.provinceName?.substring(0, 2)
      return shortGeo === shortDb
    })
    return {
      name: gName,
      value: match ? match.orderTotalAmount : 0,
      raw: match || null
    }
  })

  mapChart.clear()
  mapChart.setOption({
    tooltip: {
      trigger: 'item',
      backgroundColor: 'rgba(13,18,52,0.95)',
      borderColor: 'rgba(65,120,255,0.4)',
      textStyle: { color: '#e8eaf6' },
      formatter: (p) => {
        const d = p.data?.raw
        if (!d) return `${p.name}<br/>暂无数据`
        return `<strong>${p.name}</strong><br/>GMV: ¥${Number(d.orderTotalAmount || 0).toLocaleString()}<br/>订单数: ${Number(d.orderCount || 0).toLocaleString()}<br/>下单人数: ${Number(d.orderUserCount || 0).toLocaleString()}`
      }
    },
    visualMap: {
      min: 0,
      max: Math.max(...finalData.map(d => d.value), 1),
      left: 20, bottom: 20,
      text: ['高', '低'],
      textStyle: { color: 'rgba(232,234,246,0.7)' },
      inRange: { color: ['#0d1234', '#1a3a6b', '#2563a8', '#00b4d8', '#00e5ff'] },
      calculable: true
    },
    geo: {
      map: 'china',
      roam: true,
      zoom: 1.2,
      scaleLimit: { min: 0.8, max: 6 },
      label: { show: true, color: 'rgba(232,234,246,0.6)', fontSize: 10 },
      itemStyle: { areaColor: '#131836', borderColor: 'rgba(65,120,255,0.4)', borderWidth: 1 },
      emphasis: {
        label: { color: '#fff', fontSize: 12 },
        itemStyle: { areaColor: 'rgba(65,120,255,0.4)', borderColor: '#00e5ff', borderWidth: 2 }
      }
    },
    series: [{
      type: 'map',
      map: 'china',
      geoIndex: 0,
      data: finalData
    }]
  })

  // 点击省份跳转省份看板
  mapChart.off('click')
  mapChart.on('click', (params) => {
    if (params.name) {
      router.push(`/map/province/${encodeURIComponent(params.name)}`)
    }
  })
}

// 下钻到省级
const drillDown = async (provinceName) => {
  const code = provinceCodeMap[provinceName]
  if (!code) {
    console.warn('未找到省份编码:', provinceName)
    return
  }

  const geoJson = await fetchGeoJson(code)
  if (!geoJson) return

  currentProvince.value = provinceName
  const mapName = `province_${code}`
  echarts.registerMap(mapName, geoJson)

  // 获取该省的聚合数据
  const provInfo = provData.value.filter(d => {
    const shortGeo = provinceName.substring(0, 2)
    const shortDb = d.provinceName?.substring(0, 2)
    return shortGeo === shortDb
  })
  const aggInfo = {
    provinceName: provinceName,
    orderTotalAmount: provInfo.reduce((s, d) => s + Number(d.orderTotalAmount || 0), 0),
    orderCount: provInfo.reduce((s, d) => s + Number(d.orderCount || 0), 0),
    orderUserCount: provInfo.reduce((s, d) => s + Number(d.orderUserCount || 0), 0),
    regionName: provInfo[0]?.regionName || '-'
  }

  // 城市级别数据库无明细，地图仅展示区域轮廓，不填充数据
  const cityNames = geoJson.features.map(f => f.properties.name)
  const cityData = cityNames.map(name => ({ name, value: 0 }))

  mapChart.clear()
  mapChart.setOption({
    tooltip: {
      trigger: 'item',
      backgroundColor: 'rgba(13,18,52,0.95)',
      borderColor: 'rgba(65,120,255,0.4)',
      textStyle: { color: '#e8eaf6' },
      formatter: (p) => `<strong>${p.name}</strong><br/>暂无城市级明细数据`
    },
    visualMap: {
      min: 0,
      max: Math.max(...cityData.map(d => d.value), 1),
      left: 20, bottom: 20,
      text: ['高', '低'],
      textStyle: { color: 'rgba(232,234,246,0.7)' },
      inRange: { color: ['#0d1234', '#1a3a6b', '#2563a8', '#00b4d8', '#00e5ff'] },
      calculable: true
    },
    geo: {
      map: mapName,
      roam: true,
      zoom: 1.1,
      scaleLimit: { min: 0.8, max: 6 },
      label: { show: true, color: 'rgba(232,234,246,0.7)', fontSize: 10 },
      itemStyle: { areaColor: '#131836', borderColor: 'rgba(65,120,255,0.4)', borderWidth: 1 },
      emphasis: {
        label: { color: '#fff', fontSize: 12 },
        itemStyle: { areaColor: 'rgba(65,120,255,0.4)', borderColor: '#00e5ff', borderWidth: 2 }
      }
    },
    series: [{
      type: 'map',
      map: mapName,
      geoIndex: 0,
      data: cityData
    }]
  })

  // 更新右侧KPI
  updateKpis(aggInfo)
  // 下钻后显示省份汇总信息，不显示城市排行
  rankChart.clear()
}

// 返回全国
const backToChina = () => {
  currentProvince.value = ''
  renderChinaMap()
  updateGlobalKpis()
  updateGlobalRank()
  updateRegionPie()
}

// 更新KPI
const updateGlobalKpis = () => {
  const totalGmv = provData.value.reduce((s, d) => s + Number(d.orderTotalAmount || 0), 0)
  const totalOrders = provData.value.reduce((s, d) => s + Number(d.orderCount || 0), 0)
  const totalUsers = provData.value.reduce((s, d) => s + Number(d.orderUserCount || 0), 0)
  const provCount = new Set(provData.value.map(d => d.provinceName)).size

  regionKpis.value = [
    { label: 'GMV', value: `¥${totalGmv.toLocaleString()}` },
    { label: '订单数', value: totalOrders.toLocaleString() },
    { label: '下单人数', value: totalUsers.toLocaleString() },
    { label: '省份数', value: `${provCount}` }
  ]
}

const updateKpis = (provInfo) => {
  if (!provInfo) return
  regionKpis.value = [
    { label: 'GMV', value: `¥${Number(provInfo.orderTotalAmount || 0).toLocaleString()}` },
    { label: '订单数', value: `${provInfo.orderCount || 0}` },
    { label: '下单人数', value: `${provInfo.orderUserCount || 0}` },
    { label: '大区', value: provInfo.regionName || '-' }
  ]
}

// 全国省份排行
const updateGlobalRank = () => {
  // 先按省份聚合
  const aggMap = {}
  provData.value.forEach(d => {
    const key = d.provinceName
    if (!aggMap[key]) aggMap[key] = { provinceName: key, orderTotalAmount: 0 }
    aggMap[key].orderTotalAmount += Number(d.orderTotalAmount || 0)
  })
  const sorted = Object.values(aggMap).sort((a, b) => b.orderTotalAmount - a.orderTotalAmount).slice(0, 10)
  rankChart.setOption({
    tooltip: { backgroundColor: 'rgba(13,18,52,0.9)', borderColor: 'rgba(65,120,255,0.3)', textStyle: { color: '#e8eaf6' } },
    grid: { top: 5, right: 40, bottom: 5, left: 70 },
    xAxis: { type: 'value', show: false },
    yAxis: { type: 'category', data: sorted.map(d => d.provinceName).reverse(), axisLabel: { color: 'rgba(232,234,246,0.8)', fontSize: 11 }, axisLine: { show: false }, axisTick: { show: false } },
    series: [{
      type: 'bar', data: sorted.map(d => d.orderTotalAmount).reverse(),
      itemStyle: { color: new echarts.graphic.LinearGradient(0, 0, 1, 0, [{ offset: 0, color: 'rgba(0,229,255,0.2)' }, { offset: 1, color: '#00e5ff' }]), borderRadius: [0, 4, 4, 0] },
      barWidth: 14,
      label: { show: true, position: 'right', color: 'rgba(232,234,246,0.6)', fontSize: 10, formatter: p => '¥' + (p.value / 10000).toFixed(1) + '万' }
    }]
  })
}

// 下钻后城市排行
const updateRankChart = (cityData) => {
  const sorted = [...cityData].sort((a, b) => b.value - a.value).slice(0, 10)
  rankChart.setOption({
    tooltip: { backgroundColor: 'rgba(13,18,52,0.9)', borderColor: 'rgba(65,120,255,0.3)', textStyle: { color: '#e8eaf6' } },
    grid: { top: 5, right: 40, bottom: 5, left: 70 },
    xAxis: { type: 'value', show: false },
    yAxis: { type: 'category', data: sorted.map(d => d.name).reverse(), axisLabel: { color: 'rgba(232,234,246,0.8)', fontSize: 11 }, axisLine: { show: false }, axisTick: { show: false } },
    series: [{
      type: 'bar', data: sorted.map(d => d.value).reverse(),
      itemStyle: { color: new echarts.graphic.LinearGradient(0, 0, 1, 0, [{ offset: 0, color: 'rgba(102,126,234,0.2)' }, { offset: 1, color: '#667eea' }]), borderRadius: [0, 4, 4, 0] },
      barWidth: 14,
      label: { show: true, position: 'right', color: 'rgba(232,234,246,0.6)', fontSize: 10, formatter: p => '¥' + (p.value / 10000).toFixed(1) + '万' }
    }]
  })
}

// 大区饼图
const updateRegionPie = () => {
  const regionMap = {}
  provData.value.forEach(d => {
    const r = d.regionName || '未知'
    if (!regionMap[r]) regionMap[r] = 0
    regionMap[r] += Number(d.orderTotalAmount || 0)
  })
  const pieData = Object.entries(regionMap).map(([name, value]) => ({ name, value })).sort((a, b) => b.value - a.value)

  regionPieChart.setOption({
    tooltip: { backgroundColor: 'rgba(13,18,52,0.9)', borderColor: 'rgba(65,120,255,0.3)', textStyle: { color: '#e8eaf6' } },
    series: [{
      type: 'pie', radius: ['40%', '70%'], center: ['50%', '55%'],
      data: pieData,
      label: { color: 'rgba(232,234,246,0.8)', fontSize: 11, formatter: '{b} {d}%' },
      itemStyle: { borderColor: '#131836', borderWidth: 2 },
      emphasis: { itemStyle: { shadowBlur: 15, shadowColor: 'rgba(0,229,255,0.3)' } }
    }]
  })
}

// 加载数据
const fetchData = async () => {
  if (!props.dateRange || props.dateRange.length < 2) return
  const [s, e] = props.dateRange

  try {
    const res = await getTradeByProvince(s, e)
    provData.value = res.data.data || []

    await nextTick()
    renderChinaMap()
    updateGlobalKpis()
    updateGlobalRank()
    updateRegionPie()
  } catch (err) {
    console.error('加载地图数据失败', err)
  }
}

onMounted(async () => {
  await nextTick()
  mapChart = echarts.init(mapChartRef.value)
  rankChart = echarts.init(rankChartRef.value)
  regionPieChart = echarts.init(regionPieRef.value)
  fetchData()
  window.addEventListener('resize', () => {
    mapChart?.resize()
    rankChart?.resize()
    regionPieChart?.resize()
  })
})

watch(() => props.dateRange, fetchData, { deep: true })
</script>

<style lang="scss" scoped>
.map-control-bar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 12px 20px;
  background: rgba(19, 24, 54, 0.8);
  border: 1px solid rgba(65, 120, 255, 0.15);
  border-radius: 12px;
}

.breadcrumb {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 15px;

  .crumb {
    color: rgba(232, 234, 246, 0.6);
    &.clickable {
      cursor: pointer;
      &:hover { color: #00e5ff; }
    }
    &.active {
      color: #00e5ff;
      font-weight: 600;
    }
  }
  .crumb-sep { color: rgba(232, 234, 246, 0.3); }
}

.map-legend {
  display: flex;
  gap: 16px;
  .legend-item {
    display: flex;
    align-items: center;
    gap: 6px;
    font-size: 12px;
    color: rgba(232, 234, 246, 0.6);
    .dot {
      width: 8px;
      height: 8px;
      border-radius: 50%;
      display: inline-block;
    }
  }
}

.map-main-row {
  display: grid;
  grid-template-columns: 1fr 340px;
  gap: 20px;
  flex: 1;
  min-height: 0;
}

.map-card {
  position: relative;
  min-height: 520px;

  .map-tip {
    position: absolute;
    bottom: 16px;
    left: 50%;
    transform: translateX(-50%);
    font-size: 12px;
    color: rgba(232, 234, 246, 0.5);
    background: rgba(13, 18, 52, 0.8);
    padding: 6px 16px;
    border-radius: 20px;
    border: 1px solid rgba(65, 120, 255, 0.2);
  }
}

.map-side-panel {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.mini-card {
  padding: 16px !important;
}

.kpi-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 12px;
  margin-top: 12px;
}

.kpi-mini {
  text-align: center;
  padding: 10px;
  background: rgba(65, 120, 255, 0.05);
  border-radius: 10px;
  border: 1px solid rgba(65, 120, 255, 0.1);

  .kpi-mini-value {
    font-size: 16px;
    font-weight: 700;
    background: linear-gradient(135deg, #fff, #64b5f6);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
    background-clip: text;
  }
  .kpi-mini-label {
    font-size: 11px;
    color: rgba(232, 234, 246, 0.5);
    margin-top: 4px;
  }
}
</style>
