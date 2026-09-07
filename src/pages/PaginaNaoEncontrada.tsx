import { Link } from 'react-router-dom'

export function PaginaNaoEncontrada() {
  return (
    <main className="flex min-h-screen flex-col items-center justify-center gap-4 p-6 text-center">
      <h1 className="font-titulo text-2xl text-tinta">Página não encontrada</h1>
      <p className="text-tinta-2">O endereço acessado não existe.</p>
      <Link to="/painel" className="font-corpo text-mata underline">
        Voltar ao painel
      </Link>
    </main>
  )
}
