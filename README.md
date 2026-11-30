# PortLans TyranoScript — versão 1.0

> **Status:** versão `1.0` — fluxo validado em hardware real de 1 GB de RAM.

Ferramenta e **wiki aberta** que, a partir de **uma cópia sua** de um projeto **TyranoScript / HTML5** (APK ou pasta), gera um **port nativo ARM64 de uso pessoal** para consoles **Anbernic RG35XX 2024 (H700) / R36S** rodando **Knulli / ArkOS + NW.js + Westonpack**. Tudo é feito direto do **celular ou tablet Android**, pelo **Termux**, sem PC.

> **Uso pessoal.** O port é para o **seu aparelho**, feito a partir da **sua cópia**. Não é pacote para distribuir. **Não envie** ao PortMaster nem a outros catálogos.

> **English (short):** PortLans builds a personal-use ARM64 port of a TyranoScript project you own for Anbernic/R36S handhelds, directly from Android via Termux. It does not distribute games.

---

## A wiki deste projeto

Feita por um hobista, **de leigo para leigo**. Além de montar o port no Termux, este repositório explica **como o port é feito** e por que cada ajuste existe — para você aprender a fazer por conta própria.

- **[Aula completa — pastas, runtime e dicionário técnico](https://yuki-bits.github.io/PortLans-TyranoScript/aula/)** (também em [Markdown](https://github.com/yuki-bits/PortLans-TyranoScript/blob/main/docs/AULA.md))
- **[Tutorial completo](https://github.com/yuki-bits/PortLans-TyranoScript/blob/main/docs/TUTORIAL.md)**
- **[Como funciona, etapa por etapa](https://github.com/yuki-bits/PortLans-TyranoScript/blob/main/docs/COMO-FUNCIONA.md)**
- **[Instalação no Termux](https://github.com/yuki-bits/PortLans-TyranoScript/blob/main/docs/INSTALACAO-NO-TERMUX.md)**
- **[Correção automática por log](https://github.com/yuki-bits/PortLans-TyranoScript/blob/main/docs/CORRECAO-AUTOMATICA.md)**
- **[Limitações e desempenho](https://github.com/yuki-bits/PortLans-TyranoScript/blob/main/COMPATIBILIDADE.md)**
- **[Bugs conhecidos](https://github.com/yuki-bits/PortLans-TyranoScript/blob/main/KNOWN_ISSUES.md)**

---

## Comece em 5 minutos

> Android + Termux + uma cópia sua de um projeto TyranoScript + NW.js ARM64 escolhido por você.

```sh
pkg install -y git
git clone https://github.com/yuki-bits/PortLans-TyranoScript
cd PortLans-TyranoScript
bash instalar.sh
PortLansTyranoScript --verificar
```

1. Baixe o **NW.js ARM64 oficial** (`nwjs-<versao>-linux-arm64.tar.gz`), extraia e coloque a pasta `nwjs/` (com o executável `nw`) em `/storage/emulated/0/PortLans-Tyrano/3 - Base NWjs e Westonpack/`.
2. Coloque seu APK ou pasta de projeto em `1 - Coloque seu APK ou jogo aqui`.
3. No Termux, digite **somente**:
   ```sh
   PortLansTyranoScript "Nome do Jogo"
   ```
4. O script cria, em `2 - Jogos portados`, a **pasta amarela com o nome informado** e o **launcher `.sh` com o mesmo nome**.
5. Copie a pasta e o `.sh` para `roms/ports/` do console, mesclando e sem apagar saves.

### O que é manual e o que é automático

| Manual (você) | Automático (o script) |
|---|---|
| Colocar o projeto na pasta 1 | Baixar as ~282 bibliotecas ARM64 do Debian Bookworm |
| Colocar o `nwjs/` na pasta 3 | Gerar casca, `package.json`, `cordova.js` e CSS |
| Informar o nome no comando | Gerar launcher, `game.gptk` e configuração GPU |
| — | Copiar `nwjs/` + `libs/` para dentro da pasta do port |
| — | Auditar o resultado e avisar o desempenho esperado |

O script **não escolhe versão de NW.js**, **não baixa jogos** e **não inventa nome**.

---

## Como o port roda no RG35XX / R36S

Entender isso ajuda a diagnosticar qualquer problema depois.

1. O `.sh` carrega o `control.txt` do PortMaster para saber onde estão `controlfolder`, `$ESUDO` e `$GPTOKEYB`.
2. Monta o `weston_pkg_0.2.squashfs` em `/tmp/weston_pkg` — é o compositor que dá uma janela gráfica ao NW.js.
3. Copia `userdata/` para `/tmp/<nome>_userdata` (RAM). Cartões FAT32/exFAT não suportam o `SingletonLock` do Chromium.
4. O `gptokeyb` traduz os botões físicos em mouse/teclado usando o `game.gptk` que o script colocou **dentro da pasta do port**.
5. O launch usa `drm gl kiosk crusty_x11egl`, `--use-gl=egl`, **sem** `--disable-gpu`, `env -u DBUS_SESSION_BUS_ADDRESS` e `--enable-logging=stderr`.
6. Ao sair, o trap salva o perfil de volta em `userdata/`, mata `wp_weston`/`seatd` e devolve o vídeo ao menu.

Saia sempre com **Select + Start** para garantir o save. Desligar no botão de energia pode perder progresso.

---

## Desempenho: liso, mediano ou travado

O gargalo deste tipo de projeto no H700 não é a velocidade do processador e sim a combinação **NW.js + Xwayland em software**. A tela aparece, mas o compositor tem limite de quadros.

| Classe | O que você vê | Causa provável | O que fazer |
|---|---|---|---|
| **Liso** | Abre, navega e salva sem travar | Projeto leve; poucas imagens grandes e áudio comprimido | Nada. Aproveite. |
| **Mediano** | Abre e dá para jogar, mas com pausas em trocas de cena e cursor com atraso | Xwayland em software; muitas imagens carregadas; `event processing lagging behind` no log | Use `--diag`, reduza `--escala` se a imagem ficar grande, feche outros apps. Não espere 60 FPS. |
| **Travado** | Não abre, fica em tela preta ou fecha sozinho | assets muito pesados para 1 GB; `.m4a` sem conversão; diferença de MAIÚSCULO/minúsculo no cartão | Rode `correcao-tyrano` com o `log.txt`; gere de novo com `--audio-ogg` ou `--ajustar-caixa`. |

**Teto medido em projeto pesado:** média ~22 FPS, mediana ~17, pico ~57 e queda a ~1 ao carregar cena, em RG35XX Plus / Knulli scarab / Westonpack 0.2.7.1. O modo headless chegou a ~44 FPS, mas sem imagem — por isso o launcher insiste no modo com GPU. Veja [COMPATIBILIDADE.md](https://github.com/yuki-bits/PortLans-TyranoScript/blob/main/COMPATIBILIDADE.md).

Não existe troca de versão do NW.js que transforme um caso **mediano** em **liso**: o limite é o Xwayland desenhando em software neste hardware.

---

## O que ele faz

- **Lê APK, ZIP ou pasta** e localiza a raiz do projeto TyranoScript (`tyrano/`, `index.html`).
- **Limpa sobras** de Windows/Android sem alterar nomes de arquivos do jogo.
- **Gera a casca**: `package.json` com `inject-js-end -> cordova.js`, shim de `deviceready`, CSS de centralização.
- **Ajusta resolução** pelo `--force-device-scale-factor`, calculado a partir da largura real do projeto.
- **Baixa as bibliotecas ARM64** e resolve symlinks (exFAT/FAT32 não guardam symlink).
- **Gera controles**: D-pad move o cursor, A clica, B botão direito, Start Enter, Select Esc.
- **Gera o launcher definitivo** já com as flags que funcionam e um `trap` que preserva saves.

### Opções avançadas

| Opção | Quando usar |
|---|---|
| `--entrada=caminho` | Escolher um APK/pasta específico quando há mais de um item na pasta 1 |
| `--nome=Nome` | Alternativa ao nome posicional |
| `--escala=0.5` | A imagem ficou grande/pequena demais (conta: 640 ÷ largura do projeto) |
| `--sem-esticar` | Mantém a proporção original com faixas pretas |
| `--audio-ogg` | Áudio `.m4a`/`.aac` não toca (precisa de `ffmpeg`) |
| `--ajustar-caixa` | O log acusa arquivo não encontrado por MAIÚSCULO/minúsculo |
| `--diag` | Escreve FPS e memória no `log.txt` |
| `--montar-base` | Confere o NW.js manual e baixa as libs (uma vez) |
| `--verificar` | Diz o que falta no Termux |

---

## Comandos no Termux

| Comando | Para quê |
|---|---|
| `PortLansTyranoScript "Nome do Jogo"` | Gera o port com o nome informado |
| `PortLansTyranoScript --montar-base` | Confere o NW.js e baixa as libs |
| `PortLansTyranoScript --verificar` | Confere o ambiente |
| `PortLansTyranoScript --atualizar` | Atualiza o script (faz backup antes) |
| `correcao-tyrano` | Lê os logs da pasta 5 e gera o diagnóstico na pasta 6 |

Os atalhos `portlans-tyrano` e `correcao-tyrano` continuam funcionando para quem já os usava.

---

## Pastas no celular (`/storage/emulated/0/PortLans-Tyrano/`)

| Pasta | Para quê |
|---|---|
| `1 - Coloque seu APK ou jogo aqui` | Entrada: seu APK, ZIP ou pasta de projeto |
| `2 - Jogos portados` | Saída: pasta amarela + launcher `.sh` |
| `3 - Base NWjs e Westonpack` | `nwjs/` manual e `libs/` automáticas |
| `4 - Log do codigo (Termux)` | Log de cada geração |
| `5 - Correcao de jogo (coloque os logs aqui)` | `log.txt` trazido do console |
| `6 - Correcoes prontas (pegue aqui, por jogo)` | Diagnóstico e arquivos corrigidos |
| `_sistema` | Cópia interna do script e backups |

---

## O que o PortLans NÃO faz

- Não inclui jogos, binários de jogos nem conteúdo protegido.
- Não remove DRM, não descriptografa assets e não burla licenças.
- Não garante que todo projeto TyranoScript rode: engines e recursos variam.
- Não envia nada ao console automaticamente — a cópia é manual, por você.
- Não transforma o gargalo do Xwayland em 60 FPS.

---

## Diagnóstico: travou?

1. Copie o `log.txt` da pasta do port no console.
2. Coloque em `5 - Correcao de jogo (coloque os logs aqui)`.
3. Rode `correcao-tyrano`.
4. Leia o resultado em `6 - Correcoes prontas (pegue aqui, por jogo)`.

Ao pedir ajuda, informe modelo do aparelho, versão do Knulli, versão do PortLans, sintoma e log — **sem dados pessoais e sem arquivos de jogos**.

---

## Créditos e licença

Idealização e scripts: [yuki-bits](https://github.com/yuki-bits). Runtime: [NW.js](https://nwjs.io/). Compositor: Westonpack/CrustyGBM. Integração e controles: PortMaster e gptokeyb. Bibliotecas: Debian Bookworm arm64. Sistemas alvo: Knulli e ArkOS.

MIT para scripts e documentação. O projeto TyranoScript, o NW.js e o PortMaster pertencem aos seus respectivos autores. Veja [AGRADECIMENTOS.md](https://github.com/yuki-bits/PortLans-TyranoScript/blob/main/AGRADECIMENTOS.md).
