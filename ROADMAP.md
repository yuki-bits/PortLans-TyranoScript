# Roadmap — PortLans TyranoScript / NW.js

- [x] **v0.1-beta:** Estrutura de pastas no Android, gerador de casca (`package.json` + `cordova.js`), trava de tela esticada `640×480` via `MutationObserver`, saves em `/tmp` e wiki explicativa do `.sh`.
- [ ] **v0.2-beta:** Limite rígido de cache do Chromium (`--disk-cache-size=1048576`), faxina automática de memória (`window.gc()`) no `cordova.js` e opção `--otimizar-img` com Python Pillow para reduzir fundos `bgimage` em aparelhos de 1 GB de RAM.
- [ ] **v0.3-beta:** Conversão automática de áudios `.mp3`/`.wav` pesados para `.ogg` e detecção automática da resolução nativa declarada no `Config.tjs` do TyranoScript.
