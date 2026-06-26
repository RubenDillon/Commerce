import { create } from 'zustand'
import { CartState, CartItem } from '../types'

export const useCartStore = create<CartState>((set, get) => ({
  cliente: null,
  items: [],

  setCliente: (cliente) => set({ cliente }),

  addItem: (producto, cantidad) => {
    const items = get().items
    const existingItem = items.find(item => item.producto.idProducto === producto.idProducto)

    if (existingItem) {
      set({
        items: items.map(item =>
          item.producto.idProducto === producto.idProducto
            ? { ...item, cantidad: item.cantidad + cantidad }
            : item
        ),
      })
    } else {
      set({
        items: [...items, { producto, cantidad, precioVenta: producto.valorVenta }],
      })
    }
  },

  removeItem: (idProducto) => {
    set({
      items: get().items.filter(item => item.producto.idProducto !== idProducto),
    })
  },

  updateQuantity: (idProducto, cantidad) => {
    if (cantidad <= 0) {
      get().removeItem(idProducto)
    } else {
      set({
        items: get().items.map(item =>
          item.producto.idProducto === idProducto
            ? { ...item, cantidad }
            : item
        ),
      })
    }
  },

  clearCart: () => set({ cliente: null, items: [] }),

  getTotal: () => {
    return get().items.reduce((total, item) => total + (item.precioVenta * item.cantidad), 0)
  },
}))
