import { readFileSync } from 'node:fs'
import { spawnSync } from 'node:child_process'
import { join } from 'node:path'

const docker = process.platform === 'win32'
  ? join(process.env.LOCALAPPDATA, 'Programs/DockerDesktop/resources/bin/docker.exe')
  : 'docker'
const result = spawnSync(docker, [
  '--host', process.platform === 'win32' ? 'npipe:////./pipe/docker_engine' : 'unix:///var/run/docker.sock',
  'exec', '-i', 'supabase_db_PinarTrip', 'psql', '-X', '-1', '-v', 'ON_ERROR_STOP=1', '-U', 'postgres', '-d', 'postgres',
], {input: readFileSync(new URL('../supabase/seed.sql', import.meta.url)), stdio: ['pipe','inherit','inherit']})
if (result.error) throw result.error
process.exitCode = result.status ?? 1
