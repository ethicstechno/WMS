import { createRoot } from 'react-dom/client'
import './index.css'
import App from './App.tsx'
import { appConfig, loadConfig } from './common/appConfig'

async function startApp() {
  await loadConfig()
  if (appConfig.appName) {
    document.title = `WMS — ${appConfig.appName}`
  }
  createRoot(document.getElementById('root')!).render(<App />)
}

startApp()
