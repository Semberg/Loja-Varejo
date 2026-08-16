import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'
import './index.css'
import { App } from './App.tsx'

const elementoRaiz = document.getElementById('root')

if (!elementoRaiz) {
  throw new Error('Elemento #root não encontrado em index.html.')
}

createRoot(elementoRaiz).render(
  <StrictMode>
    <App />
  </StrictMode>,
)
