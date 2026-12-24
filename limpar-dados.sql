-- ATENÇÃO: apaga TODAS as pontuações e TODOS os pedidos de Pix.
-- Use antes de divulgar o jogo, para zerar os testes.
-- Supabase > SQL Editor > New query > cole > Run
truncate table public.scores restart identity;
truncate table public.continue_requests;
