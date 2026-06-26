import api from '../lib/api'
import { Ciudad } from '../types'

export const ciudadesService = {
  getAll: async (): Promise<Ciudad[]> => {
    const { data } = await api.get('/ciudades')
    return data
  },

  getById: async (id: number): Promise<Ciudad> => {
    const { data } = await api.get(`/ciudades/${id}`)
    return data
  },

  getByPais: async (idPais: number): Promise<Ciudad[]> => {
    const { data } = await api.get(`/ciudades/pais/${idPais}`)
    return data
  },

  create: async (ciudad: Omit<Ciudad, 'idCiudad'>): Promise<Ciudad> => {
    const { data } = await api.post('/ciudades', ciudad)
    return data
  },

  update: async (id: number, ciudad: Partial<Ciudad>): Promise<Ciudad> => {
    const { data } = await api.put(`/ciudades/${id}`, ciudad)
    return data
  },

  delete: async (id: number): Promise<void> => {
    await api.delete(`/ciudades/${id}`)
  },
}
