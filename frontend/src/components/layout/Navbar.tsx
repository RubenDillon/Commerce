import { Link } from 'react-router-dom'
import { ShoppingCart, Home, Package, Users, MapPin, Globe, Tag } from 'lucide-react'
import { useCartStore } from '../../store/cartStore'

export default function Navbar() {
  const items = useCartStore((state) => state.items)
  const itemCount = items.reduce((sum, item) => sum + item.cantidad, 0)

  return (
    <nav className="bg-primary-600 text-white shadow-lg">
      <div className="container mx-auto px-4">
        <div className="flex items-center justify-between h-16">
          <Link to="/" className="text-2xl font-bold">
            E-Commerce
          </Link>
          
          <div className="flex items-center space-x-6">
            <Link to="/dashboard" className="flex items-center space-x-2 hover:text-primary-200 transition-colors">
              <Home size={20} />
              <span>Dashboard</span>
            </Link>
            
            <Link to="/productos" className="flex items-center space-x-2 hover:text-primary-200 transition-colors">
              <Package size={20} />
              <span>Productos</span>
            </Link>
            
            <Link to="/clientes" className="flex items-center space-x-2 hover:text-primary-200 transition-colors">
              <Users size={20} />
              <span>Clientes</span>
            </Link>
            
            <div className="relative group">
              <button className="flex items-center space-x-2 hover:text-primary-200 transition-colors">
                <Globe size={20} />
                <span>Ubicaciones</span>
              </button>
              <div className="absolute right-0 mt-2 w-48 bg-white rounded-lg shadow-lg py-2 hidden group-hover:block">
                <Link to="/paises" className="block px-4 py-2 text-gray-800 hover:bg-gray-100">
                  <div className="flex items-center space-x-2">
                    <Globe size={16} />
                    <span>Países</span>
                  </div>
                </Link>
                <Link to="/ciudades" className="block px-4 py-2 text-gray-800 hover:bg-gray-100">
                  <div className="flex items-center space-x-2">
                    <MapPin size={16} />
                    <span>Ciudades</span>
                  </div>
                </Link>
              </div>
            </div>
            
            <Link to="/clases" className="flex items-center space-x-2 hover:text-primary-200 transition-colors">
              <Tag size={20} />
              <span>Categorías</span>
            </Link>
            
            <Link to="/carrito" className="flex items-center space-x-2 hover:text-primary-200 transition-colors relative">
              <ShoppingCart size={20} />
              <span>Carrito</span>
              {itemCount > 0 && (
                <span className="absolute -top-2 -right-2 bg-red-500 text-white text-xs rounded-full w-5 h-5 flex items-center justify-center">
                  {itemCount}
                </span>
              )}
            </Link>
          </div>
        </div>
      </div>
    </nav>
  )
}
