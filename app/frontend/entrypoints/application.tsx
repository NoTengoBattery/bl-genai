import React from 'react'
import { createRoot } from 'react-dom/client'
import { createInertiaApp } from '@inertiajs/react'
import '../styles/application.css'

// Import all page components
const pages = import.meta.glob('../pages/**/*.tsx', { eager: true })

createInertiaApp({
  resolve: (name) => {
    const page = pages[`../pages/${name}.tsx`]
    if (!page) {
      throw new Error(`Page not found: ${name}`)
    }
    return page.default
  },
  setup({ el, App, props }) {
    // Mount the Inertia app to the DOM
    createRoot(el).render(<App {...props} />)
  },
})
  .then(() => {
    console.log("Inertia mounted successfully")
  })
  .catch((error) => {
    console.error("Inertia bootstrap failed", error)
    const el = document.getElementById("app")
    if (el) {
      el.innerHTML = `<pre style="white-space:pre-wrap;color:#b91c1c;background:#fee2e2;padding:12px;border-radius:8px">${error?.stack || error}</pre>`
    }
  })
