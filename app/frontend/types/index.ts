// Type definitions for Executive Flow

export interface User {
  id: string
  email_address: string
  name: string
  role: 'manager' | 'employee'
  created_at: string
}

export interface Task {
  id: string
  title: string
  description: string | null
  start_time: string
  end_time: string
  status: 'pending' | 'completed'
  created_at: string
  updated_at: string
  expired: boolean
  duration_minutes: number
  can_complete: boolean
  user?: UserMinimal
}

export interface UserMinimal {
  id: string
  name: string
  email_address: string
}

export interface UserStats {
  total_scheduled: number
  completed: number
  overdue: number
  total_overdue_minutes: number
  completion_rate: number
}

export interface EmployeeWithStats {
  user: UserMinimal
  stats: UserStats
}

export interface PageProps {
  auth: {
    user: User | null
  }
  flash: {
    success?: string
    error?: string
    notice?: string
    alert?: string
  }
}

export interface Filters {
  start_date?: string
  end_date?: string
  user_id?: string
}
