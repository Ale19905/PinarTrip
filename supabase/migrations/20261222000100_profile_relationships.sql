-- Relaciones directas para las consultas embebidas de PostgREST.
alter table public.passengers add foreign key(profile_id) references public.profiles on delete cascade;
alter table public.drivers add foreign key(profile_id) references public.profiles on delete cascade;
notify pgrst, 'reload schema';
