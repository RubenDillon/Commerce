import { useEffect, useState } from 'react'
import { Cloud } from 'lucide-react'
import { weatherService } from '../../services/weather.service'
import Card from '../ui/Card'

export default function WeatherWidget() {
  const [weather, setWeather] = useState<{ temp: string; condition: string; icon: string } | null>(null)
  const [time, setTime] = useState(new Date())

  useEffect(() => {
    weatherService.getWeather().then(setWeather)
    const timer = setInterval(() => setTime(new Date()), 1000)
    return () => clearInterval(timer)
  }, [])

  return (
    <Card className="bg-gradient-to-br from-blue-500 to-blue-600 text-white">
      <div className="flex items-center justify-between">
        <div>
          <div className="flex items-center space-x-2 mb-2">
            <Cloud size={24} />
            <span className="text-lg font-semibold">Buenos Aires</span>
          </div>
          {weather ? (
            <>
              <div className="text-4xl font-bold">{weather.temp}°C</div>
              <div className="text-sm opacity-90">{weather.condition}</div>
            </>
          ) : (
            <div className="text-sm">Cargando clima...</div>
          )}
        </div>
        <div className="text-right">
          <div className="text-3xl mb-1">{weather?.icon || '🌤️'}</div>
          <div className="text-sm opacity-90">
            {time.toLocaleTimeString('es-AR')}
          </div>
        </div>
      </div>
    </Card>
  )
}
