// Base desechable sin datos del usuario. Solo copia las definiciones de Auth.
import { execFileSync } from 'node:child_process'
import { readFileSync, readdirSync } from 'node:fs'
import { randomUUID } from 'node:crypto'
import { join } from 'node:path'

const db = 'verify_' + randomUUID().replaceAll('-', '')
const docker = process.platform === 'win32'
  ? join(process.env.LOCALAPPDATA, 'Programs/DockerDesktop/resources/bin/docker.exe')
  : 'docker'
function run(args, input) {
  return execFileSync(docker, [
    '--host', process.platform === 'win32' ? 'npipe:////./pipe/docker_engine' : 'unix:///var/run/docker.sock',
    'exec','-i','supabase_db_PinarTrip',...args,
  ],{encoding:'utf8', input})
}
const auth = run(['pg_dump','-U','postgres','--no-owner','--no-acl','--schema-only','--schema=auth','postgres'])
  .split('\n').filter(line => !line.startsWith('CREATE TRIGGER trip_')).join('\n')
run(['createdb','-U','postgres','-T','template0',db])
try {
  const sql = input => run(['psql','-X','-U','supabase_admin','-d',db,'-v','ON_ERROR_STOP=1'],input)
  sql(auth)
  sql('grant usage on schema auth to anon, authenticated; grant execute on function auth.uid() to authenticated;')
  sql('create schema extensions; create extension pgcrypto with schema extensions;')
  for(const file of readdirSync('supabase/migrations').filter(f=>f.endsWith('.sql')).sort()){
    sql(readFileSync('supabase/migrations/'+file))
    console.log(file)
  }
  sql('grant usage on schema extensions to anon, authenticated;')
  const seed = readFileSync('supabase/seed.sql')
  sql(seed)
  sql(seed)
  const counts=sql('select count(*) from auth.users; select count(*) from public.vehicles;')
  console.log(counts)
  const result=sql(readFileSync('supabase/tests/database/accounts.test.sql'))
  if(result.includes('not ok') || !result.includes('1..26')) throw new Error(result)
  console.log('Seed doble y permisos verificados')
} finally {
  run(['dropdb','-U','postgres',db])
}
