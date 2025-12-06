import React from 'react'
import { Link } from '@inertiajs/react'
import Layout from '../../components/Layout'
import TaskCard from '../../components/TaskCard'
import type { User, UserStats, Task } from '../../types'

interface UserWithStats extends User {
  stats: UserStats
}

interface UserShowProps {
  user: UserWithStats
  tasks: Task[]
}

export default function Show({ user, tasks }: UserShowProps) {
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
        <div className="mb-6">
          <Link href="/users" className="text-indigo-600 hover:text-indigo-800 flex items-center">
            <svg className="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15 19l-7-7 7-7" />
            </svg>
            Back to Employees
          </Link>
        </div>

        {/* User Info Card */}
        <div className="bg-white rounded-xl shadow-sm border border-gray-200 p-6">
          <div className="flex items-center mb-6">
            <div className="h-16 w-16 rounded-full bg-indigo-100 flex items-center justify-center">
              <span className="text-indigo-600 font-bold text-xl">
                {user.name.split(' ').map(n => n[0]).join('').toUpperCase()}
              </span>
            </div>
            <div className="ml-4">
              <h1 className="text-2xl font-bold text-gray-900">{user.name}</h1>
              <p className="text-gray-500">{user.email_address}</p>
            </div>
          </div>

          {/* Stats Grid */}
          <div className="grid grid-cols-2 md:grid-cols-5 gap-4">
            <div className="bg-gray-50 rounded-lg p-4">
              <p className="text-sm text-gray-500">Total Scheduled</p>
              <p className="text-2xl font-bold text-gray-900">{user.stats.total_scheduled}</p>
            </div>
            <div className="bg-green-50 rounded-lg p-4">
              <p className="text-sm text-gray-500">Completed</p>
              <p className="text-2xl font-bold text-green-600">{user.stats.completed}</p>
            </div>
            <div className="bg-red-50 rounded-lg p-4">
              <p className="text-sm text-gray-500">Overdue</p>
              <p className="text-2xl font-bold text-red-600">{user.stats.overdue}</p>
            </div>
            <div className="bg-orange-50 rounded-lg p-4">
              <p className="text-sm text-gray-500">Overdue Time</p>
              <p className="text-2xl font-bold text-orange-600">{formatDuration(user.stats.total_overdue_minutes)}</p>
            </div>
            <div className="bg-indigo-50 rounded-lg p-4">
              <p className="text-sm text-gray-500">Completion Rate</p>
              <p className="text-2xl font-bold text-indigo-600">{user.stats.completion_rate}%</p>
            </div>
          </div>
        </div>

        {/* Tasks Section */}
        <div>
          <h2 className="text-lg font-semibold text-gray-900 mb-4">Tasks (EEDF Sorted)</h2>
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
            {tasks.map(task => (
              <TaskCard key={task.id} task={task} showCompleteButton={false} />
            ))}
          </div>

          {tasks.length === 0 && (
            <div className="text-center py-12 bg-white rounded-xl shadow-sm border border-gray-200">
              <p className="text-gray-500">No tasks assigned to this employee.</p>
            </div>
          )}
        </div>
      </div>
    </Layout>
  )
}
