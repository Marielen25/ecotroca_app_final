-- Arquivo: supabase/sql/04_profiles_fix_dates.sql
-- Localiza perfis com datas possivelmente inválidas (ex.: '9999-99-99' ou formatos inesperados)

-- 1) Listar perfis com formato não-ISO (YYYY-MM-DD) ou iniciando com '9999'
SELECT id, date_of_birth FROM public.profiles
WHERE date_of_birth IS NOT NULL
  AND (date_of_birth ~ '^9999' OR date_of_birth !~ '^\d{4}-\d{2}-\d{2}$');

-- 2) (Opcional) Corrigir definindo NULL para esses registros (execute somente após revisar a lista)
-- UPDATE public.profiles
-- SET date_of_birth = NULL
-- WHERE date_of_birth IS NOT NULL
--   AND (date_of_birth ~ '^9999' OR date_of_birth !~ '^\d{4}-\d{2}-\d{2}$');

-- 3) (Opcional) Se quiser ajustar para uma data padrão, altere a query de UPDATE para atribuir a data desejada.
