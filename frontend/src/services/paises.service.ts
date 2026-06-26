import api from '../lib/api'
import { Pais } from '../types'

export const paisesService = {
  getAll: async (): Promise<Pais[]> => {
    const { data } = await api.get('/paises')
    return data
  },

  getById: async (id: number): Promise<Pais> => {
    const { data } = await api.get(`/paises/${id}`)
    return data
  },

  create: async (pais: Omit<Pais, 'idPais'>): Promise<Pais> => {
    const { data } = await api.post('/paises', pais)
    return data
  },

  update: async (id: number, pais: Partial<Pais>): Promise<Pais> => {
    const { data } = await api.put(`/paises/${id}`, pais)
    return data
  },

  delete: async (id: number): Promise<void> => {
    await api.delete(`/paises/${id}`)
  },
}
