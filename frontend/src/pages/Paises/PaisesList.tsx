import { useState } from 'react'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { Plus, Edit, Trash2 } from 'lucide-react'
import Button from '../../components/ui/Button'
import Card from '../../components/ui/Card'
import Table from '../../components/ui/Table'
import Modal from '../../components/ui/Modal'
import Input from '../../components/ui/Input'
import Spinner from '../../components/ui/Spinner'
import { paisesService } from '../../services/paises.service'
import { Pais } from '../../types'

export default function PaisesList() {
  const [isModalOpen, setIsModalOpen] = useState(false)
  const [editingPais, setEditingPais] = useState<Pais | null>(null)
  const [formData, setFormData] = useState({ nombre: '' })
  const queryClient = useQueryClient()

  const { data: paises, isLoading } = useQuery({
    queryKey: ['paises'],
    queryFn: paisesService.getAll,
  })

  const createMutation = useMutation({
    mutationFn: paisesService.create,
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['paises'] })
      handleCloseModal()
    },
  })

  const updateMutation = useMutation({
    mutationFn: ({ id, data }: { id: number; data: Partial<Pais> }) =>
      paisesService.update(id, data),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['paises'] })
      handleCloseModal()
    },
  })

  const deleteMutation = useMutation({
    mutationFn: paisesService.delete,
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['paises'] })
    },
  })

  const handleOpenModal = (pais?: Pais) => {
    if (pais) {
      setEditingPais(pais)
      setFormData({ nombre: pais.nombre })
    } else {
      setEditingPais(null)
      setFormData({ nombre: '' })
    }
    setIsModalOpen(true)
  }

  const handleCloseModal = () => {
    setIsModalOpen(false)
    setEditingPais(null)
    setFormData({ nombre: '' })
  }

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault()
    if (editingPais) {
      updateMutation.mutate({ id: editingPais.idPais, data: formData })
    } else {
      createMutation.mutate(formData)
    }
  }

  const handleDelete = (id: number) => {
    if (confirm('¿Está seguro de eliminar este país?')) {
      deleteMutation.mutate(id)
    }
  }

  if (isLoading) {
    return <Spinner size="lg" />
  }

  const columns = [
    { header: 'ID', accessor: 'idPais' as keyof Pais },
    { header: 'Nombre', accessor: 'nombre' as keyof Pais },
    {
      header: 'Acciones',
      accessor: (pais: Pais) => (
        <div className="flex space-x-2">
          <Button size="sm" onClick={() => handleOpenModal(pais)}>
            <Edit size={16} />
          </Button>
          <Button
            size="sm"
            variant="danger"
            onClick={() => handleDelete(pais.idPais)}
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
        <h1 className="text-3xl font-bold">Países</h1>
        <Button onClick={() => handleOpenModal()}>
          <Plus size={20} className="mr-2" />
          Nuevo País
        </Button>
      </div>

      <Card>
        <Table data={paises || []} columns={columns} />
      </Card>

      <Modal
        isOpen={isModalOpen}
        onClose={handleCloseModal}
        title={editingPais ? 'Editar País' : 'Nuevo País'}
      >
        <form onSubmit={handleSubmit} className="space-y-4">
          <Input
            label="Nombre del País"
            value={formData.nombre}
            onChange={(e) => setFormData({ nombre: e.target.value })}
            required
          />
          <div className="flex justify-end space-x-2">
            <Button type="button" variant="secondary" onClick={handleCloseModal}>
              Cancelar
            </Button>
            <Button type="submit">
              {editingPais ? 'Actualizar' : 'Crear'}
            </Button>
          </div>
        </form>
      </Modal>
    </div>
  )
}
