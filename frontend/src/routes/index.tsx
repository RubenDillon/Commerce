import { Routes, Route, Navigate } from 'react-router-dom'
import Dashboard from '../pages/Dashboard/Dashboard'
import PaisesList from '../pages/Paises/PaisesList'
import CiudadesList from '../pages/Ciudades/CiudadesList'
import ClientesList from '../pages/Clientes/ClientesList'
import ClasesList from '../pages/Clases/ClasesList'
import ProductosList from '../pages/Productos/ProductosList'
import Cart from '../pages/Cart/Cart'

export default function AppRoutes() {
  return (
    <Routes>
      <Route path="/" element={<Navigate to="/dashboard" replace />} />
      <Route path="/dashboard" element={<Dashboard />} />
      <Route path="/paises" element={<PaisesList />} />
      <Route path="/ciudades" element={<CiudadesList />} />
      <Route path="/clientes" element={<ClientesList />} />
      <Route path="/clases" element={<ClasesList />} />
      <Route path="/productos" element={<ProductosList />} />
      <Route path="/carrito" element={<Cart />} />
      <Route path="*" element={<Navigate to="/dashboard" replace />} />
    </Routes>
  )
}
