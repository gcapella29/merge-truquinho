-- =====================================================================
--  Truquinho Merge v38: rode UMA vez no Supabase (SQL Editor > New query > Run)
--  ANTES de publicar o site novo.
--
--  O que faz:
--   1. Novas colunas no ranking: modo (clássico/especial/dia), dia, tempo de jogo, bolas jogadas.
--   2. Envio de pontuação só pela função submit_score, que recusa valores impossíveis
--      (o jogador não consegue mais inserir direto na tabela).
--   3. Senha de administrador e a função que libera/recusa os pedidos de Pix (página admin.html).
--
--  >>> TROQUE 'SUA_SENHA_AQUI' (última linha) por uma senha sua, com 8+ caracteres. <<<
-- =====================================================================

-- 1) Colunas novas
alter table public.scores add column if not exists mode   text not null default 'classic';
alter table public.scores add column if not exists day    date;
alter table public.scores add column if not exists play_s integer;
alter table public.scores add column if not exists drops  integer;

do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'scores_mode_chk') then
    alter table public.scores add constraint scores_mode_chk check (mode in ('classic','special','daily'));
  end if;
end $$;

create index if not exists scores_mode_idx on public.scores (mode, day, score desc);

-- 2) Envio de pontuação com validação
create or replace function public.submit_score(
  p_name text, p_score integer, p_tier smallint, p_mode text, p_day date, p_play_s integer, p_drops integer
) returns void
language plpgsql security definer set search_path = public as $$
declare
  nm    text := btrim(p_name);
  best  integer;
  today date := (now() at time zone 'America/Sao_Paulo')::date;
begin
  if nm is null or char_length(nm) not between 1 and 24 then raise exception 'nome invalido'; end if;
  if p_mode is null or p_mode not in ('classic','special','daily') then raise exception 'modo invalido'; end if;
  if p_score is null or p_score < 0 or p_score > 2000000 then raise exception 'pontuacao invalida'; end if;
  -- no máximo ~800 pontos por segundo de jogo (o normal é ~150): barra pontuação inventada
  if p_play_s is null or p_play_s < 0 or p_score > p_play_s * 800 + 3000 then raise exception 'pontuacao implausivel'; end if;
  if p_mode = 'daily' then
    if p_day is null or abs(p_day - today) > 1 then raise exception 'dia invalido'; end if;
  else
    p_day := null;
  end if;
  if exists (select 1 from public.scores where lower(name) = lower(nm) and created_at > now() - interval '2 seconds') then
    raise exception 'muito rapido';
  end if;
  -- só grava se for melhor que o que o jogador já tem neste modo/dia (evita linhas repetidas)
  select max(score) into best from public.scores
   where lower(name) = lower(nm) and mode = p_mode and day is not distinct from p_day;
  if best is not null and p_score <= best then return; end if;
  insert into public.scores (name, score, best_tier, mode, day, play_s, drops)
  values (nm, p_score, p_tier, p_mode, p_day, p_play_s, p_drops);
end $$;

revoke all on function public.submit_score(text,integer,smallint,text,date,integer,integer) from public;
grant execute on function public.submit_score(text,integer,smallint,text,date,integer,integer) to anon, authenticated;

-- ninguém insere direto na tabela: só pela função acima
drop policy if exists "ranking_envio" on public.scores;
revoke insert on public.scores from anon, authenticated;

-- 3) Administrador: senha e liberação de Pix
create extension if not exists pgcrypto with schema extensions;

create table if not exists public.admin_secret (
  id        integer primary key default 1 check (id = 1),
  pass_hash text not null
);
alter table public.admin_secret enable row level security;   -- sem policies: invisível pela API
revoke all on public.admin_secret from anon, authenticated;

create or replace function public.set_admin_password(p text) returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  if p is null or char_length(p) < 8 or p = 'SUA_SENHA_AQUI' then
    raise exception 'Troque SUA_SENHA_AQUI por uma senha sua, com pelo menos 8 caracteres';
  end if;
  insert into public.admin_secret (id, pass_hash) values (1, crypt(p, gen_salt('bf')))
  on conflict (id) do update set pass_hash = excluded.pass_hash;
end $$;
revoke all on function public.set_admin_password(text) from public, anon, authenticated;

create or replace function public.admin_check(pass text) returns boolean
language plpgsql security definer set search_path = public, extensions as $$
begin
  if exists (select 1 from public.admin_secret where pass_hash = crypt(pass, pass_hash)) then return true; end if;
  perform pg_sleep(1.5);
  return false;
end $$;
revoke all on function public.admin_check(text) from public;
grant execute on function public.admin_check(text) to anon, authenticated;

create or replace function public.decide_continue(req_id uuid, pass text, decision text) returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  if decision not in ('approved','rejected') then raise exception 'decisao invalida'; end if;
  if not public.admin_check(pass) then raise exception 'senha incorreta'; end if;
  update public.continue_requests set status = decision where id = req_id;
end $$;
revoke all on function public.decide_continue(uuid,text,text) from public;
grant execute on function public.decide_continue(uuid,text,text) to anon, authenticated;

-- >>> ÚLTIMA LINHA: troque SUA_SENHA_AQUI pela sua senha (entre as aspas) <<<
select public.set_admin_password('SUA_SENHA_AQUI');
