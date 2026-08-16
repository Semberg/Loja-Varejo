import { useParams } from 'react-router-dom'

export function PaginaVitrine() {
  const { slugLoja } = useParams<{ slugLoja: string }>()

  return (
    <main className="flex min-h-screen items-center justify-center p-6 text-center">
      <div>
        <h1 className="font-titulo text-2xl text-tinta">Vitrine em construção</h1>
        <p className="mt-2 text-tinta-2">Loja: {slugLoja}</p>
      </div>
    </main>
  )
}
