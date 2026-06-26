import api from '../lib/api'
import { Clase } from '../types'

export const clasesService = {
  getAll: async (): Promise<Clase[]> => {
    const { data } = await api.get('/clases')
    return data
  },

  getById: async (id: number): Promise<Clase> => {
    const { data } = await api.get(`/clases/${id}`)
    return data
  },

  create: async (clase: Omit<Clase, 'idTipo'>): Promise<Clase> => {
    const { data } = await api.post('/clases', clase)
    return data
  },

  update: async (id: number, clase: Partial<Clase>): Promise<Clase> => {
    const { data } = await api.put(`/clases/${id}`, clase)
    return data
  },

  delete: async (id: number): Promise<void> => {
    await api.delete(`/clases/${id}`)
  },
}
