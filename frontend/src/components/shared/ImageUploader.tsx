import { useState, useRef } from 'react'
import { Upload, X } from 'lucide-react'
import Button from '../ui/Button'
import { imagesService } from '../../services/images.service'

interface ImageUploaderProps {
  onImageSelect: (imageUrl: string) => void
  currentImage?: string
}

export default function ImageUploader({ onImageSelect, currentImage }: ImageUploaderProps) {
  const [preview, setPreview] = useState<string | undefined>(currentImage)
  const fileInputRef = useRef<HTMLInputElement>(null)

  const handleFileChange = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0]
    if (file) {
      const base64 = await imagesService.uploadImage(file)
      setPreview(base64)
      onImageSelect(base64)
    }
  }

  const handleClear = () => {
    setPreview(undefined)
    onImageSelect('')
    if (fileInputRef.current) {
      fileInputRef.current.value = ''
    }
  }

  return (
    <div className="space-y-4">
      <div className="border-2 border-dashed border-gray-300 rounded-lg p-6 text-center">
        {preview ? (
          <div className="relative inline-block">
            <img src={preview} alt="Preview" className="max-w-xs max-h-64 rounded-lg" />
            <button
              onClick={handleClear}
              className="absolute top-2 right-2 bg-red-500 text-white p-1 rounded-full hover:bg-red-600"
            >
              <X size={16} />
            </button>
          </div>
        ) : (
          <div className="space-y-4">
            <Upload size={48} className="mx-auto text-gray-400" />
            <div>
              <input
                ref={fileInputRef}
                type="file"
                accept="image/*"
                onChange={handleFileChange}
                className="hidden"
                id="file-upload"
              />
              <label htmlFor="file-upload">
                <Button type="button" onClick={() => fileInputRef.current?.click()}>
                  Seleccionar Imagen
                </Button>
              </label>
            </div>
            <p className="text-sm text-gray-500">
              O arrastra una imagen aquí
            </p>
          </div>
        )}
      </div>
    </div>
  )
}
