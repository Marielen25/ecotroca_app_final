-- Opção A: Canônico (restrito) — usuários autenticados só podem gerenciar o próprio perfil
-- NÃO execute sem revisão; revise os nomes de policies existentes antes de dropar.

BEGIN;

-- Habilita RLS (idempotente)
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- (Opcional) Remover policies com nomes duplicados — revisar antes de executar
-- DROP POLICY IF EXISTS "Perfis - inserir próprio" ON public.profiles;
-- DROP POLICY IF EXISTS "Usuários podem inserir seu próprio perfil" ON public.profiles;
-- DROP POLICY IF EXISTS "Perfis - select own" ON public.profiles;
-- DROP POLICY IF EXISTS "Usuários podem ver seu próprio perfil" ON public.profiles;
-- DROP POLICY IF EXISTS "select_own_profile" ON public.profiles;
-- DROP POLICY IF EXISTS "Perfis - atualizar próprio" ON public.profiles;
-- DROP POLICY IF EXISTS "Usuários podem atualizar seu próprio perfil" ON public.profiles;
-- DROP POLICY IF EXISTS "Perfis - deletar próprios" ON public.profiles;

-- Cria políticas canônicas
CREATE POLICY IF NOT EXISTS profiles_insert_own ON public.profiles
  FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = id);

CREATE POLICY IF NOT EXISTS profiles_select_own ON public.profiles
  FOR SELECT
  TO authenticated
  USING (auth.uid() = id);

CREATE POLICY IF NOT EXISTS profiles_update_own ON public.profiles
  FOR UPDATE
  TO authenticated
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

CREATE POLICY IF NOT EXISTS profiles_delete_own ON public.profiles
  FOR DELETE
  TO authenticated
  USING (auth.uid() = id);

COMMIT;
