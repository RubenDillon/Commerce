import { ReactNode } from 'react'
import { LucideIcon } from 'lucide-react'
import Card from '../ui/Card'

interface StatsCardProps {
  title: string
  value: string | number
  icon: LucideIcon
  color?: string
  subtitle?: string
}

export default function StatsCard({ title, value, icon: Icon, color = 'primary', subtitle }: StatsCardProps) {
  const colors = {
    primary: 'bg-primary-100 text-primary-600',
    green: 'bg-green-100 text-green-600',
    blue: 'bg-blue-100 text-blue-600',
    yellow: 'bg-yellow-100 text-yellow-600',
    red: 'bg-red-100 text-red-600',
  }

  return (
    <Card>
      <div className="flex items-center justify-between">
        <div>
          <p className="text-sm text-gray-600 mb-1">{title}</p>
          <p className="text-3xl font-bold">{value}</p>
          {subtitle && (
            <p className="text-sm text-gray-500 mt-1">{subtitle}</p>
          )}
        </div>
        <div className={`p-4 rounded-full ${colors[color as keyof typeof colors]}`}>
          <Icon size={32} />
        </div>
      </div>
    </Card>
  )
}
