import { useQuery } from '@tanstack/react-query'
import { Card } from '@/components/ui/card'
import { Administration } from './Administration'
import { checkBackend } from './health'

export function Home() {
  const query = useQuery({
    queryKey: ['local-health'], queryFn: () => checkBackend(), retry: false,
  })
  const status = query.isPaused ? 'Sin conexión'
    : query.isFetching ? 'Comprobando conexión…'
    : query.isError ? (query.error.message === 'Revisa la configuración local'
      ? query.error.message : 'Sin conexión con Supabase')
    : 'Última comprobación correcta'

  return (
    <main className="grid min-h-dvh place-items-center bg-background p-5 text-foreground">
      <div className="w-full max-w-3xl">
        <p className="mb-8 text-3xl font-bold tracking-tight text-primary">PinarTrip</p>
        <Card className="sm:p-10">
          <div>
            <p className="text-sm font-semibold text-accent">Pinar del Río · Prototipo local</p>
            <h1 className="mt-2 text-2xl font-bold tracking-tight sm:text-4xl">Administración</h1>
          </div>
          <Administration />
          <div className="border-t border-border pt-5">
            <h2 className="font-semibold">Servidor local</h2>
            <p role="status">{status}</p>
          </div>
          <button type="button" disabled={query.isFetching || query.isPaused}
            onClick={() => void query.refetch()}
            className="min-h-12 cursor-pointer rounded-lg bg-primary px-5 font-semibold text-primary-foreground hover:opacity-90 disabled:cursor-wait">
            Comprobar conexión
          </button>
        </Card>
      </div>
    </main>
  )
}
