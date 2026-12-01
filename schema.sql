-- Esquema inicial para Supabase/PostgreSQL. Aplique somente depois de conectar o projeto.
create table if not exists public.exams (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  completed_at timestamptz not null default now(),
  answers jsonb not null default '{}'::jsonb,
  selected_items jsonb not null default '[]'::jsonb,
  notes jsonb not null default '{}'::jsonb
);
create index if not exists exams_user_completed_idx on public.exams(user_id, completed_at desc);
alter table public.exams enable row level security;
drop policy if exists "Users can read their own exams" on public.exams;
create policy "Users can read their own exams" on public.exams for select to authenticated using ((select auth.uid()) = user_id);
drop policy if exists "Users can create their own exams" on public.exams;
create policy "Users can create their own exams" on public.exams for insert to authenticated with check ((select auth.uid()) = user_id);
drop policy if exists "Users can update their own exams" on public.exams;
create policy "Users can update their own exams" on public.exams for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
drop policy if exists "Users can delete their own exams" on public.exams;
create policy "Users can delete their own exams" on public.exams for delete to authenticated using ((select auth.uid()) = user_id);

-- O Data API só pode acessar a tabela para usuários autenticados; as políticas RLS limitam cada operação ao próprio user_id.
grant select, insert, update, delete on public.exams to authenticated;

