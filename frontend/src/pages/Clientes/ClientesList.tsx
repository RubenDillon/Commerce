import { useState } from 'react'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { Plus, Edit, Trash2 } from 'lucide-react'
import Button from '../../components/ui/Button'
import Card from '../../components/ui/Card'
import Table from '../../components/ui/Table'
import Modal from '../../components/ui/Modal'
import Input from '../../components/ui/Input'
import Select from '../../components/ui/Select'
import Spinner from '../../components/ui/Spinner'
import { clientesService } from '../../services/clientes.service'
import { paisesService } from '../../services/paises.service'
import { ciudadesService } from '../../services/ciudades.service'
import { Cliente } from '../../types'

export default function ClientesList() {
  const [isModalOpen, setIsModalOpen] = useState(false)
  const [editingCliente, setEditingCliente] = useState<Cliente | null>(null)
  const [formData, setFormData] = useState({
    nombre: '',
    direccion: '',
    idPais: '',
    idCiudad: '',
    telefono: '',
    correoElectronico: '',
  })
  const queryClient = useQueryClient()

  const { data: clientes, isLoading } = useQuery({
    queryKey: ['clientes'],
    queryFn: clientesService.getAll,
  })

  const { data: paises } = useQuery({
    queryKey: ['paises'],
    queryFn: paisesService.getAll,
  })

  const { data: ciudades } = useQuery({
    queryKey: ['ciudades'],
    queryFn: ciudadesService.getAll,
  })

  const createMutation = useMutation({
    mutationFn: clientesService.create,
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['clientes'] })
      handleCloseModal()
    },
  })

  const updateMutation = useMutation({
    mutationFn: ({ id, data }: { id: number; data: Partial<Cliente> }) =>
      clientesService.update(id, data),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['clientes'] })
      handleCloseModal()
    },
  })

  const deleteMutation = useMutation({
    mutationFn: clientesService.delete,
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['clientes'] })
    },
  })

  const handleOpenModal = (cliente?: Cliente) => {
    if (cliente) {
      setEditingCliente(cliente)
      setFormData({
        nombre: cliente.nombre,
        direccion: cliente.direccion,
        idPais: cliente.idPais.toString(),
        idCiudad: cliente.idCiudad.toString(),
        telefono: cliente.telefono,
        correoElectronico: cliente.correoElectronico,
      })
    } else {
      setEditingCliente(null)
      setFormData({
        nombre: '',
        direccion: '',
        idPais: '',
        idCiudad: '',
        telefono: '',
        correoElectronico: '',
      })
    }
    setIsModalOpen(true)
  }

  const handleCloseModal = () => {
    setIsModalOpen(false)
    setEditingCliente(null)
  }

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault()
    const data = {
      ...formData,
      idPais: parseInt(formData.idPais),
      idCiudad: parseInt(formData.idCiudad),
    }
    if (editingCliente) {
      updateMutation.mutate({ id: editingCliente.idCliente, data })
    } else {
      createMutation.mutate(data)
    }
  }

  const handleDelete = (id: number) => {
    if (confirm('¿Está seguro de eliminar este cliente?')) {
      deleteMutation.mutate(id)
    }
  }

  if (isLoading) {
    return <Spinner size="lg" />
  }

  const ciudadesFiltradas = ciudades?.filter(
    c => c.idPais === parseInt(formData.idPais)
  )

  const columns = [
    { header: 'ID', accessor: 'idCliente' as keyof Cliente },
    { header: 'Nombre', accessor: 'nombre' as keyof Cliente },
    { header: 'Email', accessor: 'correoElectronico' as keyof Cliente },
    { header: 'Teléfono', accessor: 'telefono' as keyof Cliente },
    {
      header: 'Acciones',
      accessor: (cliente: Cliente) => (
        <div className="flex space-x-2">
          <Button size="sm" onClick={() => handleOpenModal(cliente)}>
            <Edit size={16} />
          </Button>
          <Button
            size="sm"
            variant="danger"
            onClick={() => handleDelete(cliente.idCliente)}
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
        <h1 className="text-3xl font-bold">Clientes</h1>
        <Button onClick={() => handleOpenModal()}>
          <Plus size={20} className="mr-2" />
          Nuevo Cliente
        </Button>
      </div>

      <Card>
        <Table data={clientes || []} columns={columns} />
      </Card>

      <Modal
        isOpen={isModalOpen}
        onClose={handleCloseModal}
        title={editingCliente ? 'Editar Cliente' : 'Nuevo Cliente'}
        size="lg"
      >
        <form onSubmit={handleSubmit} className="space-y-4">
          <div className="grid grid-cols-2 gap-4">
            <Input
              label="Nombre"
              value={formData.nombre}
              onChange={(e) => setFormData({ ...formData, nombre: e.target.value })}
              required
            />
            <Input
              label="Email"
              type="email"
              value={formData.correoElectronico}
              onChange={(e) => setFormData({ ...formData, correoElectronico: e.target.value })}
              required
            />
            <Input
              label="Dirección"
              value={formData.direccion}
              onChange={(e) => setFormData({ ...formData, direccion: e.target.value })}
              required
            />
            <Input
              label="Teléfono"
              value={formData.telefono}
              onChange={(e) => setFormData({ ...formData, telefono: e.target.value })}
              required
            />
            <Select
              label="País"
              value={formData.idPais}
              onChange={(e) => setFormData({ ...formData, idPais: e.target.value, idCiudad: '' })}
              options={paises?.map(p => ({ value: p.idPais, label: p.nombre })) || []}
              required
            />
            <Select
              label="Ciudad"
              value={formData.idCiudad}
              onChange={(e) => setFormData({ ...formData, idCiudad: e.target.value })}
              options={ciudadesFiltradas?.map(c => ({ value: c.idCiudad, label: c.ciudad })) || []}
              required
              disabled={!formData.idPais}
            />
          </div>
          <div className="flex justify-end space-x-2">
            <Button type="button" variant="secondary" onClick={handleCloseModal}>
              Cancelar
            </Button>
            <Button type="submit">
              {editingCliente ? 'Actualizar' : 'Crear'}
            </Button>
          </div>
        </form>
      </Modal>
    </div>
  )
}
