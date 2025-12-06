import React from 'react'
import { Link } from '@inertiajs/react'
import Layout from '../../components/Layout'
import type { User, UserStats } from '../../types'

interface UserWithStats extends User {
  stats: UserStats
}

interface UsersIndexProps {
  employees: UserWithStats[]
}

export default function Index({ employees }: UsersIndexProps) {
  const formatDuration = (minutes: number) => {
    if (minutes === 0) return '-'
    if (minutes < 60) return `${minutes}m`
    const hours = Math.floor(minutes / 60)
    const mins = minutes % 60
    return mins > 0 ? `${hours}h ${mins}m` : `${hours}h`
  }

  return (
    <Layout>
      <div className="space-y-6">
        <div>
          <h1 className="text-2xl font-bold text-gray-900">Employees</h1>
          <p className="text-gray-500 mt-1">Manage and view employee performance</p>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
          {employees.map(employee => (
            <Link
              key={employee.id}
              href={`/users/${employee.id}`}
              className="block bg-white rounded-xl shadow-sm border border-gray-200 p-6 hover:border-indigo-300 transition-colors"
            >
              <div className="flex items-center mb-4">
                <div className="h-12 w-12 rounded-full bg-indigo-100 flex items-center justify-center">
                  <span className="text-indigo-600 font-semibold">
                    {employee.name.split(' ').map(n => n[0]).join('').toUpperCase()}
                  </span>
                </div>
                <div className="ml-4">
                  <h3 className="text-lg font-medium text-gray-900">{employee.name}</h3>
                  <p className="text-sm text-gray-500">{employee.email_address}</p>
                </div>
              </div>

              <div className="grid grid-cols-2 gap-4 text-sm">
                <div>
                  <p className="text-gray-500">Completion Rate</p>
                  <p className="font-semibold text-indigo-600">{employee.stats.completion_rate}%</p>
                </div>
                <div>
                  <p className="text-gray-500">Tasks Completed</p>
                  <p className="font-semibold text-green-600">{employee.stats.completed}</p>
                </div>
                <div>
                  <p className="text-gray-500">Overdue</p>
                  <p className={`font-semibold ${employee.stats.overdue > 0 ? 'text-red-600' : 'text-gray-600'}`}>
                    {employee.stats.overdue}
                  </p>
                </div>
                <div>
                  <p className="text-gray-500">Overdue Time</p>
                  <p className={`font-semibold ${employee.stats.total_overdue_minutes > 0 ? 'text-red-600' : 'text-gray-600'}`}>
                    {formatDuration(employee.stats.total_overdue_minutes)}
                  </p>
                </div>
              </div>
            </Link>
          ))}
        </div>

        {employees.length === 0 && (
          <div className="text-center py-12 bg-white rounded-xl shadow-sm border border-gray-200">
            <p className="text-gray-500">No employees found.</p>
          </div>
        )}
      </div>
    </Layout>
  )
}
