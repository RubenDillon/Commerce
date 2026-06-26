import { Cliente, Producto } from './entities.types'

export interface CartItem {
  producto: Producto
  cantidad: number
  precioVenta: number
}

export interface CartState {
  cliente: Cliente | null
  items: CartItem[]
  setCliente: (cliente: Cliente | null) => void
  addItem: (producto: Producto, cantidad: number) => void
  removeItem: (idProducto: number) => void
  updateQuantity: (idProducto: number, cantidad: number) => void
  clearCart: () => void
  getTotal: () => number
}
