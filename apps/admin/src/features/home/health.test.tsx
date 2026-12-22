import { afterEach, expect, test, vi } from 'vitest'
import { renderToStaticMarkup } from 'react-dom/server'
import { QueryClient, QueryClientProvider } from '@tanstack/react-query'
import { Home } from './Home'
import { checkBackend } from './health'

afterEach(() => { vi.unstubAllGlobals() })

test('muestra la identidad del panel', () => {
  const html = renderToStaticMarkup(
    <QueryClientProvider client={new QueryClient()}><Home /></QueryClientProvider>
  )
  expect(html).toContain('PinarTrip')
  expect(html).toContain('Administración')
})

test('rechaza destinos externos antes de enviar la clave', async () => {
  await expect(checkBackend('https://example.com', 'sb_publishable_test')).rejects.toThrow('configuración')
})

test('valida el esquema de PostgREST', async () => {
  vi.stubGlobal('fetch', vi.fn()
    .mockResolvedValueOnce(Response.json({paths:{}}))
    .mockResolvedValueOnce(Response.json({})))
  const probe = () => checkBackend('http://127.0.0.1:54321','sb_publishable_test')
  await expect(probe()).resolves.toBe(true)
  await expect(probe()).rejects.toThrow('Respuesta inesperada')
})
