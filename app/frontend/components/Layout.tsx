import React, { ReactNode } from 'react'
import { usePage, Link, router } from '@inertiajs/react'
import type { PageProps } from '../types'

interface LayoutProps {
  children: ReactNode
}

export default function Layout({ children }: LayoutProps) {
  const { auth, flash } = usePage<PageProps>().props

  const handleLogout = () => {
    router.delete('/logout')
  }

  return (
    <div className="min-h-screen bg-gray-50">
      {/* Navigation */}
      <nav className="bg-white shadow-sm border-b border-gray-200">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="flex justify-between h-16">
            <div className="flex items-center">
              <Link href="/" className="flex items-center">
                <span className="text-xl font-bold text-indigo-600">Executive Flow</span>
              </Link>
              
              {auth.user && (
                <div className="ml-10 flex items-center space-x-4">
                  {auth.user.role === 'manager' ? (
                    <>
                      <Link 
                        href="/dashboard/manager" 
                        className="text-gray-700 hover:text-indigo-600 px-3 py-2 rounded-md text-sm font-medium"
                      >
                        Dashboard
                      </Link>
                      <Link 
                        href="/users" 
                        className="text-gray-700 hover:text-indigo-600 px-3 py-2 rounded-md text-sm font-medium"
                      >
                        Employees
                      </Link>
                      <Link 
                        href="/tasks" 
                        className="text-gray-700 hover:text-indigo-600 px-3 py-2 rounded-md text-sm font-medium"
                      >
                        All Tasks
                      </Link>
                    </>
                  ) : (
                    <Link 
                      href="/dashboard/employee" 
                      className="text-gray-700 hover:text-indigo-600 px-3 py-2 rounded-md text-sm font-medium"
                    >
                      My Tasks
                    </Link>
                  )}
                </div>
              )}
            </div>

            <div className="flex items-center">
              {auth.user ? (
                <div className="flex items-center space-x-4">
                  <span className="text-sm text-gray-600">
                    {auth.user.name}
                    <span className="ml-2 px-2 py-1 text-xs font-medium rounded-full bg-indigo-100 text-indigo-800 capitalize">
                      {auth.user.role}
                    </span>
                  </span>
                  <button
                    onClick={handleLogout}
                    className="text-gray-700 hover:text-red-600 px-3 py-2 rounded-md text-sm font-medium"
                  >
                    Logout
                  </button>
                </div>
              ) : (
                <Link 
                  href="/login" 
                  className="text-gray-700 hover:text-indigo-600 px-3 py-2 rounded-md text-sm font-medium"
                >
                  Login
                </Link>
              )}
            </div>
          </div>
        </div>
      </nav>

      {/* Flash Messages */}
      {(flash.success || flash.notice) && (
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 mt-4">
          <div className="bg-green-50 border border-green-200 text-green-700 px-4 py-3 rounded-md">
            {flash.success || flash.notice}
          </div>
        </div>
      )}
      
      {(flash.error || flash.alert) && (
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 mt-4">
          <div className="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded-md">
            {flash.error || flash.alert}
          </div>
        </div>
      )}

      {/* Main Content */}
      <main className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        {children}
      </main>
    </div>
  )
}
