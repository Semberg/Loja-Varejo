import { createBrowserRouter } from 'react-router-dom'
import { PaginaVitrine } from './pages/vitrine/PaginaVitrine'
import { PaginaPainel } from './pages/painel/PaginaPainel'
import { PaginaNaoEncontrada } from './pages/PaginaNaoEncontrada'

export const roteador = createBrowserRouter([
  {
    path: '/painel/*',
    element: <PaginaPainel />,
  },
  {
    path: '/:slugLoja',
    element: <PaginaVitrine />,
  },
  {
    path: '*',
    element: <PaginaNaoEncontrada />,
  },
])
