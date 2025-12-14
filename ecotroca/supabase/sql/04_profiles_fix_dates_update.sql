-- Arquivo: supabase/sql/04_profiles_fix_dates_update.sql
-- Objetivo: fazer backup dos valores inválidos de date_of_birth e limpá-los (definir NULL)
-- Execute no SQL Editor do Supabase. Revise o SELECT antes de executar o UPDATE.

BEGIN;

-- 1) Revisar registros problemáticos (execute e verifique a lista antes do UPDATE)
SELECT id, date_of_birth FROM public.profiles
WHERE date_of_birth IS NOT NULL
  AND (date_of_birth ~ '^9999' OR date_of_birth !~ '^\d{4}-\d{2}-\d{2}$');

-- 2) Criar coluna de backup (idempotente)
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS backup_date_of_birth text;

-- 3) Copiar os valores problemáticos para backup
UPDATE public.profiles
SET backup_date_of_birth = date_of_birth
WHERE date_of_birth IS NOT NULL
  AND (date_of_birth ~ '^9999' OR date_of_birth !~ '^\d{4}-\d{2}-\d{2}$');

-- 4) (OPCIONAL) Verificar backup
SELECT id, backup_date_of_birth FROM public.profiles
WHERE backup_date_of_birth IS NOT NULL;

-- 5) Atualizar (limpar) date_of_birth definindo NULL nos registros problemáticos
-- Remova o comentário abaixo para executar a limpeza.
-- UPDATE public.profiles
-- SET date_of_birth = NULL
-- WHERE date_of_birth IS NOT NULL
--   AND (date_of_birth ~ '^9999' OR date_of_birth !~ '^\d{4}-\d{2}-\d{2}$');

COMMIT;

-- Observações:
-- - Este script é reversível enquanto o campo backup_date_of_birth existir.
-- - Se preferir que eu rode o UPDATE por você (descomentando a parte correspondente), diga "executar" e eu o deixarei pronto; contudo, eu não tenho acesso direto ao seu Supabase, então você precisará executar no painel.
