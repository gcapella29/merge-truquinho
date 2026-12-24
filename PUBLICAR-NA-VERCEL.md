# Publicar o Truquinho Merge na Vercel

A Vercel não tem "arrastar a pasta" como o Netlify. Dois caminhos:

## Caminho A — pelo GitHub (só navegador, recomendado)
1. Entre em github.com e crie um repositório novo (ex.: `truquinho-merge`), pode ser privado.
2. Na página do repositório: **Add file → Upload files**. Arraste **o conteúdo da pasta** (index.html, sw.js, vercel.json, fotos/, etc. — não a pasta em si) e clique em **Commit changes**.
   - A pasta `fotos` precisa subir junto. Se o navegador não aceitar a pasta, arraste os arquivos dela dentro de uma pasta `fotos` criada pelo GitHub (Add file → Create new file → digite `fotos/x` e depois envie).
3. Em vercel.com: **Add New → Project → Import** o repositório.
4. Em *Framework Preset* deixe **Other**; *Build Command* e *Output Directory* **vazios**. Clique **Deploy**.
5. Para cada atualização futura: no GitHub, **Add file → Upload files** com os arquivos novos (substituem os antigos). A Vercel publica sozinha em ~30 s.

## Caminho B — pelo computador (CLI)
```
npm i -g vercel
cd pasta-do-jogo
vercel --prod
```
(responda as perguntas com Enter; na primeira vez ele pede login.)

## Depois de publicar
- Abra o link novo e confira o rodapé (versão).
- Os amigos precisam abrir o link novo e reinstalar o app na tela inicial. Nome e partida salva do endereço antigo não passam para o novo; o ranking (Supabase) continua igual.
- A página de aprovação do Pix fica em `https://SEU-SITE.vercel.app/admin.html` (os alertas do Telegram já usam o endereço certo sozinhos).
- Se o Realtime/"Jogando agora" não aparecer: nada muda, o Supabase aceita qualquer endereço.
