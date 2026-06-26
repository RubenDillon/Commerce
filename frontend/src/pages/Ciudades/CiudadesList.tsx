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
import { ciudadesService } from '../../services/ciudades.service'
import { paisesService } from '../../services/paises.service'
import { Ciudad } from '../../types'

export default function CiudadesList() {
  const [isModalOpen, setIsModalOpen] = useState(false)
  const [editingCiudad, setEditingCiudad] = useState<Ciudad | null>(null)
  const [formData, setFormData] = useState({ ciudad: '', idPais: '' })
  const queryClient = useQueryClient()

  const { data: ciudades, isLoading } = useQuery({
    queryKey: ['ciudades'],
    queryFn: ciudadesService.getAll,
  })

  const { data: paises } = useQuery({
    queryKey: ['paises'],
    queryFn: paisesService.getAll,
  })

  const createMutation = useMutation({
    mutationFn: ciudadesService.create,
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['ciudades'] })
      handleCloseModal()
    },
  })

  const updateMutation = useMutation({
    mutationFn: ({ id, data }: { id: number; data: Partial<Ciudad> }) =>
      ciudadesService.update(id, data),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['ciudades'] })
      handleCloseModal()
    },
  })

  const deleteMutation = useMutation({
    mutationFn: ciudadesService.delete,
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['ciudades'] })
    },
  })

  const handleOpenModal = (ciudad?: Ciudad) => {
    if (ciudad) {
      setEditingCiudad(ciudad)
      setFormData({ ciudad: ciudad.ciudad, idPais: ciudad.idPais.toString() })
    } else {
      setEditingCiudad(null)
      setFormData({ ciudad: '', idPais: '' })
    }
    setIsModalOpen(true)
  }

  const handleCloseModal = () => {
    setIsModalOpen(false)
    setEditingCiudad(null)
    setFormData({ ciudad: '', idPais: '' })
  }

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault()
    const data = { ...formData, idPais: parseInt(formData.idPais) }
    if (editingCiudad) {
      updateMutation.mutate({ id: editingCiudad.idCiudad, data })
    } else {
      createMutation.mutate(data)
    }
  }

  const handleDelete = (id: number) => {
    if (confirm('¿Está seguro de eliminar esta ciudad?')) {
      deleteMutation.mutate(id)
    }
  }

  if (isLoading) {
    return <Spinner size="lg" />
  }

  const columns = [
    { header: 'ID', accessor: 'idCiudad' as keyof Ciudad },
    { header: 'Ciudad', accessor: 'ciudad' as keyof Ciudad },
    {
      header: 'País',
      accessor: (ciudad: Ciudad) => {
        const pais = paises?.find(p => p.idPais === ciudad.idPais)
        return pais?.nombre || ciudad.idPais
      },
    },
    {
      header: 'Acciones',
      accessor: (ciudad: Ciudad) => (
        <div className="flex space-x-2">
          <Button size="sm" onClick={() => handleOpenModal(ciudad)}>
            <Edit size={16} />
          </Button>
          <Button
            size="sm"
            variant="danger"
            onClick={() => handleDelete(ciudad.idCiudad)}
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
        <h1 className="text-3xl font-bold">Ciudades</h1>
        <Button onClick={() => handleOpenModal()}>
          <Plus size={20} className="mr-2" />
          Nueva Ciudad
        </Button>
      </div>

      <Card>
        <Table data={ciudades || []} columns={columns} />
      </Card>

      <Modal
        isOpen={isModalOpen}
        onClose={handleCloseModal}
        title={editingCiudad ? 'Editar Ciudad' : 'Nueva Ciudad'}
      >
        <form onSubmit={handleSubmit} className="space-y-4">
          <Input
            label="Nombre de la Ciudad"
            value={formData.ciudad}
            onChange={(e) => setFormData({ ...formData, ciudad: e.target.value })}
            required
          />
          <Select
            label="País"
            value={formData.idPais}
            onChange={(e) => setFormData({ ...formData, idPais: e.target.value })}
            options={paises?.map(p => ({ value: p.idPais, label: p.nombre })) || []}
            required
          />
          <div className="flex justify-end space-x-2">
            <Button type="button" variant="secondary" onClick={handleCloseModal}>
              Cancelar
            </Button>
            <Button type="submit">
              {editingCiudad ? 'Actualizar' : 'Crear'}
            </Button>
          </div>
        </form>
      </Modal>
    </div>
  )
}
