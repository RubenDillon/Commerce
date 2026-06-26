export interface Pais {
  idPais: number
  nombre: string
}

export interface Ciudad {
  idCiudad: number
  idPais: number
  ciudad: string
  pais?: Pais
}

export interface Cliente {
  idCliente: number
  nombre: string
  direccion: string
  idCiudad: number
  idPais: number
  telefono: string
  correoElectronico: string
  ciudad?: Ciudad
  pais?: Pais
}

export interface Clase {
  idTipo: number
  nombre: string
}

export interface Producto {
  idProducto: number
  nombre: string
  sku: number
  idTipo: number
  stock: number
  foto: string
  valorCosto: number
  valorVenta: number
  clase?: Clase
}

export interface Orden {
  idOrden: number
  idCliente: number
  fecha: string
  cliente?: Cliente
  items?: Item[]
}

export interface Item {
  idOrden: number
  idProducto: number
  cantidad: number
  precioVenta: number
  producto?: Producto
}
