import React, { useState } from 'react'
import { router } from '@inertiajs/react'
import Layout from '../../components/Layout'
import TaskCard from '../../components/TaskCard'
import TaskForm from '../../components/TaskForm'
import StatsTable from '../../components/StatsTable'
import type { Task, UserMinimal, EmployeeWithStats, Filters } from '../../types'

interface ManagerDashboardProps {
  employees: UserMinimal[]
  employee_stats: EmployeeWithStats[]
  tasks: Task[]
  filters: Filters
}

export default function Manager({ employees, employee_stats, tasks, filters }: ManagerDashboardProps) {
  const [showTaskForm, setShowTaskForm] = useState(false)
  const [dateFilters, setDateFilters] = useState({
    start_date: filters.start_date || '',
    end_date: filters.end_date || '',
    user_id: filters.user_id || '',
  })

  const handleFilterChange = (e: React.ChangeEvent<HTMLInputElement | HTMLSelectElement>) => {
    const { name, value } = e.target
    setDateFilters(prev => ({ ...prev, [name]: value }))
  }

  const applyFilters = () => {
    router.get('/dashboard/manager', dateFilters, { preserveState: true })
  }

  const clearFilters = () => {
    setDateFilters({ start_date: '', end_date: '', user_id: '' })
    router.get('/dashboard/manager', {}, { preserveState: true })
  }

  // Separate tasks by status
  const pendingTasks = tasks.filter(t => t.status === 'pending' && !t.expired)
  const expiredTasks = tasks.filter(t => t.status === 'pending' && t.expired)
  const completedTasks = tasks.filter(t => t.status === 'completed')

  return (
    <Layout>
      <div className="space-y-8">
        {/* Header */}
        <div className="flex justify-between items-center">
          <div>
            <h1 className="text-2xl font-bold text-gray-900">Manager Dashboard</h1>
            <p className="text-gray-500 mt-1">Monitor team performance and assign tasks</p>
          </div>
          <button
            onClick={() => setShowTaskForm(true)}
            className="px-4 py-2 bg-indigo-600 text-white rounded-lg hover:bg-indigo-700 transition-colors flex items-center"
          >
            <svg className="w-5 h-5 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 4v16m8-8H4" />
            </svg>
            Create Task
          </button>
        </div>

        {/* Employee Stats Table */}
        <div className="bg-white rounded-xl shadow-sm border border-gray-200 overflow-hidden">
          <div className="px-6 py-4 border-b border-gray-200">
            <h2 className="text-lg font-semibold text-gray-900">Employee Performance</h2>
          </div>
          <StatsTable employeeStats={employee_stats} />
        </div>

        {/* Filters */}
        <div className="bg-white rounded-xl shadow-sm border border-gray-200 p-6">
          <h2 className="text-lg font-semibold text-gray-900 mb-4">Filter Tasks</h2>
          <div className="grid grid-cols-1 md:grid-cols-4 gap-4">
            <div>
              <label className="block text-sm font-medium text-gray-700 mb-1">Start Date</label>
              <input
                type="datetime-local"
                name="start_date"
                value={dateFilters.start_date}
                onChange={handleFilterChange}
                className="w-full rounded-md border-gray-300 shadow-sm focus:border-indigo-500 focus:ring-indigo-500 text-sm"
              />
            </div>
            <div>
              <label className="block text-sm font-medium text-gray-700 mb-1">End Date</label>
              <input
                type="datetime-local"
                name="end_date"
                value={dateFilters.end_date}
                onChange={handleFilterChange}
                className="w-full rounded-md border-gray-300 shadow-sm focus:border-indigo-500 focus:ring-indigo-500 text-sm"
              />
            </div>
            <div>
              <label className="block text-sm font-medium text-gray-700 mb-1">Employee</label>
              <select
                name="user_id"
                value={dateFilters.user_id}
                onChange={handleFilterChange}
                className="w-full rounded-md border-gray-300 shadow-sm focus:border-indigo-500 focus:ring-indigo-500 text-sm"
              >
                <option value="">All Employees</option>
                {employees.map(emp => (
                  <option key={emp.id} value={emp.id}>{emp.name}</option>
                ))}
              </select>
            </div>
            <div className="flex items-end space-x-2">
              <button
                onClick={applyFilters}
                className="px-4 py-2 bg-indigo-600 text-white rounded-md hover:bg-indigo-700 text-sm"
              >
                Apply
              </button>
              <button
                onClick={clearFilters}
                className="px-4 py-2 bg-gray-200 text-gray-700 rounded-md hover:bg-gray-300 text-sm"
              >
                Clear
              </button>
            </div>
          </div>
        </div>

        {/* Task Sections */}
        <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
          {/* Pending Tasks */}
          <div className="bg-white rounded-xl shadow-sm border border-gray-200 p-6">
            <h3 className="text-lg font-semibold text-gray-900 mb-4 flex items-center">
              <span className="w-3 h-3 bg-yellow-400 rounded-full mr-2"></span>
              Pending ({pendingTasks.length})
            </h3>
            <div className="space-y-4 max-h-96 overflow-y-auto">
              {pendingTasks.map(task => (
                <TaskCard key={task.id} task={task} showUser showCompleteButton={false} />
              ))}
              {pendingTasks.length === 0 && (
                <p className="text-gray-500 text-sm text-center py-4">No pending tasks</p>
              )}
            </div>
          </div>

          {/* Overdue Tasks */}
          <div className="bg-white rounded-xl shadow-sm border border-red-200 p-6">
            <h3 className="text-lg font-semibold text-red-700 mb-4 flex items-center">
              <span className="w-3 h-3 bg-red-400 rounded-full mr-2"></span>
              Overdue ({expiredTasks.length})
            </h3>
            <div className="space-y-4 max-h-96 overflow-y-auto">
              {expiredTasks.map(task => (
                <TaskCard key={task.id} task={task} showUser showCompleteButton={false} />
              ))}
              {expiredTasks.length === 0 && (
                <p className="text-gray-500 text-sm text-center py-4">No overdue tasks</p>
              )}
            </div>
          </div>

          {/* Completed Tasks */}
          <div className="bg-white rounded-xl shadow-sm border border-green-200 p-6">
            <h3 className="text-lg font-semibold text-green-700 mb-4 flex items-center">
              <span className="w-3 h-3 bg-green-400 rounded-full mr-2"></span>
              Completed ({completedTasks.length})
            </h3>
            <div className="space-y-4 max-h-96 overflow-y-auto">
              {completedTasks.map(task => (
                <TaskCard key={task.id} task={task} showUser showCompleteButton={false} />
              ))}
              {completedTasks.length === 0 && (
                <p className="text-gray-500 text-sm text-center py-4">No completed tasks</p>
              )}
            </div>
          </div>
        </div>
      </div>

      {/* Task Creation Modal */}
      {showTaskForm && (
        <div className="fixed inset-0 bg-black/50 flex items-center justify-center z-50">
          <div className="bg-white rounded-xl shadow-xl max-w-lg w-full mx-4 p-6">
            <div className="flex justify-between items-center mb-6">
              <h2 className="text-xl font-semibold text-gray-900">Create New Task</h2>
              <button
                onClick={() => setShowTaskForm(false)}
                className="text-gray-400 hover:text-gray-600"
              >
                <svg className="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M6 18L18 6M6 6l12 12" />
                </svg>
              </button>
            </div>
            <TaskForm employees={employees} onClose={() => setShowTaskForm(false)} />
          </div>
        </div>
      )}
    </Layout>
  )
}
