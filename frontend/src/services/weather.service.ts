interface WeatherData {
  temp: string
  condition: string
  icon: string
}

export const weatherService = {
  getWeather: async (): Promise<WeatherData | null> => {
    try {
      const response = await fetch('https://wttr.in/Buenos_Aires?format=j1')
      const data = await response.json()
      
      return {
        temp: data.current_condition[0].temp_C,
        condition: data.current_condition[0].weatherDesc[0].value,
        icon: getWeatherIcon(data.current_condition[0].weatherCode),
      }
    } catch (error) {
      console.error('Error fetching weather:', error)
      return null
    }
  },
}

const getWeatherIcon = (code: string): string => {
  const iconMap: Record<string, string> = {
    '113': '☀️',
    '116': '⛅',
    '119': '☁️',
    '122': '☁️',
    '143': '🌫️',
    '176': '🌦️',
    '179': '🌨️',
    '182': '🌨️',
    '185': '🌨️',
    '200': '⛈️',
    '227': '🌨️',
    '230': '❄️',
    '248': '🌫️',
    '260': '🌫️',
    '263': '🌦️',
    '266': '🌦️',
    '281': '🌨️',
    '284': '🌨️',
    '293': '🌧️',
    '296': '🌧️',
    '299': '🌧️',
    '302': '🌧️',
    '305': '🌧️',
    '308': '🌧️',
    '311': '🌨️',
    '314': '🌨️',
    '317': '🌨️',
    '320': '🌨️',
    '323': '🌨️',
    '326': '🌨️',
    '329': '❄️',
    '332': '❄️',
    '335': '❄️',
    '338': '❄️',
    '350': '🌨️',
    '353': '🌦️',
    '356': '🌧️',
    '359': '🌧️',
    '362': '🌨️',
    '365': '🌨️',
    '368': '🌨️',
    '371': '❄️',
    '374': '🌨️',
    '377': '🌨️',
    '386': '⛈️',
    '389': '⛈️',
    '392': '⛈️',
    '395': '❄️',
  }
  return iconMap[code] || '🌤️'
}
