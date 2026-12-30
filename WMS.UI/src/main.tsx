import { createRoot } from 'react-dom/client'
import './index.css'
import App from './App.tsx'
import { loadConfig } from './common/appConfig'

async function startApp() {
  const config = await loadConfig()
  if (config.appName) {
    document.title = `WMS — ${config.appName}`
  }
  createRoot(document.getElementById('root')!).render(<App />)
}

startApp()
