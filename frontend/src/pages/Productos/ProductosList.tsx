import { useState } from 'react'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { Plus, Edit, Trash2, Image as ImageIcon } from 'lucide-react'
import Button from '../../components/ui/Button'
import Card from '../../components/ui/Card'
import Table from '../../components/ui/Table'
import Modal from '../../components/ui/Modal'
import Input from '../../components/ui/Input'
import Select from '../../components/ui/Select'
import Spinner from '../../components/ui/Spinner'
import ImageSelector from '../../components/shared/ImageSelector'
import ImageUploader from '../../components/shared/ImageUploader'
import { productosService } from '../../services/productos.service'
import { clasesService } from '../../services/clases.service'
import { Producto } from '../../types'
import { formatCurrency } from '../../lib/utils'

export default function ProductosList() {
  const [isModalOpen, setIsModalOpen] = useState(false)
  const [editingProducto, setEditingProducto] = useState<Producto | null>(null)
  const [imageMode, setImageMode] = useState<'search' | 'upload'>('search')
  const [formData, setFormData] = useState({
    nombre: '',
    sku: '',
    idTipo: '',
    stock: '',
    foto: '',
    valorCosto: '',
    valorVenta: '',
  })
  const queryClient = useQueryClient()

  const { data: productos, isLoading } = useQuery({
    queryKey: ['productos'],
    queryFn: productosService.getAll,
  })

  const { data: clases } = useQuery({
    queryKey: ['clases'],
    queryFn: clasesService.getAll,
  })

  const createMutation = useMutation({
    mutationFn: productosService.create,
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['productos'] })
      handleCloseModal()
    },
  })

  const updateMutation = useMutation({
    mutationFn: ({ id, data }: { id: number; data: Partial<Producto> }) =>
      productosService.update(id, data),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['productos'] })
      handleCloseModal()
    },
  })

  const deleteMutation = useMutation({
    mutationFn: productosService.delete,
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['productos'] })
    },
  })

  const handleOpenModal = (producto?: Producto) => {
    if (producto) {
      setEditingProducto(producto)
      setFormData({
        nombre: producto.nombre,
        sku: producto.sku.toString(),
        idTipo: producto.idTipo.toString(),
        stock: producto.stock.toString(),
        foto: producto.foto,
        valorCosto: producto.valorCosto.toString(),
        valorVenta: producto.valorVenta.toString(),
      })
    } else {
      setEditingProducto(null)
      setFormData({
        nombre: '',
        sku: '',
        idTipo: '',
        stock: '',
        foto: '',
        valorCosto: '',
        valorVenta: '',
      })
    }
    setIsModalOpen(true)
  }

  const handleCloseModal = () => {
    setIsModalOpen(false)
    setEditingProducto(null)
    setImageMode('search')
  }

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault()
    const data = {
      ...formData,
      sku: parseInt(formData.sku),
      idTipo: parseInt(formData.idTipo),
      stock: parseInt(formData.stock),
      valorCosto: parseFloat(formData.valorCosto),
      valorVenta: parseFloat(formData.valorVenta),
    }
    if (editingProducto) {
      updateMutation.mutate({ id: editingProducto.idProducto, data })
    } else {
      createMutation.mutate(data)
    }
  }

  const handleDelete = (id: number) => {
    if (confirm('¿Está seguro de eliminar este producto?')) {
      deleteMutation.mutate(id)
    }
  }

  if (isLoading) {
    return <Spinner size="lg" />
  }

  const selectedClase = clases?.find(c => c.idTipo === parseInt(formData.idTipo))

  const columns = [
    {
      header: 'Imagen',
      accessor: (producto: Producto) => (
        <img src={producto.foto} alt={producto.nombre} className="w-16 h-16 object-cover rounded" />
      ),
    },
    { header: 'Nombre', accessor: 'nombre' as keyof Producto },
    { header: 'SKU', accessor: 'sku' as keyof Producto },
    { header: 'Stock', accessor: 'stock' as keyof Producto },
    {
      header: 'Precio',
      accessor: (producto: Producto) => formatCurrency(producto.valorVenta),
    },
    {
      header: 'Acciones',
      accessor: (producto: Producto) => (
        <div className="flex space-x-2">
          <Button size="sm" onClick={() => handleOpenModal(producto)}>
            <Edit size={16} />
          </Button>
          <Button
            size="sm"
            variant="danger"
            onClick={() => handleDelete(producto.idProducto)}
          >
            <Trash2 size={16} />
          </Button>
        </div>
      ),
    },
  ]

  return (
    <div className="space-y-6">
      <div className="flex justify-between items-center">
        <h1 className="text-3xl font-bold">Productos</h1>
        <Button onClick={() => handleOpenModal()}>
          <Plus size={20} className="mr-2" />
          Nuevo Producto
        </Button>
      </div>

      <Card>
        <Table data={productos || []} columns={columns} />
      </Card>

      <Modal
        isOpen={isModalOpen}
        onClose={handleCloseModal}
        title={editingProducto ? 'Editar Producto' : 'Nuevo Producto'}
        size="xl"
      >
        <form onSubmit={handleSubmit} className="space-y-6">
          <div className="grid grid-cols-2 gap-4">
            <Input
              label="Nombre"
              value={formData.nombre}
              onChange={(e) => setFormData({ ...formData, nombre: e.target.value })}
              required
            />
            <Input
              label="SKU"
              type="number"
              value={formData.sku}
              onChange={(e) => setFormData({ ...formData, sku: e.target.value })}
              required
            />
            <Select
              label="Categoría"
              value={formData.idTipo}
              onChange={(e) => setFormData({ ...formData, idTipo: e.target.value })}
              options={clases?.map(c => ({ value: c.idTipo, label: c.nombre })) || []}
              required
            />
            <Input
              label="Stock"
              type="number"
              value={formData.stock}
              onChange={(e) => setFormData({ ...formData, stock: e.target.value })}
              required
            />
            <Input
              label="Valor Costo"
              type="number"
              step="0.01"
              value={formData.valorCosto}
              onChange={(e) => setFormData({ ...formData, valorCosto: e.target.value })}
              required
            />
            <Input
              label="Valor Venta"
              type="number"
              step="0.01"
              value={formData.valorVenta}
              onChange={(e) => setFormData({ ...formData, valorVenta: e.target.value })}
              required
            />
          </div>

          <div className="space-y-4">
            <div className="flex items-center space-x-4">
              <h3 className="text-lg font-semibold">Imagen del Producto</h3>
              <div className="flex space-x-2">
                <Button
                  type="button"
                  size="sm"
                  variant={imageMode === 'search' ? 'primary' : 'secondary'}
                  onClick={() => setImageMode('search')}
                >
                  <ImageIcon size={16} className="mr-1" />
                  Buscar
                </Button>
                <Button
                  type="button"
                  size="sm"
                  variant={imageMode === 'upload' ? 'primary' : 'secondary'}
                  onClick={() => setImageMode('upload')}
                >
                  <Plus size={16} className="mr-1" />
                  Subir
                </Button>
              </div>
            </div>

            {imageMode === 'search' ? (
              <ImageSelector
                productType={selectedClase?.nombre || ''}
                onImageSelect={(url) => setFormData({ ...formData, foto: url })}
                selectedImage={formData.foto}
              />
            ) : (
              <ImageUploader
                onImageSelect={(url) => setFormData({ ...formData, foto: url })}
                currentImage={formData.foto}
              />
            )}

            {formData.foto && (
              <div className="text-center">
                <p className="text-sm text-green-600 font-medium">✓ Imagen seleccionada</p>
              </div>
            )}
          </div>

          <div className="flex justify-end space-x-2">
            <Button type="button" variant="secondary" onClick={handleCloseModal}>
              Cancelar
            </Button>
            <Button type="submit" disabled={!formData.foto}>
              {editingProducto ? 'Actualizar' : 'Crear'}
            </Button>
          </div>
        </form>
      </Modal>
    </div>
  )
}
