import api from '../lib/api'
import { Producto } from '../types'

export const productosService = {
  getAll: async (): Promise<Producto[]> => {
    const { data } = await api.get('/productos')
    return data
  },

  getById: async (id: number): Promise<Producto> => {
    const { data } = await api.get(`/productos/${id}`)
    return data
  },

  getByClase: async (idTipo: number): Promise<Producto[]> => {
    const { data } = await api.get(`/productos/clase/${idTipo}`)
    return data
  },

  create: async (producto: Omit<Producto, 'idProducto'>): Promise<Producto> => {
    const { data } = await api.post('/productos', producto)
    return data
  },

  update: async (id: number, producto: Partial<Producto>): Promise<Producto> => {
    const { data } = await api.put(`/productos/${id}`, producto)
    return data
  },

  delete: async (id: number): Promise<void> => {
    await api.delete(`/productos/${id}`)
  },
}
