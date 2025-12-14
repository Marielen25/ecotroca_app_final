# ecotroca

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Supabase: políticas de Row Level Security (RLS)

Se você receber um erro parecido com:

```
PostgrestException(message: {"code":"42501","message":"new row violates row-level security policy for table \"profiles\""})
```

significa que a política de Row Level Security (RLS) da tabela `profiles` está bloqueando a operação (INSERT/SELECT/UPDATE).

Para permitir que usuários autenticados criem e gerenciem seu próprio perfil, execute no editor SQL do Supabase (ou no psql) os comandos abaixo:

```sql
-- Habilitar RLS (se ainda não estiver):
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- Permitir INSERT apenas quando 'id' == auth.uid():
CREATE POLICY "Insert own profile" ON public.profiles
	FOR INSERT
	TO authenticated
	WITH CHECK (auth.uid() = id);

-- Permitir SELECT apenas para o próprio usuário:
CREATE POLICY "Select own profile" ON public.profiles
	FOR SELECT
	TO authenticated
	USING (auth.uid() = id);

-- Permitir UPDATE apenas para o próprio usuário:
CREATE POLICY "Update own profile" ON public.profiles
	FOR UPDATE
	TO authenticated
	USING (auth.uid() = id)
	WITH CHECK (auth.uid() = id);
```

Após aplicar essas políticas, tente novamente o cadastro e o carregamento do perfil.

Nota: Se sua regra de autenticação for diferente (por exemplo usando `user_id` em vez de `id`), adapte as policies para usar a coluna correta.
