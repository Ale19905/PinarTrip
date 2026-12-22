begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;
select plan(2);
select ok(current_setting('server_version_num')::integer > 0, 'PostgreSQL responde');
select ok(length(extensions.postgis_full_version()) > 0, 'PostGIS responde');
select * from finish();
rollback;
