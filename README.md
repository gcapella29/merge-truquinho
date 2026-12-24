# Truquinho Merge — Edição de Natal

Jogo instalável no celular (PWA) com ranking compartilhado.

## Arquivos

- `index.html` — o jogo
- `matter.min.js` — motor de física (local, funciona offline)
- `manifest.webmanifest`, `sw.js`, `icon-*.png` — instalação no celular
- `supabase.sql` — cria a tabela do ranking

## 1. Ranking compartilhado (Supabase, grátis)

Sem isso o ranking funciona, mas só no aparelho de cada pessoa.

1. Crie um projeto em supabase.com.
2. Abra **SQL Editor**, cole o conteúdo de `supabase.sql` e clique em **Run**.
3. Vá em **Project Settings > API** e copie a **Project URL** e a chave **anon public**.
4. No `index.html`, procure `CONFIGURAÇÃO` e preencha:

```js
const SUPABASE_URL='https://xxxx.supabase.co';
const SUPABASE_ANON_KEY='eyJ...';
```

A chave `anon` é pública por natureza e pode ficar no código. Qualquer pessoa com o link consegue enviar pontuações, então é um ranking de confiança entre amigos (não há proteção contra trapaça).

## 2. Publicar (precisa de HTTPS para instalar)

Qualquer um destes serve:

- **Vercel:** arraste a pasta em vercel.com/new, ou conecte um repositório do GitHub.
- **Netlify:** arraste a pasta em app.netlify.com/drop.
- **GitHub Pages:** suba os arquivos num repositório e ative Pages.

Mande o link para os amigos.

## 3. Instalar no celular

- **Android (Chrome):** aparece o botão **Instalar app** no jogo, ou menu ⋮ > **Instalar app**.
- **iPhone (Safari):** botão **Compartilhar** > **Adicionar à Tela de Início**.

## 4. Fotos dos amigos

1. As fotos já estão em `fotos/` (`amigo-01.jpg`, `amigo-02.jpg`…, quadradas, 256×256 px). Para trocar uma, substitua o arquivo com o mesmo nome.
2. No `index.html`, no bloco `FRIENDS`, preencha na ordem do **menor para o maior**:

```js
{name:'Fulano', photo:'fotos/fulano.jpg'},
```

3. Em `sw.js`, aumente o número de `CACHE = 'fm-amigos-v1'` (v2, v3…) para o celular baixar a versão nova.

## Regra de fim de jogo

O jogo só acaba quando uma bola fica 100% acima da linha LIMITE (a bola inteira por cima dela) por mais de 10 s. Uma contagem regressiva aparece na tela. Ajuste `OVER_HOLD` (ms) no `index.html`.

## Ajustes de dificuldade

Tudo no bloco `CONFIGURAÇÃO` do `index.html`:

- `RADII` — tamanho de cada bola
- `ELIM_SCORES` — pontuação que elimina cada nível
- `POOL_SIZE` e `MAX_DROP` — quais bolas podem ser sorteadas
- `SHAKE_STEPS` — duração do poder "Mexer a caixa"

## Novidades da versão de Natal

- **Vibração** no celular (Android) a cada fusão, eliminação, poder e fim de jogo. O botão "Som e vibração" liga e desliga os dois.
- **Compartilhar no WhatsApp**: ao fim da partida aparece um botão com a pontuação, a maior bola e a posição no ranking.
- **Aviso de ranking**: ao abrir o jogo (ou a cada atualização), avisa quem passou você desde a última vez que aquele aparelho viu a lista. Só funciona com o Supabase configurado.
- **Ranking Geral e de 7 dias**: duas abas no ranking. A de 7 dias mostra a melhor pontuação de cada jogador na última semana.
- Os níveis seguem o tamanho do nome: nomes curtos nas bolas menores, nomes longos nas maiores.

## Dinâmica de eliminação (atual)

- O sorteio usa uma janela de 7 níveis: começa nos níveis 1 a 7.
- A cada 2 metas de pontos (`ELIM_EVERY`) o menor nível sai do sorteio e do tabuleiro, e entra um maior. São 5 eliminações (`MAX_ELIM`): Xu, Thi, Doca, Rafa e Bola.
- O sorteio trava no nível 12 (`MAX_DROP=11`), então a janela final é do nível 6 ao 12. Toda meta de pontos libera um poder.

## Final do jogo

- A maior bola é a do **Capella** (nível 17). Ao formar o **primeiro Capella** da partida aparece "🎅 HO HO HO! Você chegou na bola do Capella! Feliz Natal!" e o jogador ganha **3 poderes** para usar na hora, um de cada vez (pode pular qualquer um). Isso acontece uma vez por partida.

## Voltar ao jogo com Pix (R$ 5)

Quando o jogador perde, aparece a mensagem "Seu viciadinho de merda!" e a oferta: mandar R$ 5,00 por Pix para `gcapellari1@gmail.com` e tocar em **Já enviei o Pix**.

1. O pedido vai para a tabela `continue_requests` do Supabase (rode de novo o `supabase.sql`, que agora também cria essa tabela).
2. Você recebe um e-mail avisando (precisa da chave grátis do web3forms.com em `EMAIL_ACCESS_KEY`, no começo do bloco "Voltar ao jogo" do `index.html`). Sem essa chave o pedido só aparece no Supabase.
3. Confira o Pix no seu banco. Para liberar: Supabase → **Table Editor** → `continue_requests` → na linha do jogador, troque `status` de `pending` para `approved`. Para recusar, use `rejected`.
4. Em até 4 segundos o jogo do jogador volta: metade das bolas some (as mais altas, deixando o tabuleiro pela metade), a pontuação continua e ele ganha 4 segundos de folga.

O jogador não consegue se auto-aprovar: a tabela só aceita novos pedidos como `pending`. Sem o Supabase configurado, a oferta de Pix não aparece.

## Tamanho do tabuleiro e das bolas

- O tabuleiro é vertical e ocupa a largura do celular. As bolas são grandes: o raio do nível 1 é `BALL_R0=24` e cada nível cresce `BALL_G=1.1` (Capella com raio 110). Para bolas maiores ou menores, mude esses dois números no começo do `index.html`.
- A largura e a altura do desenho (`W`, `H`) e a linha de limite (`LIMIT_Y`) ficam na mesma região do código.

## Apagar os dados de teste

- **Ranking e pedidos de Pix (Supabase):** rode o arquivo `limpar-dados.sql` no SQL Editor. Ele apaga todas as pontuações e todos os pedidos.
- **Dados salvos em um aparelho** (recorde, nome do jogador, pontuações locais): abra o link do jogo com `?reset=1` no final (por exemplo `https://seu-site.netlify.app/?reset=1`). No app instalado na tela de início do iPhone, remova o app e instale de novo, porque o app instalado guarda os dados separados do Safari.


## Aviso do Pix por WhatsApp (opcional, grátis)

Além do e-mail, o jogo pode te mandar uma mensagem no WhatsApp quando alguém clicar em "Já enviei o Pix", com o nome, a pontuação, o id do pedido e o link da tabela do Supabase.

1. No seu WhatsApp, salve o contato **+34 644 51 95 23** (CallMeBot) e envie a ele a mensagem: `I allow callmebot to send me messages`
2. Ele responde com sua **apikey**. (Se o número mudar, veja em callmebot.com/blog/free-api-whatsapp-messages.)
3. No `index.html`, preencha `WA_PHONE` (seu número com DDI e DDD, só dígitos, ex.: `5516999999999`) e `WA_APIKEY`.
4. Publique de novo. Deixe o e-mail como reserva.

Observação: a chave fica visível no código do site. O pior que alguém pode fazer com ela é te mandar mensagens falsas.


## Aviso do Pix por Telegram (recomendado, grátis)

1. No Telegram, procure **@BotFather**, envie `/newbot`, escolha um nome e um usuário terminado em `bot`. Ele te dá o **token** (algo como `123456:ABC...`).
2. Abra o seu bot novo e envie `/start` (obrigatório, senão ele não pode te escrever).
3. Descubra seu **chat id**: procure **@userinfobot** e envie `/start`; ele responde com o seu Id (um número).
4. No `index.html`, preencha `TG_TOKEN` e `TG_CHAT` e publique de novo.

A mensagem chega com o botão "Abrir tabela no Supabase". O token fica visível no código do site, então o pior que alguém pode fazer é mandar mensagens falsas para você (nunca libera ninguém, a liberação só acontece no Supabase).

## Modo especial

Na tela do nome o jogador escolhe **Clássico** (vale ranking) ou **Especial**. No especial, depois das 5 primeiras bolas, cerca de 20% das bolas largadas são especiais (têm um anel colorido e um selo):

- ❄️ **Gelo**: só junta depois de 3 toques em bolas do mesmo nível (as rachaduras e o contador mostram quantos já foram).
- 💣 **Bomba**: nunca junta. Depois de 10 toques em qualquer bola, explode todas as bolas encostadas nela e também todas as bolas dos 2 menores níveis em jogo (dá pontos).
- 🃏 **Coringa**: junta com qualquer bola e vira o nível seguinte ao dela.
- 🧲 **Ímã**: puxa as bolas do mesmo nível que estiverem por perto.

A pontuação do modo especial **não vai para o ranking**; o recorde dele fica só no aparelho. Ajuste no `index.html`: a chance e a proporção em `randKind()`, os toques em `KINDS` (`need`) e a força do ímã em `applyMagnets()`.

No modo especial **não existe o menu de poderes** (mexer a caixa, explodir, subir nível, excluir menores): os únicos poderes são as bolas especiais. A eliminação dos menores níveis por pontuação continua.

## Compartilhar o tabuleiro final

Na tela de fim de jogo, o botão **📤 Compartilhar tabuleiro** gera uma imagem PNG com o nome do jogo, a pontuação, o jogador, a maior bola, o combo e a foto do tabuleiro como ficou. No celular, abre o menu de compartilhar com a imagem e o texto (WhatsApp, Instagram etc.). No PC, que normalmente não compartilha arquivos, baixa a imagem e abre o WhatsApp com o texto para anexar.

## Som de estouro por tamanho

Cada fusão (e a explosão do poder e da bomba) toca um estouro sintetizado: bola pequena faz um "pop" curto e agudo; bola grande faz uma explosão longa e grave. O botão "Som e vibração" liga e desliga. Ajuste a função `boom()` no `index.html`.

## Conferir a versão instalada

O rodapé da página mostra a versão (ex.: `v33`). Se não aparecer, o aparelho ainda está com o arquivo antigo: feche o app e abra de novo, ou abra o link com `?reset=1` uma vez.

## Salvamento da pontuação durante a partida

A pontuação é enviada ao ranking quando o jogo acaba, quando o jogador sai do app (ou troca de aba) e, a cada 20 s, se passou 1.500 pontos da última vez enviada. A partida continua valendo depois disso: o ranking guarda sempre a melhor pontuação de cada jogador. Isso evita perder pontos quando o jogador sai para pagar o Pix e volta.

## Sons dos poderes

Mexer a caixa (trovão grave com batidas), excluir menores (vassoura), subir nível (escadinha brilhante), explodir bola (estouro pelo tamanho), poder liberado (acorde curto), gelo rachando e coringa. Estão na função `sfx()` do `index.html`.

## Salvar e continuar a partida

O jogo grava a partida no próprio aparelho a cada 1,5 s e quando o jogador sai do app ou fecha a aba: bolas (posição, tipo, bolas especiais e contadores), pontuação, próximas bolas, eliminações e poder pendente. Ao abrir o jogo de novo, a tela do nome mostra **▶️ Continuar partida de [nome] · [pontos]**; a partida volta pausada. O save vale por 30 dias, é só deste aparelho e é apagado quando a partida acaba ou quando o jogador começa uma nova ("Jogar", "Reiniciar").

---

## v38: atualização grande (leia antes de publicar)

**Ordem certa:** 1) rode o `atualizar-v38.sql` no Supabase; 2) só depois publique a pasta no Netlify. Quem ainda estiver com a versão antiga do jogo fica com a pontuação "pendente" até atualizar.

### 1. SQL (`atualizar-v38.sql`)
- Troque `SUA_SENHA_AQUI` (última linha) por uma senha sua, com 8+ caracteres, e rode. Se esquecer de trocar, o Supabase dá erro e nada é aplicado: é só corrigir e rodar de novo.
- A pontuação agora só entra pela função `submit_score`, que recusa nome/modo inválidos, valores acima de 2.000.000, mais de ~800 pontos por segundo de jogo (o normal é ~150), e envios repetidos. Ninguém insere direto na tabela. Isso **dificulta**, mas não impede, quem tiver paciência de forjar o tempo de jogo.
- Novas colunas em `scores`: `mode` (classic/special/daily), `day`, `play_s` (segundos jogados) e `drops` (bolas jogadas). Dá para ver onde as pessoas perdem: `select name, score, play_s, drops from scores order by created_at desc;`

### 2. Página de admin (`admin.html`)
Abra `https://SEU-SITE/admin.html`, digite a senha (fica salva só no seu aparelho) e aprove ou recuse os pedidos de Pix com um toque. O botão do aviso no Telegram abre direto o pedido. Só aprove depois de conferir o Pix no banco.

### 3. Modos e rankings
- **Clássico**, **Especial** e **Desafio do dia** (mesma sequência de bolas para todos no dia, fuso de Brasília; vale a melhor tentativa). Cada modo tem a sua aba no ranking: Geral, 7 dias (com 👑 no 1º), ⭐ Especial e 📅 Hoje.
- A pontuação do modo especial agora entra no ranking dele (não mistura com o clássico).

### 4. Pix pendente
Se o jogador perder, pedir o Pix e fechar o jogo, a partida perdida fica guardada (3 dias). Ao reabrir, aparece **⏳ Partida aguardando o Pix**; ao tocar, ele volta para a tela de espera e, quando você aprovar, o jogo continua.

### 5. Música
Botão **🎵 Música** (começa desligado): Jingle Bells sintetizada, baixinha, só toca com a partida rolando.

## v39: 🟢 Jogando agora

Um cartão mostra quem está com uma partida rolando: nome, modo e pontuação ao vivo (atualiza a cada ~3 s). Usa o **Realtime do Supabase** (presença), com a biblioteca guardada no próprio jogo (`supabase.min.js`). A pessoa sai da lista ao perder, ao minimizar o app, ao fechar a aba ou ao desmarcar **"Aparecer para os outros"** (ela continua vendo a lista). Se o Realtime não conectar, o cartão simplesmente não aparece e o jogo funciona normal.

Se o cartão não aparecer depois de publicar: no Supabase, **Project Settings → Realtime → Realtime settings** e deixe ligado **"Allow public access"**.

## v41 — confirmações, trocar modo e efeito de clique
- Diálogo de confirmação em: Reiniciar (com pontos), Trocar jogador, Começar com partida salva, Jogar de novo com Pix pendente e Trocar modo.
- Botão "🔀 Trocar modo" no card PARTIDA e na tela de fim de jogo: escolhe Clássico/Especial/Do dia e começa nova partida.
- Efeito de clique em todos os botões (ondinha, escala, som curto e vibração leve; respeita "Som e vibração").

## v42 — Roleta da sorte
- A cada meta de pontos (4.000, 10.400, 27.000, 70.000... — `ROUL_BASE`/`ROUL_GROW` no código) abre uma roleta (só Clássico e Do dia).
- Prêmios: 🧹 Remover iguais (você escolhe o tipo), 👆 Mover uma bola, 🔄 Girar a caixa 360° e 😅 Nada.
- Convive com o menu de poderes normal; se os dois chegam juntos, o menu de poderes vem primeiro.
- v44: no prêmio "Mover bola", soltar a bola em cima de outra igual funde as duas (contorno dourado na prévia); em bola diferente continua bloqueado.
