-- CONTROLE DE INVESTIMENTOS WIL
-- Execute este arquivo inteiro no Supabase > SQL Editor > New query.
-- Antes de liberar acesso, substitua os e-mails de exemplo no bloco final.

create table if not exists public.allowed_emails (
  email text primary key,
  added_at timestamptz not null default now()
);

create table if not exists public.investment_cells (
  cell_number integer primary key check (cell_number between 1 and 312),
  amount numeric(12,2) not null check (amount > 0),
  is_positive boolean not null default false,
  updated_at timestamptz not null default now()
);

insert into public.investment_cells (cell_number, amount, is_positive)
select n,
       (case when n between 229 and 240 then 229 when n >= 241 then n - 11 else n end)::numeric(12,2),
       false
from generate_series(1,312) as n
on conflict (cell_number) do nothing;

alter table public.allowed_emails enable row level security;
alter table public.investment_cells enable row level security;

-- Permissões mínimas para o aplicativo: leitura e alteração apenas do estado marcado.
revoke all on table public.investment_cells from anon, authenticated;
grant select on table public.investment_cells to authenticated;
grant update (is_positive, updated_at) on table public.investment_cells to authenticated;

create or replace function public.is_investment_user()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.allowed_emails
    where lower(email) = lower(coalesce(auth.jwt() ->> 'email',''))
  );
$$;

revoke all on function public.is_investment_user() from public;
grant execute on function public.is_investment_user() to authenticated;

drop policy if exists "Authorized users can read investment cells" on public.investment_cells;
create policy "Authorized users can read investment cells"
on public.investment_cells for select to authenticated
using (public.is_investment_user());

drop policy if exists "Authorized users can update investment cells" on public.investment_cells;
create policy "Authorized users can update investment cells"
on public.investment_cells for update to authenticated
using (public.is_investment_user())
with check (public.is_investment_user());

-- Ative Realtime para sincronizar alterações entre pessoas conectadas.
do $$
begin
  alter publication supabase_realtime add table public.investment_cells;
exception
  when duplicate_object then null;
end $$;

-- AUTORIZAR USUÁRIOS:
-- 1) Crie as contas no app usando "Criar minha conta" e confirme os e-mails.
-- 2) Substitua os endereços abaixo pelos e-mails exatos de quem terá acesso.
-- 3) Execute o INSERT. Repita para cada pessoa autorizada.
-- insert into public.allowed_emails (email)
-- values ('seu-email@exemplo.com'), ('outra-pessoa@exemplo.com')
-- on conflict (email) do nothing;
