<template>
  <div class="layout">
    <!-- 侧边栏 -->
    <aside class="sidebar">
      <div class="logo">
        <div class="logo-icon">
          <el-icon :size="28"><DataAnalysis /></el-icon>
        </div>
        <span class="logo-text">数据看板</span>
      </div>
      <nav class="nav-menu">
        <router-link
          v-for="item in menuItems"
          :key="item.path"
          :to="item.path"
          class="nav-item"
          :class="{ active: $route.path === item.path }"
        >
          <el-icon :size="20"><component :is="item.icon" /></el-icon>
          <span>{{ item.title }}</span>
        </router-link>
      </nav>
      <div class="sidebar-footer">
        <div class="status-dot"></div>
        <span>数据已同步</span>
      </div>
    </aside>

    <!-- 主内容 -->
    <main class="main-content">
      <!-- 顶部栏 -->
      <header class="header">
        <h1 class="page-title">{{ currentTitle }}</h1>
        <div class="header-right">
          <el-date-picker
            v-model="dateRange"
            type="daterange"
            range-separator="至"
            start-placeholder="开始日期"
            end-placeholder="结束日期"
            format="YYYY-MM-DD"
            value-format="YYYY-MM-DD"
            :shortcuts="dateShortcuts"
            @change="onDateChange"
            style="width: 280px"
          />
        </div>
      </header>
      <!-- 页面内容 -->
      <div class="page-wrapper">
        <router-view :date-range="dateRange" />
      </div>
    </main>
  </div>
</template>

<script setup>
import { ref, computed } from 'vue'
import { useRoute } from 'vue-router'
import { DataAnalysis } from '@element-plus/icons-vue'

const route = useRoute()

const menuItems = [
  { path: '/trade', title: '交易总览', icon: 'TrendCharts' },
  { path: '/product', title: '商品分析', icon: 'ShoppingBag' },
  { path: '/user', title: '用户洞察', icon: 'User' },
  { path: '/traffic', title: '流量监控', icon: 'Monitor' },
  { path: '/map', title: '地理分布', icon: 'MapLocation' },
  { path: '/profile', title: '用户画像', icon: 'Avatar' }
]

const currentTitle = computed(() => {
  const item = menuItems.find(m => m.path === route.path)
  if (item) return item.title
  if (route.path.startsWith('/map/province/')) return '省份看板'
  if (route.path.startsWith('/profile/')) return '用户画像详情'
  return '数据看板'
})

const dateRange = ref(['2026-04-20', '2026-04-26'])

const dateShortcuts = [
  { text: '最近7天', value: () => { const e = new Date(); const s = new Date(); s.setDate(s.getDate()-7); return [s, e] }},
  { text: '最近30天', value: () => { const e = new Date(); const s = new Date(); s.setDate(s.getDate()-30); return [s, e] }},
]

const onDateChange = (val) => {
  if (!val) {
    dateRange.value = ['2026-04-20', '2026-04-26']
  }
}
</script>

<style lang="scss" scoped>
.layout {
  display: flex;
  height: 100vh;
  background: #0a0e27;
}

.sidebar {
  width: 220px;
  background: linear-gradient(180deg, #0d1234 0%, #131836 100%);
  border-right: 1px solid rgba(65, 120, 255, 0.15);
  display: flex;
  flex-direction: column;
  padding: 20px 0;
}

.logo {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 0 24px;
  margin-bottom: 40px;

  .logo-icon {
    width: 42px;
    height: 42px;
    border-radius: 12px;
    background: linear-gradient(135deg, #4178ff, #00e5ff);
    display: flex;
    align-items: center;
    justify-content: center;
    color: #fff;
  }

  .logo-text {
    font-size: 18px;
    font-weight: 700;
    background: linear-gradient(135deg, #fff, #64b5f6);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
  }
}

.nav-menu {
  flex: 1;
  display: flex;
  flex-direction: column;
  gap: 4px;
  padding: 0 12px;
}

.nav-item {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 14px 16px;
  border-radius: 12px;
  color: rgba(232, 234, 246, 0.6);
  text-decoration: none;
  transition: all 0.3s;
  font-size: 14px;

  &:hover {
    background: rgba(65, 120, 255, 0.1);
    color: #e8eaf6;
  }

  &.active {
    background: linear-gradient(135deg, rgba(65, 120, 255, 0.2), rgba(0, 229, 255, 0.1));
    color: #00e5ff;
    box-shadow: 0 0 20px rgba(0, 229, 255, 0.1);
  }
}

.sidebar-footer {
  padding: 16px 24px;
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 12px;
  color: rgba(232, 234, 246, 0.5);

  .status-dot {
    width: 8px;
    height: 8px;
    border-radius: 50%;
    background: #00e676;
    box-shadow: 0 0 8px rgba(0, 230, 118, 0.5);
  }
}

.main-content {
  flex: 1;
  display: flex;
  flex-direction: column;
  overflow: hidden;
}

.header {
  height: 64px;
  padding: 0 24px;
  display: flex;
  align-items: center;
  justify-content: space-between;
  border-bottom: 1px solid rgba(65, 120, 255, 0.1);
  background: rgba(13, 18, 52, 0.8);
  backdrop-filter: blur(10px);

  .page-title {
    font-size: 20px;
    font-weight: 600;
    background: linear-gradient(135deg, #e8eaf6, #64b5f6);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
  }
}

.page-wrapper {
  flex: 1;
  overflow: hidden;
}
</style>
