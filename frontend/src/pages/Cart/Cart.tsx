import { useState } from 'react'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { ShoppingCart, Trash2, Plus, Minus, Check } from 'lucide-react'
import { useNavigate } from 'react-router-dom'
import Button from '../../components/ui/Button'
import Card from '../../components/ui/Card'
import Select from '../../components/ui/Select'
import Modal from '../../components/ui/Modal'
import { useCartStore } from '../../store/cartStore'
import { clientesService } from '../../services/clientes.service'
import { productosService } from '../../services/productos.service'
import { ordenesService } from '../../services/ordenes.service'
import { formatCurrency } from '../../lib/utils'
import Spinner from '../../components/ui/Spinner'

export default function Cart() {
  const navigate = useNavigate()
  const queryClient = useQueryClient()
  const [isClientModalOpen, setIsClientModalOpen] = useState(false)
  const [isProductModalOpen, setIsProductModalOpen] = useState(false)
  const [selectedClientId, setSelectedClientId] = useState('')
  const [selectedProductId, setSelectedProductId] = useState('')
  const [quantity, setQuantity] = useState(1)

  const { cliente, items, setCliente, addItem, removeItem, updateQuantity, clearCart, getTotal } = useCartStore()

  const { data: clientes } = useQuery({
    queryKey: ['clientes'],
    queryFn: clientesService.getAll,
  })

  const { data: productos } = useQuery({
    queryKey: ['productos'],
    queryFn: productosService.getAll,
  })

  const createOrdenMutation = useMutation({
    mutationFn: ordenesService.create,
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['ordenes'] })
      queryClient.invalidateQueries({ queryKey: ['productos'] })
      clearCart()
      alert('¡Orden creada exitosamente!')
      navigate('/dashboard')
    },
  })

  const handleSelectClient = () => {
    const selected = clientes?.find(c => c.idCliente === parseInt(selectedClientId))
    if (selected) {
      setCliente(selected)
      setIsClientModalOpen(false)
    }
  }

  const handleAddProduct = () => {
    const producto = productos?.find(p => p.idProducto === parseInt(selectedProductId))
    if (producto && quantity > 0) {
      if (quantity > producto.stock) {
        alert(`Stock insuficiente. Disponible: ${producto.stock}`)
        return
      }
      addItem(producto, quantity)
      setIsProductModalOpen(false)
      setSelectedProductId('')
      setQuantity(1)
    }
  }

  const handleCheckout = () => {
    if (!cliente) {
      alert('Debe seleccionar un cliente')
      return
    }
    if (items.length === 0) {
      alert('El carrito está vacío')
      return
    }

    const ordenData = {
      idCliente: cliente.idCliente,
      items: items.map(item => ({
        idProducto: item.producto.idProducto,
        cantidad: item.cantidad,
      })),
    }

    if (confirm(`¿Confirmar orden por ${formatCurrency(getTotal())}?`)) {
      createOrdenMutation.mutate(ordenData)
    }
  }

  return (
    <div className="space-y-6">
      <div className="flex justify-between items-center">
        <h1 className="text-3xl font-bold flex items-center">
          <ShoppingCart className="mr-3" />
          Carrito de Compras
        </h1>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        <div className="lg:col-span-2 space-y-6">
          <Card title="Cliente">
            {cliente ? (
              <div className="flex justify-between items-center">
                <div>
                  <p className="font-semibold text-lg">{cliente.nombre}</p>
                  <p className="text-gray-600">{cliente.correoElectronico}</p>
                  <p className="text-gray-600">{cliente.telefono}</p>
                </div>
                <Button onClick={() => setIsClientModalOpen(true)}>
                  Cambiar Cliente
                </Button>
              </div>
            ) : (
              <div className="text-center py-8">
                <p className="text-gray-600 mb-4">No hay cliente seleccionado</p>
                <Button onClick={() => setIsClientModalOpen(true)}>
                  Seleccionar Cliente
                </Button>
              </div>
            )}
          </Card>

          <Card title="Productos">
            {items.length === 0 ? (
              <div className="text-center py-8">
                <p className="text-gray-600 mb-4">El carrito está vacío</p>
                <Button onClick={() => setIsProductModalOpen(true)}>
                  <Plus size={20} className="mr-2" />
                  Agregar Producto
                </Button>
              </div>
            ) : (
              <div className="space-y-4">
                {items.map((item) => (
                  <div
                    key={item.producto.idProducto}
                    className="flex items-center justify-between p-4 bg-gray-50 rounded-lg"
                  >
                    <div className="flex items-center space-x-4">
                      <img
                        src={item.producto.foto}
                        alt={item.producto.nombre}
                        className="w-20 h-20 object-cover rounded"
                      />
                      <div>
                        <p className="font-semibold">{item.producto.nombre}</p>
                        <p className="text-sm text-gray-600">SKU: {item.producto.sku}</p>
                        <p className="text-sm text-gray-600">
                          Stock disponible: {item.producto.stock}
                        </p>
                      </div>
                    </div>
                    <div className="flex items-center space-x-4">
                      <div className="flex items-center space-x-2">
                        <Button
                          size="sm"
                          onClick={() => updateQuantity(item.producto.idProducto, item.cantidad - 1)}
                        >
                          <Minus size={16} />
                        </Button>
                        <span className="w-12 text-center font-semibold">{item.cantidad}</span>
                        <Button
                          size="sm"
                          onClick={() => updateQuantity(item.producto.idProducto, item.cantidad + 1)}
                          disabled={item.cantidad >= item.producto.stock}
                        >
                          <Plus size={16} />
                        </Button>
                      </div>
                      <div className="text-right min-w-[100px]">
                        <p className="font-semibold">{formatCurrency(item.precioVenta)}</p>
                        <p className="text-sm text-gray-600">
                          Subtotal: {formatCurrency(item.precioVenta * item.cantidad)}
                        </p>
                      </div>
                      <Button
                        size="sm"
                        variant="danger"
                        onClick={() => removeItem(item.producto.idProducto)}
                      >
                        <Trash2 size={16} />
                      </Button>
                    </div>
                  </div>
                ))}
                <div className="flex justify-end">
                  <Button onClick={() => setIsProductModalOpen(true)}>
                    <Plus size={20} className="mr-2" />
                    Agregar Más Productos
                  </Button>
                </div>
              </div>
            )}
          </Card>
        </div>

        <div>
          <Card title="Resumen">
            <div className="space-y-4">
              <div className="flex justify-between text-lg">
                <span>Subtotal:</span>
                <span className="font-semibold">{formatCurrency(getTotal())}</span>
              </div>
              <div className="flex justify-between text-2xl font-bold border-t pt-4">
                <span>Total:</span>
                <span className="text-primary-600">{formatCurrency(getTotal())}</span>
              </div>
              <Button
                className="w-full"
                onClick={handleCheckout}
                disabled={!cliente || items.length === 0 || createOrdenMutation.isPending}
              >
                {createOrdenMutation.isPending ? (
                  <Spinner size="sm" />
                ) : (
                  <>
                    <Check size={20} className="mr-2" />
                    Finalizar Compra
                  </>
                )}
              </Button>
              {items.length > 0 && (
                <Button
                  className="w-full"
                  variant="secondary"
                  onClick={clearCart}
                >
                  Vaciar Carrito
                </Button>
              )}
            </div>
          </Card>
        </div>
      </div>

      <Modal
        isOpen={isClientModalOpen}
        onClose={() => setIsClientModalOpen(false)}
        title="Seleccionar Cliente"
      >
        <div className="space-y-4">
          <Select
            label="Cliente"
            value={selectedClientId}
            onChange={(e) => setSelectedClientId(e.target.value)}
            options={clientes?.map(c => ({
              value: c.idCliente,
              label: `${c.nombre} - ${c.correoElectronico}`,
            })) || []}
          />
          <div className="flex justify-end space-x-2">
            <Button variant="secondary" onClick={() => setIsClientModalOpen(false)}>
              Cancelar
            </Button>
            <Button onClick={handleSelectClient}>
              Seleccionar
            </Button>
          </div>
        </div>
      </Modal>

      <Modal
        isOpen={isProductModalOpen}
        onClose={() => setIsProductModalOpen(false)}
        title="Agregar Producto"
        size="lg"
      >
        <div className="space-y-4">
          <Select
            label="Producto"
            value={selectedProductId}
            onChange={(e) => setSelectedProductId(e.target.value)}
            options={productos?.map(p => ({
              value: p.idProducto,
              label: `${p.nombre} - ${formatCurrency(p.valorVenta)} (Stock: ${p.stock})`,
            })) || []}
          />
          {selectedProductId && (
            <>
              <div className="flex items-center space-x-4">
                <label className="font-medium">Cantidad:</label>
                <div className="flex items-center space-x-2">
                  <Button size="sm" onClick={() => setQuantity(Math.max(1, quantity - 1))}>
                    <Minus size={16} />
                  </Button>
                  <span className="w-12 text-center font-semibold">{quantity}</span>
                  <Button size="sm" onClick={() => setQuantity(quantity + 1)}>
                    <Plus size={16} />
                  </Button>
                </div>
              </div>
              {productos?.find(p => p.idProducto === parseInt(selectedProductId)) && (
                <div className="p-4 bg-gray-50 rounded-lg">
                  <img
                    src={productos.find(p => p.idProducto === parseInt(selectedProductId))!.foto}
                    alt="Producto"
                    className="w-full h-48 object-cover rounded mb-2"
                  />
                  <p className="text-lg font-semibold">
                    Total: {formatCurrency(
                      productos.find(p => p.idProducto === parseInt(selectedProductId))!.valorVenta * quantity
                    )}
                  </p>
                </div>
              )}
            </>
          )}
          <div className="flex justify-end space-x-2">
            <Button variant="secondary" onClick={() => setIsProductModalOpen(false)}>
              Cancelar
            </Button>
            <Button onClick={handleAddProduct} disabled={!selectedProductId}>
              Agregar al Carrito
            </Button>
          </div>
        </div>
      </Modal>
    </div>
  )
}
