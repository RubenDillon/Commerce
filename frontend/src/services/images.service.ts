const IMAGE_QUERIES: Record<string, string[]> = {
  'Electrónicos': ['smartphone', 'laptop', 'tablet', 'headphones', 'camera', 'smartwatch', 'console', 'monitor', 'keyboard', 'mouse'],
  'Indumentaria': ['shoes', 'sneakers', 'jacket', 'dress', 'shirt', 'pants', 'hat', 'bag', 'watch', 'sunglasses'],
  'Electrodomésticos': ['refrigerator', 'microwave', 'washing-machine', 'oven', 'dishwasher', 'vacuum', 'blender', 'coffee-maker', 'toaster', 'air-conditioner'],
  'Productos de Belleza': ['makeup', 'perfume', 'skincare', 'lipstick', 'mascara', 'foundation', 'eyeshadow', 'nail-polish', 'hair-care', 'beauty-products'],
  'Deportes': ['soccer-ball', 'basketball', 'tennis-racket', 'running-shoes', 'gym-equipment', 'bicycle', 'skateboard', 'yoga-mat', 'dumbbells', 'sports-gear'],
  'Hogar y Decoración': ['furniture', 'lamp', 'cushion', 'rug', 'vase', 'mirror', 'clock', 'curtains', 'plant-pot', 'home-decor'],
  'Juguetes': ['toy-car', 'doll', 'lego', 'puzzle', 'board-game', 'action-figure', 'stuffed-animal', 'toy-robot', 'building-blocks', 'kids-toys'],
  'Libros': ['books', 'novel', 'textbook', 'magazine', 'comic-book', 'ebook-reader', 'bookshelf', 'reading', 'literature', 'library'],
  'Alimentos y Bebidas': ['coffee', 'wine', 'chocolate', 'fruits', 'vegetables', 'snacks', 'beverages', 'gourmet-food', 'organic-food', 'food-products'],
  'Mascotas': ['dog-food', 'cat-toy', 'pet-bed', 'leash', 'pet-carrier', 'aquarium', 'bird-cage', 'pet-accessories', 'pet-grooming', 'pet-supplies'],
}

export const imagesService = {
  searchImages: async (productType: string): Promise<string[]> => {
    const queries = IMAGE_QUERIES[productType] || [productType.toLowerCase()]
    const images: string[] = []
    
    for (const query of queries) {
      const url = `https://source.unsplash.com/400x400/?${query}`
      images.push(url)
    }
    
    return images.slice(0, 10)
  },

  uploadImage: async (file: File): Promise<string> => {
    return new Promise((resolve, reject) => {
      const reader = new FileReader()
      reader.onloadend = () => {
        resolve(reader.result as string)
      }
      reader.onerror = reject
      reader.readAsDataURL(file)
    })
  },
}
