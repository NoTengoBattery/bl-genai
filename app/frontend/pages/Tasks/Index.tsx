import React from 'react'
import Layout from '../../components/Layout'
import TaskCard from '../../components/TaskCard'
import type { Task, Filters } from '../../types'

interface TasksIndexProps {
  tasks: Task[]
  filters: Filters
}

export default function Index({ tasks, filters }: TasksIndexProps) {
  return (
    <Layout>
      <div className="space-y-6">
        <div>
          <h1 className="text-2xl font-bold text-gray-900">All Tasks</h1>
          <p className="text-gray-500 mt-1">View all tasks sorted by deadline (EEDF)</p>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
          {tasks.map(task => (
            <TaskCard key={task.id} task={task} showUser />
          ))}
        </div>

        {tasks.length === 0 && (
          <div className="text-center py-12 bg-white rounded-xl shadow-sm border border-gray-200">
            <p className="text-gray-500">No tasks found.</p>
          </div>
        )}
      </div>
    </Layout>
  )
}
