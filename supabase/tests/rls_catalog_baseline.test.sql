begin;
-- Catalogue uniquement : aucune donnée métier n'est lue ou modifiée.
-- Exécution locale/sandbox seulement.
create extension if not exists pgtap with schema extensions;
select plan(3);
select ok((select count(*)=5 from pg_namespace where nspname in ('identity','finance','payments','compliance','audit')), 'Les cinq schémas métier attendus existent');
select is((select count(*)::bigint from pg_class c join pg_namespace n on n.oid=c.relnamespace where n.nspname in ('identity','finance','payments','compliance','audit') and c.relkind in ('r','p') and not c.relrowsecurity), 0::bigint, 'Toutes les tables métier activent RLS');
select is((select count(*)::bigint from pg_class c join pg_namespace n on n.oid=c.relnamespace where n.nspname in ('identity','finance','payments','compliance','audit') and c.relkind in ('r','p') and not exists(select 1 from pg_policy p where p.polrelid=c.oid) and (has_table_privilege('anon',format('%I.%I',n.nspname,c.relname),'SELECT') or has_table_privilege('anon',format('%I.%I',n.nspname,c.relname),'INSERT') or has_table_privilege('anon',format('%I.%I',n.nspname,c.relname),'UPDATE') or has_table_privilege('anon',format('%I.%I',n.nspname,c.relname),'DELETE') or has_table_privilege('authenticated',format('%I.%I',n.nspname,c.relname),'SELECT') or has_table_privilege('authenticated',format('%I.%I',n.nspname,c.relname),'INSERT') or has_table_privilege('authenticated',format('%I.%I',n.nspname,c.relname),'UPDATE') or has_table_privilege('authenticated',format('%I.%I',n.nspname,c.relname),'DELETE'))), 0::bigint, 'Aucune table sans policy ne doit être directement accessible à anon/authenticated');
select * from finish();
rollback;
