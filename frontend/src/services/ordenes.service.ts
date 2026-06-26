import api from '../lib/api'
import { Orden } from '../types'

interface CreateOrdenRequest {
  idCliente: number
  items: {
    idProducto: number
    cantidad: number
  }[]
}

export const ordenesService = {
  getAll: async (): Promise<Orden[]> => {
    const { data } = await api.get('/ordenes')
    return data
  },

  getById: async (id: number): Promise<Orden> => {
    const { data } = await api.get(`/ordenes/${id}`)
    return data
  },

  create: async (orden: CreateOrdenRequest): Promise<Orden> => {
    const { data } = await api.post('/ordenes', orden)
    return data
  },
}
