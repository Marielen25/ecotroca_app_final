-- Opção B: Canônico + leitura pública (SELECT público, outras ops restritas)
-- Bom para exibir perfis publicamente, mas limita mudanças apenas ao dono.

BEGIN;

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- (Opcional) Remover policies duplicadas — revisar antes de executar
-- DROP POLICY IF EXISTS "Perfis - select own" ON public.profiles;
-- DROP POLICY IF EXISTS "Usuários podem ver seu próprio perfil" ON public.profiles;

-- Permitir SELECT público
CREATE POLICY IF NOT EXISTS profiles_select_public ON public.profiles
  FOR SELECT
  USING (true);

-- Inserir/Atualizar/Deletar só pelo dono autenticado
CREATE POLICY IF NOT EXISTS profiles_insert_own ON public.profiles
  FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = id);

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
