-- Lista policies aplicadas à tabela public.profiles
-- Execute isso no SQL Editor do Supabase para inspecionar políticas atuais

-- Mostra se RLS está habilitado
SELECT relname, relrowsecurity FROM pg_class WHERE oid = 'public.profiles'::regclass;

-- Lista as policies (nome, comando, roles, qual, with_check)
SELECT polname, polcmd, polroles, pg_get_expr(polqual, polrelid) AS using, pg_get_expr(polwithcheck, polrelid) AS with_check
FROM pg_policy
WHERE polrelid = 'public.profiles'::regclass;
