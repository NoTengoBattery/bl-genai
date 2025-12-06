import React from 'react'
import type { EmployeeWithStats } from '../types'

interface StatsTableProps {
  employeeStats: EmployeeWithStats[]
}

export default function StatsTable({ employeeStats }: StatsTableProps) {
  const formatDuration = (minutes: number) => {
    if (minutes === 0) return '-'
    if (minutes < 60) return `${minutes}m`
    const hours = Math.floor(minutes / 60)
    const mins = minutes % 60
    return mins > 0 ? `${hours}h ${mins}m` : `${hours}h`
  }

  return (
    <div className="overflow-x-auto">
      <table className="min-w-full divide-y divide-gray-200">
        <thead className="bg-gray-50">
          <tr>
            <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              Employee
            </th>
            <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              Scheduled
            </th>
            <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              Completed
            </th>
            <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              Overdue
            </th>
            <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              Total Overdue Time
            </th>
            <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              Completion Rate
            </th>
          </tr>
        </thead>
        <tbody className="bg-white divide-y divide-gray-200">
          {employeeStats.map(({ user, stats }) => (
            <tr key={user.id} className="hover:bg-gray-50">
              <td className="px-6 py-4 whitespace-nowrap">
                <div className="flex items-center">
                  <div className="flex-shrink-0 h-10 w-10">
                    <div className="h-10 w-10 rounded-full bg-indigo-100 flex items-center justify-center">
                      <span className="text-indigo-600 font-medium text-sm">
                        {user.name.split(' ').map(n => n[0]).join('').toUpperCase()}
                      </span>
                    </div>
                  </div>
                  <div className="ml-4">
                    <div className="text-sm font-medium text-gray-900">{user.name}</div>
                    <div className="text-sm text-gray-500">{user.email_address}</div>
                  </div>
                </div>
              </td>
              <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                {stats.total_scheduled}
              </td>
              <td className="px-6 py-4 whitespace-nowrap">
                <span className="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-green-100 text-green-800">
                  {stats.completed}
                </span>
              </td>
              <td className="px-6 py-4 whitespace-nowrap">
                {stats.overdue > 0 ? (
                  <span className="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-red-100 text-red-800">
                    {stats.overdue}
                  </span>
                ) : (
                  <span className="text-sm text-gray-500">0</span>
                )}
              </td>
              <td className="px-6 py-4 whitespace-nowrap text-sm">
                {stats.total_overdue_minutes > 0 ? (
                  <span className="text-red-600 font-medium">
                    {formatDuration(stats.total_overdue_minutes)}
                  </span>
                ) : (
                  <span className="text-gray-500">-</span>
                )}
              </td>
              <td className="px-6 py-4 whitespace-nowrap">
                <div className="flex items-center">
                  <div className="w-full bg-gray-200 rounded-full h-2.5 mr-2 max-w-24">
                    <div 
                      className={`h-2.5 rounded-full ${
                        stats.completion_rate >= 80 ? 'bg-green-500' :
                        stats.completion_rate >= 50 ? 'bg-yellow-500' : 'bg-red-500'
                      }`}
                      style={{ width: `${stats.completion_rate}%` }}
                    />
                  </div>
                  <span className="text-sm text-gray-700">{stats.completion_rate}%</span>
                </div>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
      
      {employeeStats.length === 0 && (
        <div className="text-center py-8 text-gray-500">
          No employees found.
        </div>
      )}
    </div>
  )
}
