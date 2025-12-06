import React from 'react'
import { Link } from '@inertiajs/react'
import Layout from '../../components/Layout'
import type { Task } from '../../types'

interface TaskShowProps {
  task: Task
}

export default function Show({ task }: TaskShowProps) {
  const formatDateTime = (dateString: string) => {
    const date = new Date(dateString)
    return date.toLocaleString('en-US', {
      weekday: 'long',
      year: 'numeric',
      month: 'long',
      day: 'numeric',
      hour: '2-digit',
      minute: '2-digit',
    })
  }

  return (
    <Layout>
      <div className="max-w-2xl mx-auto">
        <div className="mb-6">
          <Link href="/dashboard" className="text-indigo-600 hover:text-indigo-800 flex items-center">
            <svg className="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15 19l-7-7 7-7" />
            </svg>
            Back to Dashboard
          </Link>
        </div>

        <div className="bg-white rounded-xl shadow-sm border border-gray-200 p-6">
          <div className="flex justify-between items-start mb-6">
            <h1 className="text-2xl font-bold text-gray-900">{task.title}</h1>
            <span className={`px-3 py-1 rounded-full text-sm font-medium ${
              task.status === 'completed' ? 'bg-green-100 text-green-800' :
              task.expired ? 'bg-gray-100 text-gray-800' : 'bg-yellow-100 text-yellow-800'
            }`}>
              {task.status === 'completed' ? 'Completed' : task.expired ? 'Expired' : 'Pending'}
            </span>
          </div>

          {task.description && (
            <div className="mb-6">
              <h3 className="text-sm font-medium text-gray-500 mb-2">Description</h3>
              <p className="text-gray-700">{task.description}</p>
            </div>
          )}

          <div className="grid grid-cols-2 gap-6 mb-6">
            <div>
              <h3 className="text-sm font-medium text-gray-500 mb-2">Start Time</h3>
              <p className="text-gray-900">{formatDateTime(task.start_time)}</p>
            </div>
            <div>
              <h3 className="text-sm font-medium text-gray-500 mb-2">End Time</h3>
              <p className="text-gray-900">{formatDateTime(task.end_time)}</p>
            </div>
          </div>

          <div className="mb-6">
            <h3 className="text-sm font-medium text-gray-500 mb-2">Duration</h3>
            <p className="text-gray-900">{task.duration_minutes} minutes</p>
          </div>

          {task.user && (
            <div>
              <h3 className="text-sm font-medium text-gray-500 mb-2">Assigned To</h3>
              <p className="text-gray-900">{task.user.name} ({task.user.email_address})</p>
            </div>
          )}
        </div>
      </div>
    </Layout>
  )
}
