# Tutorial — PortLans TyranoScript / NW.js (`0.1-beta`)

Para quem nunca fez port. Cada passo diz **o que fazer** e **o que você deve ver**. Lembrete: o port é de **uso pessoal**, a partir da **sua cópia** da visual novel.

---

## Parte 1 — Preparar o celular (uma vez)

1. Instale o **Termux** pelo **F-Droid**.
2. No Termux:
   ```sh
   pkg install -y git
   git clone https://github.com/yuki-bits/PortLans-TyranoScript
   cd PortLans-TyranoScript
   bash instalar.sh
   ```
   Toque em **Permitir** quando pedir acesso ao armazenamento. *Você deve ver:* "Instalacao concluida!".
3. Confira:
   ```sh
   portlans-tyrano --verificar
   ```
   *Você deve ver:* linhas `[OK]`. O que estiver `[FALTA]` tem o comando para instalar ao lado.

## Parte 2 — Montar a base (uma vez)

```sh
portlans-tyrano --montar-base
```

Baixa o **NW.js ARM64** e resolve ~282 bibliotecas do Debian Bookworm. Pode demorar alguns minutos; use Wi-Fi. *Você deve ver:* "Concluido! N bibliotecas prontas" e as pastas `nwjs/` e `libs/` dentro de `PortLans-Tyrano/3 - Base NWjs e Westonpack/`.

Se você já tem `nwjs/` e `libs/` prontas de um port anterior, apenas copie as duas pastas para lá.

## Parte 3 — Portar uma visual novel

1. Coloque o **APK**, o **ZIP** ou a **pasta** da visual novel em `1 - Coloque seu APK ou jogo aqui`.
2. No Termux:
   ```sh
   portar-tyrano
   ```
3. O log mostra 8 etapas: origem → limpeza → casca → áudio → maiúsculas/minúsculas → base → lançador → auditoria. *Você deve ver:* `>> PRONTO` e, em `2 - Jogos portados`, a pasta do port e o `NomeDoProjeto.sh`.

Opções úteis (depois do nome, ou use `portlans-tyrano <caminho> <opções>`):

| Opção | Quando usar |
|---|---|
| `--escala=0.5` | A tela ficou grande/pequena demais. A conta é 640 ÷ largura do projeto. |
| `--esticar` | Quer preencher a tela sem faixas pretas (experimental). |
| `--ajustar-caixa` | O log diz que não acha arquivos (maiúsculas/minúsculas). |
| `--audio-ogg` | Os sons `.m4a` não tocam. |
| `--diag` | Quer FPS e memória no log. |

## Parte 4 — Levar para o console

1. Copie **a pasta do port e o arquivo `.sh`** para `roms/ports/` do cartão SD.
2. No console, atualize a lista de jogos e abra o port em *Ports*.
3. Aguarde **15 a 20 segundos** de tela preta no início.
4. Para sair, aperte **Select + Start** (isso salva o progresso no cartão SD).

Controles padrão: D-pad move o cursor, `A` clique esquerdo, `B` clique direito, `L2` segura para cursor lento, `L1` = Ctrl (pular texto), `Start` = Enter, `Select` = Esc.

## Parte 5 — Se travar

1. Pegue `log.txt` dentro da pasta do port (no SD) e coloque em `5 - Correcao de jogo`.
2. No Termux: `correcao-tyrano`.
3. Abra `6 - Correcoes prontas/<nome>/DIAGNOSTICO.txt`.

O diagnóstico reconhece os problemas descritos na Parte 7. Ele **não** altera os arquivos sozinho: depois de ler, gere o port de novo com a opção indicada.

---

## Parte 6 — Como o lançador `.sh` funciona (por baixo dos panos)

1. **Acha o PortMaster** e carrega `control.txt` (isso define `$ESUDO`, `$GPTOKEYB`, `$directory`…).
2. **Grava tudo em `log.txt`** dentro da pasta do port.
3. **Monta o Westonpack** (`weston_pkg_0.2.squashfs`) em `/tmp/weston_pkg`. O Westonpack é o "compositor" que dá uma janela gráfica para o NW.js.
4. **Copia `userdata/` para `/tmp/<nome>_userdata`** (RAM), para o Chromium criar seus arquivos de trava sem erro.
5. **Liga o `gptokeyb`**, que traduz botões em mouse/teclado usando o `game.gptk`.
6. **Roda o port**:
   `westonwrap.sh drm gl kiosk "" env LD_LIBRARY_PATH=… nw --no-sandbox … www/`
   - `drm gl kiosk ""` são os **4 parâmetros** obrigatórios do westonwrap.
   - O `LD_LIBRARY_PATH` vai **só** dentro do `env … nw`.
   - `--js-flags="--max-old-space-size=256"` limita a memória do JavaScript.
7. **Ao sair**, copia o perfil de volta para `userdata/` no SD, desmonta o Westonpack, mata `wp_weston` e `seatd` e devolve o vídeo ao menu.

### O que é o `cordova.js`?

APKs feitos em TyranoScript ficam esperando o evento `deviceready` do Android. O PortLans cria um `cordova.js` que finge ser o Cordova, dispara `deviceready` e cobre as chamadas mais comuns (`navigator.app`, `device`, `StatusBar`…). O `package.json` também aponta `inject-js-end` para ele, para funcionar mesmo que o `index.html` da versão de PC não o chame (o script se protege para não rodar duas vezes).

---

## Parte 7 — Diário de engenharia: os 6 problemas do primeiro port

Registrados durante os testes iniciais com uma visual novel em TyranoScript (RG35XX 2024, Knulli, 1 GB de RAM, sem analógicos). O motor escolhido foi o **NW.js oficial ARM64** (`v0.120.0`), depois de descartar o `pmjs` por faltar suporte a APIs de navegador que o TyranoScript usa.

| # | Sintoma no log | Causa | Solução |
|---|---|---|---|
| 1 | `Unknown GL option …/nw` e `Exit code 127` | O `westonwrap.sh` exige **4 parâmetros** antes do executável; com 3, ele leu o `nw` como opção gráfica | Sempre `drm gl kiosk ""` |
| 2 | `Failed to init output pixman state`, tela preta/congelada | No H700 o Westonpack usa CrustyGBM (janela SDL2 OpenGL ES) e rejeita software (`pixman`); ao abortar, o `seatd` prendia o terminal | `drm gl kiosk ""` + limpeza `killall -9 wp_weston seatd` e `ioctl 0x4B3A` no `/dev/tty1` |
| 3 | `error while loading shared libraries: libnspr4.so` | O Knulli não tem bibliotecas de navegador (NSPR, NSS, GTK-3, X11…) | Pasta `libs/` com ~282 libs do Debian Bookworm, com *symlinks* convertidos em arquivos reais (exFAT/FAT32 e Android não guardam symlink); `libc6`, `libstdc++6`, `libgcc-s1` ficam de fora |
| 4 | `Can't load EGL/GL library on window creation` | `LD_LIBRARY_PATH` global fez o Weston carregar o `libEGL.so` do NW.js em vez do driver Mali | `LD_LIBRARY_PATH` só no `env … nw` |
| 5 | `Failed to create …/SingletonLock: Function not implemented (38)` | exFAT/FAT32 não suportam o symlink que o Chromium usa para travar o perfil | Perfil em `/tmp` (RAM) e cópia dos saves de volta ao sair |
| 6 | Tela travada esperando `deviceready`; resolução maior que 640×480; pouca RAM | APK espera Cordova; painel 4:3 pequeno; 1 GB | `cordova.js` shim; `--force-device-scale-factor`; `--max-old-space-size=256`, `--disable-gpu`, `--disable-gpu-compositing`, `--disable-dev-shm-usage` |

Escalas de exemplo: 1280×720 → 0,5 · 960×640 → 0,67 · 816×624 → 0,78 · 640×480 → 1,0.

---

## Parte 8 — Maiúsculas e minúsculas

Cartões exFAT/FAT32 não diferenciam `BG01.png` de `bg01.png`; partições ext4 diferenciam. Se o port funciona no cartão mas não em outro sistema de arquivos, ou o log mostra `ERR_FILE_NOT_FOUND`, gere de novo com `--ajustar-caixa`: o PortLans renomeia o **arquivo** para a mesma grafia que o `.ks` usa (só quando é seguro e sem ambiguidade).

---

## Parte 9 — Perguntas rápidas

**Preciso do PC?** Não. Tudo roda no Termux.

**Cada port tem ~650 MB?** Sim, por enquanto (na `0.1-beta`) cada port leva `nwjs/` e `libs/` junto. Compartilhar a base entre ports é uma melhoria planejada.

**O cursor está lento/rápido demais?** Ajuste `mouse_scale` e `mouse_slow_scale` no `game.gptk` do port.

**A tela fica com faixas pretas.** Normal quando a visual novel não é 4:3. Teste `--esticar` e relate o resultado.

**Posso compartilhar meu port?** Não. Ele é para o seu aparelho, a partir da sua cópia.

