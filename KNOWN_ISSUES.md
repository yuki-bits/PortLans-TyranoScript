# Bugs conhecidos e limitações

Problemas descritos por **tipo de projeto e tipo de falha**, sem nomes de títulos. Se encontrou algo parecido, veja como relatar no final.

Legenda: **confirmado**, **em investigação**, **contornado**.

---

## 1. Xwayland em software limita os quadros

- **Afetado:** todos os projetos neste hardware.
- **Sintoma:** o jogo aparece, mas o cursor atrasa e o log mostra `xwayland glamor: GBM backend ... not available` e `event processing lagging behind`.
- **Status:** confirmado em teste real com projeto pesado; é uma limitação do ambiente, não do PortLans.
- **Medição:** média ~22 FPS, mediana ~17, pico ~57 e mínimo ~1 ao carregar cena. O modo headless chegou a ~44 FPS, mas **sem imagem** — por isso não é usado.
- **Solução:** nenhuma que garanta 60 FPS. Use `--diag` para medir; mantenha o launcher GPU padrão.

## 2. Perfil do Chromium em RAM

- **Afetado:** todos os projetos em cartão FAT32/exFAT.
- **Sintoma:** sem o trap de saída, o progresso some ao desligar.
- **Causa:** `SingletonLock` do Chromium usa symlink, que esses sistemas de arquivos não suportam.
- **Status:** contornado — perfil em `/tmp` e cópia de volta para `userdata/` na saída.
- **Atenção:** saia com **Select + Start**; não use o botão de energia.

## 3. Áudio `.m4a` / `.aac` sem som

- **Afetado:** projetos vindos de APK Android com trilha nesses formatos.
- **Sintoma:** música e efeitos não tocam.
- **Status:** contornado.
- **Solução:** `pkg install ffmpeg` e gere de novo com `--audio-ogg`.

## 4. Arquivo não encontrado por MAIÚSCULO/minúsculo

- **Afetado:** projetos cujos `.ks` referem arquivos com grafia diferente da real.
- **Sintoma:** `ERR_FILE_NOT_FOUND`, às vezes só em determinado cartão.
- **Causa:** exFAT/FAT32 não diferenciam caixa; ext4 diferenciam.
- **Status:** contornado.
- **Solução:** gere de novo com `--ajustar-caixa`.

## 5. Falta de memória em 1 GB

- **Afetado:** projetos com imagens muito grandes ou muitos assets carregados.
- **Sintoma:** o jogo fecha sozinho; no log aparece `out of memory` ou `Killed`.
- **Status:** em investigação; depende do projeto.
- **Solução:** ative ZRAM no sistema, reduza `--escala`, feche outros apps.

## 6. Casca já possui `cordova.js` antigo

- **Afetado:** projetos que vêm com um shim de outro port.
- **Sintoma:** `deviceready` nunca dispara; tela parada no carregamento.
- **Status:** contornado — o PortLans reescreve `cordova.js` do zero e registra `inject-js-end` no `package.json`.

## 7. Erros `out` / `in` em `libs.js`

- **Afetado:** projetos que chamam estruturas de cena ainda não inicializadas perto do fechamento.
- **Sintoma:** mensagens `Cannot read properties of undefined (reading 'out'/'in')` no log, geralmente ao sair.
- **Status:** informativo na maioria dos casos; o jogo já estava aberto e jogável.
- **Solução:** se aparecer durante o uso e travar, anote o momento e relate com o log.

## 8. Westonpack sem glamor acelerado

- **Afetado:** H700 com Westonpack 0.2.x.
- **Sintoma:** aviso de fallback para software no log.
- **Status:** conhecido e documentado pela própria wiki do Westonpack como recurso em desenvolvimento.
- **Solução:** manter `drm gl kiosk crusty_x11egl` e `--use-gl=egl`. Não use `--disable-gpu`.

---

## Como relatar

Abra uma issue com:

- modelo do aparelho e versão do sistema;
- versão do PortLans e do NW.js que você colocou;
- classe do resultado (liso / mediano / travado);
- o `log.txt` relevante, **sem dados pessoais e sem arquivos de jogos**.

Não publique nomes de projetos, APKs, saves ou links de download.
