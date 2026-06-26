import { useState } from 'react'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { Plus, Edit, Trash2 } from 'lucide-react'
import Button from '../../components/ui/Button'
import Card from '../../components/ui/Card'
import Table from '../../components/ui/Table'
import Modal from '../../components/ui/Modal'
import Input from '../../components/ui/Input'
import Spinner from '../../components/ui/Spinner'
import { clasesService } from '../../services/clases.service'
import { Clase } from '../../types'

export default function ClasesList() {
  const [isModalOpen, setIsModalOpen] = useState(false)
  const [editingClase, setEditingClase] = useState<Clase | null>(null)
  const [formData, setFormData] = useState({ nombre: '' })
  const queryClient = useQueryClient()

  const { data: clases, isLoading } = useQuery({
    queryKey: ['clases'],
    queryFn: clasesService.getAll,
  })

  const createMutation = useMutation({
    mutationFn: clasesService.create,
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['clases'] })
      handleCloseModal()
    },
  })

  const updateMutation = useMutation({
    mutationFn: ({ id, data }: { id: number; data: Partial<Clase> }) =>
      clasesService.update(id, data),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['clases'] })
      handleCloseModal()
    },
  })

  const deleteMutation = useMutation({
    mutationFn: clasesService.delete,
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['clases'] })
    },
  })

  const handleOpenModal = (clase?: Clase) => {
    if (clase) {
      setEditingClase(clase)
      setFormData({ nombre: clase.nombre })
    } else {
      setEditingClase(null)
      setFormData({ nombre: '' })
    }
    setIsModalOpen(true)
  }

  const handleCloseModal = () => {
    setIsModalOpen(false)
    setEditingClase(null)
    setFormData({ nombre: '' })
  }

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault()
    if (editingClase) {
      updateMutation.mutate({ id: editingClase.idTipo, data: formData })
    } else {
      createMutation.mutate(formData)
    }
  }

  const handleDelete = (id: number) => {
    if (confirm('¿Está seguro de eliminar esta categoría?')) {
      deleteMutation.mutate(id)
    }
  }

  if (isLoading) {
    return <Spinner size="lg" />
  }

  const columns = [
    { header: 'ID', accessor: 'idTipo' as keyof Clase },
    { header: 'Nombre', accessor: 'nombre' as keyof Clase },
    {
      header: 'Acciones',
      accessor: (clase: Clase) => (
        <div className="flex space-x-2">
          <Button size="sm" onClick={() => handleOpenModal(clase)}>
            <Edit size={16} />
          </Button>
          <Button
            size="sm"
            variant="danger"
            onClick={() => handleDelete(clase.idTipo)}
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
        <h1 className="text-3xl font-bold">Categorías de Productos</h1>
        <Button onClick={() => handleOpenModal()}>
          <Plus size={20} className="mr-2" />
          Nueva Categoría
        </Button>
      </div>

      <Card>
        <Table data={clases || []} columns={columns} />
      </Card>

      <Modal
        isOpen={isModalOpen}
        onClose={handleCloseModal}
        title={editingClase ? 'Editar Categoría' : 'Nueva Categoría'}
      >
        <form onSubmit={handleSubmit} className="space-y-4">
          <Input
            label="Nombre de la Categoría"
            value={formData.nombre}
            onChange={(e) => setFormData({ nombre: e.target.value })}
            required
          />
          <div className="flex justify-end space-x-2">
            <Button type="button" variant="secondary" onClick={handleCloseModal}>
              Cancelar
            </Button>
            <Button type="submit">
              {editingClase ? 'Actualizar' : 'Crear'}
            </Button>
          </div>
        </form>
      </Modal>
    </div>
  )
}
