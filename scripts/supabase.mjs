import { existsSync } from 'node:fs'
import { delimiter, join } from 'node:path'
import { spawnSync } from 'node:child_process'

// Docker Desktop instalado por usuario puede quedar fuera del PATH de la terminal.
if (process.platform === 'win32' && process.env.LOCALAPPDATA) {
  const bin = join(process.env.LOCALAPPDATA, 'Programs', 'DockerDesktop', 'resources', 'bin')
  if (existsSync(join(bin, 'docker.exe'))) {
    process.env.PATH = [process.env.PATH, bin].join(delimiter)
  }
}

const args = process.argv.slice(2)

const result = spawnSync(process.execPath, [
  'node_modules/supabase/dist/supabase.js', ...args,
], { stdio: 'inherit' })
if (result.error) throw result.error
process.exitCode = result.status ?? 1
