create schema trip_private;
create type public.review_status as enum ('pending','approved','rejected','suspended');
create domain public.short_text as text check (length(btrim(value)) between 1 and 100 and value ~ '[^[:space:]]');

create table public.profiles (
  id uuid primary key references auth.users on delete cascade,
  first_name public.short_text not null,
  last_name public.short_text not null,
  phone text unique check (phone ~ '^[+]53[0-9]{8}$'),
  active boolean not null default true
);
create table public.user_roles (
  user_id uuid primary key references public.profiles on delete cascade,
  role text not null check (role in ('passenger','driver','admin')),
  unique(user_id,role)
);
create table public.passengers (
  profile_id uuid primary key,
  role text generated always as ('passenger') stored,
  foreign key(profile_id,role) references public.user_roles(user_id,role) on delete cascade
);
create table public.drivers (
  profile_id uuid primary key,
  role text generated always as ('driver') stored,
  status public.review_status not null default 'pending',
  foreign key(profile_id,role) references public.user_roles(user_id,role) on delete cascade
);
create table public.vehicle_categories (
  id uuid primary key default gen_random_uuid(),
  code text unique not null check (code ~ '^[a-z0-9_]{1,40}$'),
  label public.short_text unique not null,
  capacity smallint not null check (capacity > 0),
  active boolean not null default true
);
create table public.vehicles (
  id uuid primary key default gen_random_uuid(),
  driver_id uuid not null default auth.uid() references public.drivers on delete cascade,
  category_id uuid not null references public.vehicle_categories,
  plate text not null unique check (plate ~ '^[A-Z0-9]{1,16}$'),
  make public.short_text not null,
  model public.short_text not null,
  color public.short_text not null,
  capacity smallint not null check (capacity > 0),
  status public.review_status not null default 'pending',
  unique(id,driver_id)
);
create index vehicles_driver on public.vehicles(driver_id);

-- Only synthetic text attachments in this prototype.
create table public.driver_documents (
  id uuid primary key default gen_random_uuid(),
  driver_id uuid not null references public.drivers on delete cascade,
  vehicle_id uuid,
  foreign key(vehicle_id,driver_id) references public.vehicles(id,driver_id) on delete cascade,
  kind text not null,
  check (case when vehicle_id is null then kind in ('photo','identity','license')
         else kind in ('permit','registration','vehicle_photo') end),
  file_name text generated always as (kind || '.txt') stored,
  content text generated always as ('DEMO - archivo ficticio - ' || kind) stored,
  status public.review_status not null default 'pending',
  expires_on date,
  unique nulls not distinct(driver_id,vehicle_id,kind)
);
create table public.review_events (
  id uuid primary key default gen_random_uuid(),
  actor uuid not null references public.profiles,
  entity text not null,
  target uuid not null,
  previous public.review_status not null,
  current_status public.review_status not null
);

create function trip_private.touch() returns trigger language plpgsql set search_path = '' as $$
begin
  new.updated_at := clock_timestamp();
  return new;
end $$;

do $$
declare t text;
begin
  foreach t in array array['profiles','user_roles','passengers','drivers','vehicle_categories','vehicles','driver_documents','review_events'] loop
    execute format('alter table public.%I add created_at timestamptz not null default now(),
      add updated_at timestamptz not null default now()',t);
    execute format('create trigger touch before update on public.%I for each row execute function trip_private.touch()',t);
    execute format('alter table public.%I enable row level security',t);
    execute format('revoke all on public.%I from public, anon, authenticated',t);
    execute format('grant select on public.%I to authenticated',t);
  end loop;
end $$;

create function trip_private.is_admin() returns boolean language sql stable security definer set search_path = '' as $$
  select exists(select from public.user_roles r join public.profiles p on p.id=r.user_id
    where r.user_id=auth.uid() and r.role='admin' and p.active)
$$;

create policy read_profiles on public.profiles for select to authenticated
  using (id = auth.uid() or trip_private.is_admin());
create policy read_user_roles on public.user_roles for select to authenticated
  using (user_id = auth.uid() or trip_private.is_admin());
create policy read_passengers on public.passengers for select to authenticated
  using (profile_id = auth.uid() or trip_private.is_admin());
create policy read_drivers on public.drivers for select to authenticated
  using (profile_id = auth.uid() or trip_private.is_admin());
create policy read_vehicle_categories on public.vehicle_categories for select to authenticated
  using (active or trip_private.is_admin());
create policy read_vehicles on public.vehicles for select to authenticated
  using (driver_id = auth.uid() or trip_private.is_admin());
create policy read_driver_documents on public.driver_documents for select to authenticated
  using (driver_id = auth.uid() or trip_private.is_admin());
create policy read_review_events on public.review_events for select to authenticated
  using (trip_private.is_admin());

grant update(first_name,last_name) on public.profiles to authenticated;
create policy own_name on public.profiles for update to authenticated
  using (id=auth.uid() and active) with check (id=auth.uid() and active);

grant insert(category_id,plate,make,model,color,capacity) on public.vehicles to authenticated;
create policy own_vehicle on public.vehicles for insert to authenticated with check (
  driver_id=auth.uid() and status='pending'
  and exists(select from public.drivers d join public.profiles p on p.id=d.profile_id
    where p.id=auth.uid() and p.active and d.status <> 'suspended')
  and exists(select from public.vehicle_categories where id=category_id and active)
);
grant insert(code,label,capacity), update(label,capacity,active) on public.vehicle_categories to authenticated;
create policy add_category on public.vehicle_categories for insert to authenticated with check (trip_private.is_admin());
create policy edit_category on public.vehicle_categories for update to authenticated using (trip_private.is_admin());

create function public.review_account(entity text, target uuid, decision public.review_status)
returns void language plpgsql security definer set search_path = '' as $$
declare old_status public.review_status;
begin
  if not trip_private.is_admin() then raise insufficient_privilege; end if;
  if entity='driver' then
    select status into strict old_status from public.drivers where profile_id=target for update;
    update public.drivers set status=decision where profile_id=target and status<>decision;
  elsif entity='vehicle' then
    select status into strict old_status from public.vehicles where id=target for update;
    update public.vehicles set status=decision where id=target and status<>decision;
  else raise invalid_parameter_value;
  end if;
  if old_status <> decision then
    insert into public.review_events(actor,entity,target,previous,current_status)
      values(auth.uid(),entity,target,old_status,decision);
  end if;
end $$;
revoke all on function public.review_account from public,anon;
grant execute on function public.review_account to authenticated;

create function trip_private.create_profile() returns trigger language plpgsql security definer set search_path = '' as $$
declare
  kind text := new.raw_user_meta_data->>'kind';
  number text;
begin
  if new.email ~ '^53[0-9]{8}@mobile[.]example[.]com$' and kind in ('driver','passenger') then
    number := '+' || split_part(new.email,'@',1);
  elsif new.email='admin@example.com' and new.raw_app_meta_data->>'seed_admin'='yes' then
    kind := 'admin';
  else raise invalid_parameter_value;
  end if;
  insert into public.profiles(id,first_name,last_name,phone)
    values(new.id,new.raw_user_meta_data->>'first_name',new.raw_user_meta_data->>'last_name',number);
  insert into public.user_roles(user_id,role) values(new.id,kind);
  if kind='driver' then
    insert into public.drivers(profile_id) values(new.id);
    insert into public.driver_documents(driver_id,kind)
      select new.id,k from unnest(array['photo','identity','license']) k;
  elsif kind='passenger' then
    insert into public.passengers(profile_id) values(new.id);
  end if;
  return new;
end $$;
create trigger trip_signup after insert on auth.users for each row execute function trip_private.create_profile();

create function trip_private.fixed_login() returns trigger language plpgsql set search_path = '' as $$
begin
  if old.email is distinct from new.email then raise insufficient_privilege; end if;
  return new;
end $$;
create trigger trip_login before update of email on auth.users for each row execute function trip_private.fixed_login();

create function trip_private.vehicle_files() returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.driver_documents(driver_id,vehicle_id,kind)
    select new.driver_id,new.id,k from unnest(array['permit','registration','vehicle_photo']) k;
  return new;
end $$;
create trigger trip_files after insert on public.vehicles for each row execute function trip_private.vehicle_files();
revoke all on all functions in schema trip_private from public,anon,authenticated;
grant execute on function trip_private.is_admin to authenticated;
