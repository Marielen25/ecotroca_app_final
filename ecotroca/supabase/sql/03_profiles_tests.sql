-- Arquivo: supabase/sql/03_profiles_tests.sql
-- Testes CRUD para a tabela public.profiles
-- Substitua <USER_ID> pelo id do usuário (auth.uid()) e execute no SQL Editor do Supabase

-- TESTE INSERT
INSERT INTO public.profiles (id, full_name, cpf, date_of_birth, updated_at)
VALUES ('<USER_ID>', 'Teste', '00000000000', '1990-01-01', now());

-- VERIFICAR INSERT
SELECT * FROM public.profiles WHERE id = '<USER_ID>';

-- TESTE UPDATE
UPDATE public.profiles SET full_name = 'Teste Atualizado' WHERE id = '<USER_ID>';

-- VERIFICAR UPDATE
SELECT full_name FROM public.profiles WHERE id = '<USER_ID>';

-- TESTE DELETE (execute apenas se quiser testar remoção)
-- DELETE FROM public.profiles WHERE id = '<USER_ID>';
