import { useState, useEffect } from 'react'
import { imagesService } from '../../services/images.service'
import Spinner from '../ui/Spinner'

interface ImageSelectorProps {
  productType: string
  onImageSelect: (imageUrl: string) => void
  selectedImage?: string
}

export default function ImageSelector({ productType, onImageSelect, selectedImage }: ImageSelectorProps) {
  const [images, setImages] = useState<string[]>([])
  const [loading, setLoading] = useState(false)

  useEffect(() => {
    if (productType) {
      setLoading(true)
      imagesService.searchImages(productType)
        .then(setImages)
        .finally(() => setLoading(false))
    }
  }, [productType])

  if (!productType) {
    return (
      <div className="text-center text-gray-500 py-8">
        Selecciona un tipo de producto para ver imágenes sugeridas
      </div>
    )
  }

  if (loading) {
    return (
      <div className="py-8">
        <Spinner size="lg" />
        <p className="text-center mt-4 text-gray-600">Buscando imágenes...</p>
      </div>
    )
  }

  return (
    <div className="grid grid-cols-5 gap-4">
      {images.map((imageUrl, index) => (
        <div
          key={index}
          onClick={() => onImageSelect(imageUrl)}
          className={`cursor-pointer rounded-lg overflow-hidden border-4 transition-all ${
            selectedImage === imageUrl
              ? 'border-primary-600 scale-105'
              : 'border-transparent hover:border-gray-300'
          }`}
        >
          <img
            src={imageUrl}
            alt={`Opción ${index + 1}`}
            className="w-full h-32 object-cover"
          />
        </div>
      ))}
    </div>
  )
}
