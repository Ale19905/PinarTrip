import { execFileSync } from 'node:child_process'
import { existsSync } from 'node:fs'
import { join } from 'node:path'

const { ANDROID_HOME, ANDROID_SDK_ROOT, LOCALAPPDATA } = process.env
const sdk = ANDROID_HOME || ANDROID_SDK_ROOT || (LOCALAPPDATA && join(LOCALAPPDATA, 'Android', 'Sdk'))
const binary = process.platform === 'win32' ? 'adb.exe' : 'adb'
const path = sdk && join(sdk, 'platform-tools', binary)
const adb = path && existsSync(path) ? path : binary
const port = 'tcp:54321'

function reverse(...args) {
  return execFileSync(adb, ['-d', 'reverse', ...args], { encoding: 'utf8' })
}

function connected() {
  return reverse('--list').split(/\r?\n/).some(line =>
    line.trim().split(/\s+/).slice(-2).join(' ') === port + ' ' + port)
}

try {
  if (!connected()) reverse('--no-rebind', port, port)
  if (!connected()) throw new Error('No se pudo verificar el reenvío.')
  console.log('Reenvío USB activo en el puerto 54321. Pulsa «Comprobar conexión» en PinarTrip.')
} catch (error) {
  console.error(error.message)
  console.error('Comprueba que haya un único teléfono USB autorizado y que el puerto 54321 esté disponible.')
  process.exitCode = 1
}
