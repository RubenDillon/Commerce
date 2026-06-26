import { Link, useLocation } from 'react-router-dom'
import { Home, Package, Users, Globe, MapPin, Tag, ShoppingCart } from 'lucide-react'

const menuItems = [
  { path: '/dashboard', icon: Home, label: 'Dashboard' },
  { path: '/productos', icon: Package, label: 'Productos' },
  { path: '/clientes', icon: Users, label: 'Clientes' },
  { path: '/paises', icon: Globe, label: 'Países' },
  { path: '/ciudades', icon: MapPin, label: 'Ciudades' },
  { path: '/clases', icon: Tag, label: 'Categorías' },
  { path: '/carrito', icon: ShoppingCart, label: 'Carrito' },
]

export default function Sidebar() {
  const location = useLocation()

  return (
    <aside className="w-64 bg-white shadow-lg h-screen sticky top-0">
      <div className="p-4">
        <h2 className="text-xl font-bold text-primary-600 mb-6">Menú</h2>
        <nav className="space-y-2">
          {menuItems.map((item) => {
            const Icon = item.icon
            const isActive = location.pathname === item.path
            
            return (
              <Link
                key={item.path}
                to={item.path}
                className={`flex items-center space-x-3 px-4 py-3 rounded-lg transition-colors ${
                  isActive
                    ? 'bg-primary-600 text-white'
                    : 'text-gray-700 hover:bg-gray-100'
                }`}
              >
                <Icon size={20} />
                <span>{item.label}</span>
              </Link>
            )
          })}
        </nav>
      </div>
    </aside>
  )
}
