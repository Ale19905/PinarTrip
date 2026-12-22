import { useEffect, useState, type FormEvent } from 'react'
import { createClient, type SupabaseClient } from '@supabase/supabase-js'
import { useQuery } from '@tanstack/react-query'
import { backendConfig } from './health'

function connect() {
  try {
    const { url, key } = backendConfig()
    return createClient(url, key, { auth: { detectSessionInUrl: false } })
  } catch { return null }
}
const api = connect()

export function Administration() {
  return api ? <Access db={api} /> : <p>Revisa la configuración local</p>
}

function Access({ db }: { db: SupabaseClient }) {
  const [uid, setUid] = useState<string | null>()
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  useEffect(() => {
    const { data } = db.auth.onAuthStateChange((_, session) => {
      setUid(session?.user.id ?? null)
    })
    return () => data.subscription.unsubscribe()
  }, [db])

  async function authenticate(form?: FormData) {
    setBusy(true)
    setError('')
    try {
      const result = form ? await db.auth.signInWithPassword({
        email: String(form.get('email')).trim(), password: String(form.get('password')),
      }) : await db.auth.signOut({ scope: 'local' })
      if (result.error) throw result.error
    } catch {
      setError(form ? 'Revisa el correo, la contraseña y la conexión.' : 'No se confirmó el cierre. Reintenta.')
    } finally { setBusy(false) }
  }
  if (uid === undefined) return <p>Restaurando sesión…</p>
  return <section className="accounts">
    {error && <p role="alert">{error}</p>}
    {uid ? <>
      <button disabled={busy} onClick={() => void authenticate()}>Cerrar sesión</button>
      <Panel db={db} uid={uid} key={uid} />
    </> : <form onSubmit={event => {
      event.preventDefault()
      void authenticate(new FormData(event.currentTarget))
    }}>
      <label>Correo electrónico<input name="email" type="email" autoComplete="username" required /></label>
      <label>Contraseña<input name="password" type="password" autoComplete="current-password" required /></label>
      <button disabled={busy}>{busy ? 'Entrando…' : 'Iniciar sesión'}</button>
    </form>}
  </section>
}

type Category = {id: string, code: string, label: string, capacity: number, active: boolean}
type Review = 'approved' | 'rejected' | 'suspended' | 'pending'
type Vehicle = {id: string, plate: string, make: string, model: string, color: string,
  capacity: number, category_id: string, status: Review}
type Person = {id: string, first_name: string, last_name: string, phone: string, active: boolean,
  passengers: {profile_id: string} | null, drivers: {status: Review, vehicles: Vehicle[]} | null}

async function snapshot(db: SupabaseClient, uid: string) {
  const { data, error } = await db.auth.getUser()
  if (error || data.user.id !== uid) throw new Error('session')
  const role = await db.from('user_roles').select('role, profiles!inner(active)')
    .eq('user_id', uid).eq('profiles.active', true).maybeSingle().throwOnError()
  if (role.data?.role !== 'admin') return null
  const people = await db.from('profiles').select(
    'id, first_name, last_name, phone, active, passengers(profile_id), drivers(status, vehicles(*))'
  ).order('last_name').returns<Person[]>().throwOnError()
  const categories = await db.from('vehicle_categories').select().order('label').returns<Category[]>().throwOnError()
  return { people: people.data, categories: categories.data }
}

const states = { approved: 'Aprobado', rejected: 'Rechazado', suspended: 'Suspendido', pending: 'Pendiente' }
function Panel({ db, uid }: { db: SupabaseClient, uid: string }) {
  const [tab, setTab] = useState('Conductores')
  const [busy, setBusy] = useState(false)
  const [notice, setNotice] = useState('')
  const query = useQuery({
    queryKey: ['accounts', uid], queryFn: () => snapshot(db, uid),
    gcTime: 0, retry: false, refetchInterval: 60000,
  })
  async function save(action: PromiseLike<unknown>, form?: HTMLFormElement) {
    setBusy(true)
    setNotice('')
    try {
      await action
      form?.reset()
      await query.refetch({throwOnError:true})
      setNotice('Cambios guardados')
    } catch { setNotice('No se pudo confirmar. Actualiza y revisa los datos o permisos.') }
    finally { setBusy(false) }
  }
  function review(entity: string, target: string, status: Review) {
    return <div className="flex flex-wrap items-center gap-2">
      <strong>{states[status]}</strong>
      {([['approved','Aprobar'],['rejected','Rechazar'],['suspended','Suspender']]).map(([decision,label]) =>
        decision !== status && <button key={decision} onClick={() =>
          void save(db.rpc('review_account',{entity,target,decision}).throwOnError())}>{label}</button>)}
    </div>
  }
  function categoryForm(category?: Category) {
    function submit(e: FormEvent<HTMLFormElement>) {
      e.preventDefault()
      const form = new FormData(e.currentTarget)
      const fields = {label: String(form.get('label')).trim(),capacity:Number(form.get('capacity'))}
      const table = db.from('vehicle_categories')
      const command = category
        ? table.update({...fields,active:form.has('active')}).eq('id', category.id)
        : table.insert({...fields,code:form.get('code')})
      void save(command.select('id').single().throwOnError(), category ? undefined : e.currentTarget)
    }
    return <form key={category?.id ?? 'new'} onSubmit={submit}>
      {category ? <strong>{category.code}</strong> :
        <label>Código nuevo<input name="code" required pattern="[a-z0-9_]{1,40}" placeholder="Ej. auto" /></label>}
      <label>Categoría<input name="label" required maxLength={100} defaultValue={category?.label} /></label>
      <label>Capacidad<input type="number" name="capacity" min={1} max={32767} required defaultValue={category?.capacity} /></label>
      {category && <label><input name="active" type="checkbox" defaultChecked={category.active} /> Activa</label>}
      <button>{category ? 'Guardar' : 'Crear categoría'}</button>
    </form>
  }
  if (query.isPaused || query.isError) return <p>Sin conexión o sesión caducada. <button onClick={() => void query.refetch()}>Reintentar</button></p>
  if (query.isPending) return <p>Verificando permisos…</p>
  if (!query.data) return <p role="alert">Acceso restringido a administradores activos.</p>
  const { people, categories } = query.data
  const rows = people.filter(p => tab === 'Conductores' ? p.drivers : p.passengers)
  return <fieldset disabled={busy}>
    <nav className="flex flex-wrap gap-2">
      {['Conductores','Pasajeros','Categorías'].map(t =>
        <button key={t} aria-pressed={tab===t} onClick={() => {setTab(t); setNotice('')}}>{t}</button>)}
      <button onClick={() => void query.refetch()}>Actualizar</button>
    </nav>
    <p role="status">{busy || query.isFetching ? 'Actualizando…' : notice}</p>
    {tab==='Categorías' ? <>{categoryForm()}{categories.map(categoryForm)}</> :
      rows.length===0 ? <p>Sin registros</p> : rows.map(p => <article key={p.id}>
        <h2>{p.first_name} {p.last_name}</h2>
        <p>{p.phone} · Cuenta {p.active ? 'activa' : 'suspendida'}</p>
        {p.drivers && <>
          {review('driver',p.id,p.drivers.status)}
          {!p.drivers.vehicles.length && <p>Sin vehículos</p>}
          {p.drivers.vehicles.map(v => <div key={v.id} className="mt-3 border-l-2 border-primary pl-3">
            <p>{v.plate} · {v.make} {v.model} · {v.color}</p>
            <p>{categories.find(c => c.id===v.category_id)?.label} · {v.capacity} plazas</p>
            {review('vehicle',v.id,v.status)}
          </div>)}
        </>}
      </article>)}
  </fieldset>
}
