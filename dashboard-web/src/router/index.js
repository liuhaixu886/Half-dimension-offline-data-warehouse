import { createRouter, createWebHistory } from 'vue-router'
import Layout from '@/layout/index.vue'

const routes = [
  {
    path: '/',
    component: Layout,
    redirect: '/trade',
    children: [
      {
        path: '/trade',
        name: 'Trade',
        component: () => import('@/views/TradeView.vue'),
        meta: { title: '交易总览', icon: 'TrendCharts' }
      },
      {
        path: '/product',
        name: 'Product',
        component: () => import('@/views/ProductView.vue'),
        meta: { title: '商品分析', icon: 'ShoppingBag' }
      },
      {
        path: '/user',
        name: 'User',
        component: () => import('@/views/UserView.vue'),
        meta: { title: '用户洞察', icon: 'User' }
      },
      {
        path: '/traffic',
        name: 'Traffic',
        component: () => import('@/views/TrafficView.vue'),
        meta: { title: '流量监控', icon: 'Monitor' }
      },
      {
        path: '/map',
        name: 'Map',
        component: () => import('@/views/MapView.vue'),
        meta: { title: '地理分布', icon: 'MapLocation' }
      },
      {
        path: '/map/province/:name',
        name: 'Province',
        component: () => import('@/views/ProvinceView.vue'),
        meta: { title: '省份看板', icon: 'MapLocation', hidden: true }
      },
      {
        path: '/profile',
        name: 'Profile',
        component: () => import('@/views/ProfileView.vue'),
        meta: { title: '用户画像', icon: 'Avatar' }
      },
      {
        path: '/profile/:userId',
        name: 'ProfileDetail',
        component: () => import('@/views/UserProfileDetail.vue'),
        meta: { title: '用户画像详情', icon: 'Avatar', hidden: true }
      }
    ]
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

export default router
