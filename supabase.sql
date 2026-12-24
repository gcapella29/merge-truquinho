-- Rode este arquivo uma vez no Supabase: SQL Editor > New query > Run

create table if not exists public.scores (
  id         bigint generated always as identity primary key,
  name       text not null check (char_length(name) between 1 and 24),
  score      integer not null check (score between 0 and 100000000),
  best_tier  smallint,
  created_at timestamptz not null default now()
);

create index if not exists scores_score_idx on public.scores (score desc);

alter table public.scores enable row level security;

-- Qualquer pessoa com o app pode ler o ranking e enviar pontuações (ninguém altera nem apaga)
drop policy if exists "ranking_leitura" on public.scores;
create policy "ranking_leitura" on public.scores
  for select to anon, authenticated using (true);

drop policy if exists "ranking_envio" on public.scores;
create policy "ranking_envio" on public.scores
  for insert to anon, authenticated with check (true);

grant select, insert on public.scores to anon, authenticated;

-- ============================================================
-- Voltar ao jogo (Pix): pedidos de "continuar" depois do fim de jogo
-- O jogador só consegue CRIAR o pedido (sempre como pending) e LER o status.
-- Só você (pelo painel do Supabase) consegue mudar para approved.
-- ============================================================
create table if not exists public.continue_requests (
  id         uuid primary key,
  player     text not null check (char_length(player) between 1 and 24),
  score      integer not null default 0 check (score between 0 and 100000000),
  status     text not null default 'pending' check (status in ('pending','approved','rejected')),
  created_at timestamptz not null default now()
);

alter table public.continue_requests enable row level security;

drop policy if exists "cont_leitura" on public.continue_requests;
create policy "cont_leitura" on public.continue_requests
  for select to anon, authenticated using (true);

drop policy if exists "cont_pedido" on public.continue_requests;
create policy "cont_pedido" on public.continue_requests
  for insert to anon, authenticated with check (status = 'pending');

grant select, insert on public.continue_requests to anon, authenticated;
