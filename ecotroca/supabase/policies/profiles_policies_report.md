# Relatório: Policies atuais e proposta para `public.profiles`

Resumo fornecido pelo time:
- RLS está habilitado na tabela `public.profiles`.
- Policies encontradas (nomes compartilhados):
  - INSERT: "Perfis - inserir próprio", "Usuários podem inserir seu próprio perfil" (WITH CHECK: id = auth.uid()).
  - SELECT: "Perfis - select own", "Usuários podem ver seu próprio perfil", "select_own_profile" (USING: id = auth.uid()).
  - UPDATE: "Perfis - atualizar próprio", "Usuários podem atualizar seu próprio perfil" (USING/ WITH CHECK: id = auth.uid()).
  - DELETE: "Perfis - deletar próprios" (USING: id = auth.uid()).

Observações
- Existem múltiplas policies que implementam essencialmente o mesmo comportamento. Isso complica manutenção e pode causar conflitos indesejados.
- Recomendo consolidar para um conjunto canônico e usar nomes padronizados (ex.: `profiles_insert_own`, `profiles_select_own`, etc.).

Opções propostas

Opção A — Canônico (restrito):
- Apenas usuários autenticados podem criar/ler/atualizar/deletar seu próprio perfil.
- SQL: veja `supabase/sql/01_profiles_rls_canonical.sql`.

Opção B — Canônico com SELECT público:
- Mesma segurança para INSERT/UPDATE/DELETE, mas permite leitura pública (útil para mostrar perfis em listas públicas).
- SQL: veja `supabase/sql/01_profiles_rls_public_select.sql`.

Plano sugerido
1. Execute `supabase/sql/00_list_profiles_policies.sql` no Supabase SQL Editor para listar as policies atuais (id, comando, qual, with_check).
2. Confirme qual *opção* deseja (A ou B) ou envie as policies atuais se preferir que eu proponha exatamente quais deletar/renomear.
3. Eu preparo um arquivo SQL final contendo os `DROP POLICY IF EXISTS ...` para remover duplicatas e os `CREATE POLICY ...` canônicos; você revisa e executa.

Precisa que eu gere também o arquivo com as instruções `DROP POLICY IF EXISTS` (com base nos nomes atuais informados) para revisão? (responda: sim/não)
