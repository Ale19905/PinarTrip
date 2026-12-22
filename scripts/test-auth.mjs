import { createClient } from '@supabase/supabase-js'
import assert from 'node:assert/strict'
import { test } from 'node:test'
import { loadEnvFile } from 'node:process'

loadEnvFile()
const key = process.env.SUPABASE_PUBLISHABLE_KEY
assert.ok(key?.startsWith('sb_publishable_'))
const store = new Map()
const storage = {
  getItem: k => store.get(k) ?? null,
  setItem: (k,v) => store.set(k,v),
  removeItem: k => store.delete(k),
}
const client = () => createClient('http://127.0.0.1:54321',key,{
  auth:{storage,autoRefreshToken:false,detectSessionInUrl:false},
})
const password = 'PinarDemo!26'
for(let i=1;i<=6;i++) {
  test('Acceso, restauración y salida de demo '+i, async () => {
    const api = client()
    const email = i===6?'admin@example.com':('535000000'+i+'@mobile.example.com')
    const {data,error} = await api.auth.signInWithPassword({email,password})
    assert.ifError(error)
    const restored = client()
    assert.equal((await restored.auth.getUser()).data.user?.id,data.user.id)
    const roles = await restored.from('user_roles').select().eq('user_id',data.user.id).single()
    assert.ifError(roles.error)
    assert.equal(roles.data.role,i<3?'passenger':i<6?'driver':'admin')
    if (i===6) {
      const role = await restored.from('user_roles').select('role, profiles!inner(active)')
        .eq('user_id',data.user.id).eq('profiles.active',true).single()
      assert.ifError(role.error)
      assert.equal(role.data.role,'admin')
      const list = await restored.from('profiles').select(
        'id, first_name, last_name, phone, active, passengers(profile_id), drivers(status, vehicles(*))'
      )
      assert.ifError(list.error)
      assert.ok(list.data.some(row => row.drivers?.vehicles.length))
      assert.ok(list.data.some(row => row.passengers?.profile_id))
    }
    const profiles = await restored.from('profiles').select('id')
    assert.ifError(profiles.error)
    assert.ok(i===6 ? profiles.data.length>=6 : profiles.data.length===1)
    assert.ifError((await restored.auth.signOut({scope:'local'})).error)
    assert.equal((await client().auth.getSession()).data.session,null)
  })
}
test('Registro de pasajero con credencial temporal', async ()=>{
  const api=client()
  const email='53'+String(Date.now()).slice(-8)+'@mobile.example.com'
  const result=await api.auth.signUp({email,password:crypto.randomUUID(),
    options:{data:{kind:'passenger',first_name:'Pasajero',last_name:'Automático'}}})
  assert.ifError(result.error)
  const passenger=await api.from('passengers').select('profile_id').single()
  assert.ifError(passenger.error)
  assert.equal(passenger.data.profile_id,result.data.user.id)
  assert.ifError((await api.auth.signOut()).error)
})
test('Registro real de conductor pendiente con credencial temporal',async ()=>{
  const api=client()
  const email='53'+String(Date.now()).slice(-8)+'@mobile.example.com'
  const result=await api.auth.signUp({email,password:crypto.randomUUID(),
    options:{data:{kind:'driver',first_name:'Prueba',last_name:'Automática',role:'admin'}}})
  assert.ifError(result.error)
  const driver=await api.from('drivers').select('status').single()
  assert.ifError(driver.error)
  assert.equal(driver.data.status,'pending')
  assert.ok((await api.from('user_roles').update({role:'admin'}).eq('user_id',result.data.user.id)).error)
  assert.ifError((await api.auth.signOut()).error)
})
