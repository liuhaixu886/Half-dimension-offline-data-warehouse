import axios from 'axios'

const api = axios.create({
  baseURL: '/api',
  timeout: 15000
})

export const getTradeStats = (startDate, endDate) =>
  api.get('/trade/stats', { params: { startDate, endDate } })

export const getTradeByProvince = (startDate, endDate) =>
  api.get('/trade/province', { params: { startDate, endDate } })

export const getProductByTm = (startDate, endDate) =>
  api.get('/product/trademark', { params: { startDate, endDate } })

export const getProductByCate = (startDate, endDate) =>
  api.get('/product/category', { params: { startDate, endDate } })

export const getSkuTop = (startDate, endDate) =>
  api.get('/product/sku-top', { params: { startDate, endDate } })

export const getUserStats = (startDate, endDate) =>
  api.get('/user/stats', { params: { startDate, endDate } })

export const getUserConvert = (startDate, endDate) =>
  api.get('/user/convert', { params: { startDate, endDate } })

export const getTrafficByChannel = (startDate, endDate) =>
  api.get('/traffic/channel', { params: { startDate, endDate } })

export default api
