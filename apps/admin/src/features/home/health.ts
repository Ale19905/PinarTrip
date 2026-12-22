export function backendConfig(
  url = import.meta.env.VITE_SUPABASE_URL,
  key = import.meta.env.VITE_SUPABASE_PUBLISHABLE_KEY,
) {
  if (!/^http:\/\/(localhost|127\.0\.0\.1)(:\d+)?\/?$/.test(url) ||
      !key?.startsWith('sb_publishable_')) {
    throw new Error('Revisa la configuración local')
  }
  return { url, key }
}

export async function checkBackend(endpoint?: string, publishable?: string) {
  const { url, key } = backendConfig(endpoint, publishable)
  const response = await fetch(new URL('/rest/v1/', url), {
    headers: { apikey: key },
    signal: AbortSignal.timeout(5000),
    redirect: 'error',
    cache: 'no-store',
  })
  const schema = response.ok && await response.json()
  if (!schema?.paths || typeof schema.paths !== 'object' || Array.isArray(schema.paths)) {
    throw new Error('Respuesta inesperada')
  }
  return true
}
