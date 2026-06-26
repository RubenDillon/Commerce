import api from '../lib/api'
import { Cliente } from '../types'

export const clientesService = {
  getAll: async (): Promise<Cliente[]> => {
    const { data } = await api.get('/clientes')
    return data
  },

  getById: async (id: number): Promise<Cliente> => {
    const { data } = await api.get(`/clientes/${id}`)
    return data
  },

  create: async (cliente: Omit<Cliente, 'idCliente'>): Promise<Cliente> => {
    const { data } = await api.post('/clientes', cliente)
    return data
  },

  update: async (id: number, cliente: Partial<Cliente>): Promise<Cliente> => {
    const { data } = await api.put(`/clientes/${id}`, cliente)
    return data
  },

  delete: async (id: number): Promise<void> => {
    await api.delete(`/clientes/${id}`)
  },
}
