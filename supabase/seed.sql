-- Solo en la demo local. No modifica cuentas ni decisiones existentes.
insert into public.vehicle_categories(code,label,capacity) values
 ('auto','Automóvil',4),('electric_motorcycle','Moto eléctrica',1),
 ('motorcycle','Moto de combustión',1),('electric_tricycle','Triciclo eléctrico',3),
 ('tricycle','Triciclo de combustión',3),('minivan','Miniván',7)
on conflict(code) do nothing;

do $$
declare
  i int;
  uid uuid;
  login text;
  kind text;
  meta jsonb;
  state public.review_status;
begin
  for i in 1..6 loop
    uid := ('20261222-0000-4000-8000-00000000000'||i)::uuid;
    login := case when i=6 then 'admin@example.com' else '535000000'||i||'@mobile.example.com' end;
    kind := case when i<3 then 'passenger' when i<6 then 'driver' else 'admin' end;
    meta := jsonb_build_object('first_name',(array['Luna','Sol','Pino','Cedro','Palma','Admin'])[i],
      'last_name','Demo','kind',kind,'email_verified',true,'sub',uid);
    if exists(select from auth.users where id=uid and email=login) then continue; end if;
    insert into auth.users(instance_id,id,aud,role,email,encrypted_password,email_confirmed_at,
      raw_app_meta_data,raw_user_meta_data,created_at,updated_at,confirmation_token,
      recovery_token,email_change_token_new,email_change)
    values('00000000-0000-0000-0000-000000000000',uid,'authenticated','authenticated',login,
      extensions.crypt('PinarDemo!26',extensions.gen_salt('bf')),now(),
      jsonb_build_object('provider','email','providers',array['email'],'seed_admin',case when i=6 then 'yes' else 'no' end),
      meta,now(),now(),'','','','');
    insert into auth.identities(provider_id,user_id,identity_data,provider,created_at,updated_at)
      values(uid::text,uid,meta||jsonb_build_object('email',login),'email',now(),now());
    if kind='driver' then
      state := (array['approved','pending','suspended'])[i-2]::public.review_status;
      update public.drivers set status=state where profile_id=uid;
      insert into public.vehicles(driver_id,category_id,plate,make,model,color,capacity,status)
        select uid,id,'DEMO'||i,'Demo','Serie '||i,'Verde',capacity,state
        from public.vehicle_categories where code=(array['auto','minivan','tricycle'])[i-2];
    end if;
  end loop;
end $$;
