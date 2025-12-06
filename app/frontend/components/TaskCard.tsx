import React from 'react'
import { router } from '@inertiajs/react'
import type { Task } from '../types'

interface TaskCardProps {
  task: Task
  showUser?: boolean
  showCompleteButton?: boolean
}

export default function TaskCard({ task, showUser = false, showCompleteButton = true }: TaskCardProps) {
  const formatDateTime = (dateString: string) => {
    const date = new Date(dateString)
    return date.toLocaleString('en-US', {
      month: 'short',
      day: 'numeric',
      hour: '2-digit',
      minute: '2-digit',
    })
  }

  const formatDuration = (minutes: number) => {
    if (minutes < 60) return `${minutes}m`
    const hours = Math.floor(minutes / 60)
    const mins = minutes % 60
    return mins > 0 ? `${hours}h ${mins}m` : `${hours}h`
  }

  const handleComplete = () => {
    router.patch(`/tasks/${task.id}/complete`)
  }

  const getStatusBadge = () => {
    if (task.status === 'completed') {
      return (
        <span className="px-2.5 py-0.5 rounded-full text-xs font-medium bg-green-100 text-green-800">
          Completed
        </span>
      )
    }
    if (task.expired) {
      return (
        <span className="px-2.5 py-0.5 rounded-full text-xs font-medium bg-gray-100 text-gray-800">
          Missed / Locked
        </span>
      )
    }
    return (
      <span className="px-2.5 py-0.5 rounded-full text-xs font-medium bg-yellow-100 text-yellow-800">
        Pending
      </span>
    )
  }

  const cardStyles = task.expired && task.status === 'pending'
    ? 'bg-gray-50 border-gray-300 opacity-75'
    : task.status === 'completed'
    ? 'bg-green-50 border-green-200'
    : 'bg-white border-gray-200 hover:border-indigo-300'

  return (
    <div className={`rounded-lg border-2 p-4 shadow-sm transition-all ${cardStyles}`}>
      <div className="flex justify-between items-start mb-3">
        <div className="flex-1">
          <h3 className={`text-lg font-semibold ${task.expired && task.status === 'pending' ? 'text-gray-500' : 'text-gray-900'}`}>
            {task.title}
          </h3>
          {showUser && task.user && (
            <p className="text-sm text-gray-500 mt-1">
              Assigned to: <span className="font-medium">{task.user.name}</span>
            </p>
          )}
        </div>
        {getStatusBadge()}
      </div>

      {task.description && (
        <p className={`text-sm mb-3 ${task.expired && task.status === 'pending' ? 'text-gray-400' : 'text-gray-600'}`}>
          {task.description}
        </p>
      )}

      <div className="flex items-center justify-between text-sm">
        <div className="flex items-center space-x-4 text-gray-500">
          <div className="flex items-center">
            <svg className="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z" />
            </svg>
            {formatDateTime(task.start_time)} - {formatDateTime(task.end_time)}
          </div>
          <div className="flex items-center">
            <svg className="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M13 10V3L4 14h7v7l9-11h-7z" />
            </svg>
            {formatDuration(task.duration_minutes)}
          </div>
        </div>

        {showCompleteButton && task.status === 'pending' && (
          <button
            onClick={handleComplete}
            disabled={!task.can_complete}
            className={`px-4 py-2 rounded-md text-sm font-medium transition-colors ${
              task.can_complete
                ? 'bg-indigo-600 text-white hover:bg-indigo-700'
                : 'bg-gray-300 text-gray-500 cursor-not-allowed'
            }`}
            title={!task.can_complete ? 'This task is expired and cannot be completed. Contact your manager.' : 'Mark as complete'}
          >
            {task.can_complete ? 'Complete' : 'Locked'}
          </button>
        )}
      </div>

      {task.expired && task.status === 'pending' && (
        <div className="mt-3 pt-3 border-t border-gray-200">
          <p className="text-xs text-gray-500 italic">
            ⚠️ This task has expired. Contact your manager to reschedule.
          </p>
        </div>
      )}
    </div>
  )
}
