import { useQuery } from '@tanstack/react-query'
import { Users, Package, DollarSign, TrendingUp } from 'lucide-react'
import StatsCard from '../../components/shared/StatsCard'
import WeatherWidget from '../../components/shared/WeatherWidget'
import Card from '../../components/ui/Card'
import { clientesService } from '../../services/clientes.service'
import { productosService } from '../../services/productos.service'
import { formatCurrency } from '../../lib/utils'
import Spinner from '../../components/ui/Spinner'

export default function Dashboard() {
  const { data: clientes, isLoading: loadingClientes } = useQuery({
    queryKey: ['clientes'],
    queryFn: clientesService.getAll,
  })

  const { data: productos, isLoading: loadingProductos } = useQuery({
    queryKey: ['productos'],
    queryFn: productosService.getAll,
  })

  if (loadingClientes || loadingProductos) {
    return (
      <div className="flex justify-center items-center h-64">
        <Spinner size="lg" />
      </div>
    )
  }

  const totalClientes = clientes?.length || 0
  const totalProductos = productos?.length || 0
  const stockTotal = productos?.reduce((sum, p) => sum + p.stock, 0) || 0
  const valorStock = productos?.reduce((sum, p) => sum + (p.valorCosto * p.stock), 0) || 0
  const valorVentaStock = productos?.reduce((sum, p) => sum + (p.valorVenta * p.stock), 0) || 0

  return (
    <div className="space-y-6">
      <h1 className="text-3xl font-bold">Dashboard</h1>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
        <StatsCard
          title="Total Clientes"
          value={totalClientes}
          icon={Users}
          color="blue"
        />
        <StatsCard
          title="Total Productos"
          value={totalProductos}
          icon={Package}
          color="green"
        />
        <StatsCard
          title="Stock Total"
          value={stockTotal}
          icon={TrendingUp}
          color="yellow"
          subtitle="unidades"
        />
        <StatsCard
          title="Valor Stock (Costo)"
          value={formatCurrency(valorStock)}
          icon={DollarSign}
          color="primary"
        />
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        <div className="lg:col-span-2">
          <Card title="Valuación de Stock">
            <div className="space-y-4">
              <div className="flex justify-between items-center p-4 bg-blue-50 rounded-lg">
                <span className="font-medium">Valor de Costo Total:</span>
                <span className="text-2xl font-bold text-blue-600">
                  {formatCurrency(valorStock)}
                </span>
              </div>
              <div className="flex justify-between items-center p-4 bg-green-50 rounded-lg">
                <span className="font-medium">Valor de Venta Total:</span>
                <span className="text-2xl font-bold text-green-600">
                  {formatCurrency(valorVentaStock)}
                </span>
              </div>
              <div className="flex justify-between items-center p-4 bg-purple-50 rounded-lg">
                <span className="font-medium">Ganancia Potencial:</span>
                <span className="text-2xl font-bold text-purple-600">
                  {formatCurrency(valorVentaStock - valorStock)}
                </span>
              </div>
            </div>
          </Card>
        </div>

        <WeatherWidget />
      </div>

      <Card title="Productos con Stock Bajo">
        <div className="space-y-2">
          {productos
            ?.filter(p => p.stock < 10)
            .slice(0, 5)
            .map(producto => (
              <div
                key={producto.idProducto}
                className="flex justify-between items-center p-3 bg-red-50 rounded-lg"
              >
                <div>
                  <p className="font-medium">{producto.nombre}</p>
                  <p className="text-sm text-gray-600">SKU: {producto.sku}</p>
                </div>
                <span className="text-red-600 font-bold">
                  Stock: {producto.stock}
                </span>
              </div>
            )) || <p className="text-gray-500">No hay productos con stock bajo</p>}
        </div>
      </Card>
    </div>
  )
}
