# Agradecimentos e ferramentas usadas

O PortLans só existe porque outros projetos fizeram trabalho antes. Obrigado a todos.

## Projetos principais

- **NW.js** — runtime ARM64 que executa o projeto TyranoScript no console. Site: nwjs.io.
- **Westonpack / CrustyGBM** — compositor Wayland/X11 que dá janela gráfica ao NW.js no Knulli.
- **PortMaster** — sistema de ports do console: `control.txt`, `pm_finish`, `gptokeyb`.
- **Knulli e ArkOS** — sistemas operacionais dos aparelhos de destino.

## Engine e bibliotecas

- **TyranoScript** — engine HTML5/JavaScript usada pelos projetos portados.
- **Debian Bookworm arm64** — origem das bibliotecas `.so` que o NW.js precisa e o sistema não traz.
- **Chromium** — embutido no NW.js; responsável pelo perfil em RAM e pelas flags de GPU.

## Ferramentas do PortLans

- **Termux** — terminal Android onde tudo roda.
- **Bash e Python 3** — linguagens do script e do gerador de casca.
- **curl** — atualização do script.
- **FFmpeg** — conversão opcional de áudio.
- **Git** — baixar e atualizar o repositório.

## Comunidade

Obrigado a quem testou, enviou logs e relatou problemas sem publicar conteúdo de jogos. Cada relato em `COMPATIBILIDADE.md` ajuda a melhorar a wiki.

Para detalhes de licenças de terceiros, consulte os repositórios oficiais dos projetos acima.
