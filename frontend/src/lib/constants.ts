export const API_BASE_URL = 'http://10.241.128.140:8080/api'

export const ROUTES = {
  HOME: '/',
  DASHBOARD: '/dashboard',
  PAISES: '/paises',
  CIUDADES: '/ciudades',
  CLIENTES: '/clientes',
  CLASES: '/clases',
  PRODUCTOS: '/productos',
  CART: '/carrito',
} as const

export const QUERY_KEYS = {
  PAISES: 'paises',
  CIUDADES: 'ciudades',
  CLIENTES: 'clientes',
  CLASES: 'clases',
  PRODUCTOS: 'productos',
  ORDENES: 'ordenes',
} as const
