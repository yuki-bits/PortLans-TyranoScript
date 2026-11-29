# PortLans TyranoScript / NW.js — versão 0.1-beta

> **Status: Versão `0.1-beta` (em desenvolvimento e testes iniciais).**

Ferramenta e **wiki aberta** que, a partir de **uma cópia sua** de uma **visual novel** feita em **TyranoScript / HTML5 / NW.js**, gera um **port de uso pessoal** para consoles **Anbernic RG35XX 2024 (H700) / R36S** com **Knulli + PortMaster + Westonpack**. Tudo é feito direto do **celular ou tablet Android**, usando o **Termux**.

> English (short): PortLans TyranoScript (`0.1-beta`) builds a personal-use native ARM64 port of a TyranoScript / NW.js visual novel you own (APK or folder) for Anbernic/R36S handhelds running Knulli/PortMaster + Westonpack, from an Android device via Termux. Ports are for your own device only.

---

## Antes de tudo: leia isto

- **Uso pessoal.** O port é para o seu aparelho, feito a partir da sua cópia original. **Não é pacote para distribuir.**
- **Não envie** os ports gerados ao PortMaster nem a outros catálogos ou repositórios.
- O PortLans **não inclui jogos**, **não remove proteções** e **não descriptografa** arquivos.
- Use apenas visual novels que você possui, respeitando as leis e licenças do seu país.
- Projeto **hobista, didático e em fase `0.1-beta`**. Confira os detalhes em [Status dos testes](#status-dos-testes).

---

## Para quem é este projeto

Feito por um hobista, **de leigo para leigo**. Além de montar o port, o repositório é uma **wiki**: o **[TUTORIAL](docs/TUTORIAL.md)** explica cada peça (lançador `.sh`, Westonpack, NW.js, saves em RAM, `cordova.js`, controles `.gptk`) e registra os 6 problemas que apareceram no primeiro port e como foram resolvidos.

---

## O que ele faz

- Lê um **APK** (extrai `assets/www`), um **ZIP** ou uma **pasta da visual novel** (Windows, Linux ou Android). Projetos em **RPG Maker** são recusados com aviso (use o PortLans RPG Maker MV/MZ).
- **Limpa sobras** de Windows/Android (`*.exe`, `*.dll`, `nw.pak`, `icudtl.dat`, `cordova.js` antigo…). **Não renomeia arquivos** (veja abaixo por quê).
- **Gera a casca NW.js:** `package.json` (640×480, tela cheia, flags de economia de RAM) e um `cordova.js` com *shim* de Cordova/Android, para a visual novel não ficar esperando o evento `deviceready`.
- **Calcula a escala** (640 ÷ largura da tela do projeto, lida do `Config.tjs`) e injeta no `index.html` o CSS que centraliza a imagem na tela.
- **Cria o `game.gptk`:** D-pad vira mouse, `A` clique esquerdo, `B` clique direito, `L2` cursor lento.
- **Cria o lançador `.sh`:** monta o Westonpack, roda o NW.js com `LD_LIBRARY_PATH` só no processo do jogo, mantém o perfil do Chromium em `/tmp` (RAM) e devolve os saves ao cartão SD ao sair.
- **Confere MAIÚSCULO/minúsculo** entre o que os `.ks` pedem e os arquivos reais (`--ajustar-caixa` corrige).
- **Lê logs de erro** (`correcao-tyrano`) e escreve um diagnóstico por projeto.
- **Monta a base** (NW.js ARM64 + ~282 bibliotecas do Debian) uma única vez, com `--montar-base`.

### Por que não converte nomes para minúsculas nem `.webp` para `.png`?

Os roteiros `.ks` chamam arquivos com a caixa original (`BG01.png`). Renomear tudo para minúsculas quebraria o carregamento. Já o NW.js (Chromium) lê WebP nativamente, e converter imagens quebraria as referências.

### Tamanho da tela

- **Padrão:** o Chromium roda com `--force-device-scale-factor` = 640 ÷ largura do projeto (ex.: 960 → 0,67; 1280 → 0,5) e a tela fica centralizada. Pode sobrar faixa preta se a proporção não for 4:3.
- **`--escala=N`:** escolhe o fator na mão (ex.: `--escala=0.5`).
- **`--esticar` (experimental):** além da escala, estica o `#tyrano_base` até preencher a tela. **Ainda não validado no console.**

---

## Instalação rápida

Você precisa de um **celular/tablet Android** e do **Termux** (instale pelo **F-Droid**; a versão da Play Store está desatualizada). Depois:

```sh
pkg install -y git
git clone https://github.com/yuki-bits/PortLans-TyranoScript
cd PortLans-TyranoScript
bash instalar.sh
portlans-tyrano --montar-base   # só na primeira vez (baixa ~650 MB no total)
```

Depois é só colocar a visual novel na pasta 1 e digitar `portar-tyrano`. O passo a passo completo está no **[TUTORIAL](docs/TUTORIAL.md)**.

No console você também precisa do **PortMaster** instalado e do `weston_pkg_0.2.squashfs` em `PortMaster/libs` (o PortMaster costuma baixar sozinho).

---

## Como atualizar

```sh
portlans-tyrano --atualizar
```

Compara com a versão do GitHub, pergunta se quer atualizar, guarda backup em `_sistema/backup/` e não mexe nos seus ports nem logs. Quem instalou com `git clone` também pode rodar `git pull` e `bash instalar.sh`.

---

## Comandos principais

| Comando | Para quê |
|---|---|
| `portar-tyrano` | Porta tudo o que estiver na pasta 1. |
| `correcao-tyrano` | Lê os logs da pasta 5 e escreve o diagnóstico na pasta 6. |
| `portlans-tyrano --montar-base` | Baixa o NW.js ARM64 e monta as libs (uma vez). |
| `portlans-tyrano --verificar` | Diz o que falta no seu Termux. |
| `portlans-tyrano --atualizar` | Atualiza pelo GitHub (com backup). |
| `portlans-tyrano --help` | Lista as opções. |

Opções de port: `--escala=N`, `--esticar`, `--diag` (FPS e memória no log), `--audio-ogg` (converte `.m4a`/`.aac` e ajusta os `.ks`), `--ajustar-caixa`.

---

## Pastas no Android (`/storage/emulated/0/PortLans-Tyrano/`)

| Pasta | Para quê |
|---|---|
| `1 - Coloque seu APK ou jogo aqui` | Entrada: APK, ZIP ou pasta da visual novel. |
| `2 - Jogos portados` | Saída: pasta do port + arquivo `.sh`. Copie ambos para `roms/ports/` do aparelho. |
| `3 - Base NWjs e Westonpack` | Base ARM64 (`nwjs/` e `libs/`), montada uma vez. |
| `4 - Log do codigo (Termux)` | Log de cada port gerado. |
| `5 - Correcao de jogo` | Coloque aqui o `log.txt` de um port que falhou. |
| `6 - Correcoes prontas` | Um diagnóstico por projeto. |
| `_sistema` | Cópia da ferramenta e backups de atualização. |

---

## Simulação de compatibilidade e desempenho (`0.1-beta`)

Estimativa simulada para portáteis com chip **Allwinner H700 / RK3326 e 1 GB de RAM** (como Anbernic RG35XX 2024 e R36S) usando renderização via CPU (`--disable-gpu`) nesta versão `0.1-beta`:

| Estilo de visual novel | Dificuldade | Média de FPS estimada | O que costuma exigir |
|---|---|---|---|
| **Visual novel clássica** (diálogos, fundos 2D e sprites estáticos em 640×480 ou 960×640) | **Fácil** | ~50 – 60 FPS | Funciona direto com `portar-tyrano` e escala automática. |
| **Visual novel HD com transições** (resolução 1280×720, efeitos de câmera, partículas e menus animados) | **Fácil a Médio** | ~35 – 50 FPS | Usar `--escala=0.5` para reduzir o custo de renderização. |
| **Visual novel empacotada em APK** (estrutura Cordova com nomes de arquivos em maiúsculo/minúsculo misturados) | **Médio** | ~40 – 55 FPS | O shim `cordova.js` resolve o boot; usar `--ajustar-caixa` se faltar arquivo. |
| **Visual novel com áudio `.m4a` / `.aac`** (músicas ou vozes fora do padrão `.ogg`) | **Médio** | ~40 – 55 FPS | Usar `--audio-ogg` (requer `ffmpeg` no Termux) para converter e ajustar os `.ks`. |
| **Visual novel pesada** (imagens acima de 2K, muitos plugins JS simultâneos ou vídeos `.mp4` H.264) | **Difícil** | ~15 – 30 FPS (ou instável) | Limite de 1 GB de RAM exige `PORTLANS_V8_MB=192`; vídeos `.mp4` podem não tocar no NW.js padrão. |

---

## Status dos testes (`0.1-beta`)

| Parte | Situação |
|---|---|
| NW.js ARM64 + Westonpack (`drm gl kiosk ""`), libs isoladas, perfil em `/tmp`, escala por `--force-device-scale-factor`, cursor no D-pad | Validado no RG35XX 2024 (Knulli) com visual novel em TyranoScript (960×640) |
| Geração do port (APK/pasta), `cordova.js`, `package.json`, diagnóstico de logs | Testado em projeto de teste no Termux/Linux; falta validar em mais visual novels |
| `--montar-base` | Baseado no clonador validado anteriormente; ainda não rodado nesta versão `0.1-beta` |
| `--esticar`, `--ajustar-caixa`, `--audio-ogg`, roda do mouse (`L1`/`R1` no gptk) | **Não validados** |

Relatos são bem-vindos: abra uma *issue* com **resolução/formato (APK ou pasta), aparelho, versão do Knulli, resultado e o `log.txt`**.

### Limitações conhecidas

- Cada port leva a base junto (`nwjs/` + `libs/`, ~650 MB). Compartilhar a base entre ports é uma melhoria futura.
- Vídeos H.264 (`.mp4`) e áudio `.m4a` podem não tocar no NW.js padrão.
- O primeiro carregamento leva de **15 a 20 segundos** de tela preta.
- Com 1 GB de RAM, visual novels com imagens muito pesadas podem estourar a memória.

---

## Como sair do jogo

Aperte **Select + Start**. Assim o lançador copia os saves de volta ao cartão SD antes de fechar.

---

## Créditos

Tudo o que tornou este projeto e o funcionamento dos ports possíveis:

- **Idealização, scripts e engenharia do PortLans (`0.1-beta`):** [yuki-bits](https://github.com/yuki-bits) (`yuki-semsei`)
- **Runtime / Motor de execução:** [NW.js](https://nwjs.io/) (`linux-arm64`, baseado em Chromium + Node.js)
- **Compositor gráfico e camada de vídeo:** [Westonpack](https://github.com/PortsMaster/PortMaster-New) (`weston_pkg_0.2.squashfs` com CrustyGBM / OpenGL ES no H700)
- **Integração com o console e mapeamento de controles:** [PortMaster](https://portmaster.games/) (`control.txt`, `pm_platform_helper`, `pm_finish`) e **gptokeyb** (`game.gptk` mapeando D-pad e botões para mouse e teclado)
- **Bibliotecas Linux ARM64:** [Debian Bookworm (`arm64`)](https://www.debian.org/) (~282 pacotes `.so` de NSPR, NSS, GTK-3, X11, ALSA e PulseAudio extraídos com *symlinks* resolvidos para funcionar em exFAT/FAT32)
- **Sistemas operacionais alvo:** [Knulli](https://knulli.org/) e ArkOS (portáteis Anbernic RG35XX 2024 / R36S)
- **Ambiente de build direto no Android:** [Termux](https://termux.dev/) (Bash, Python 3, `curl`, `binutils`, `tar`, `zstd`, `xz-utils` e [FFmpeg](https://ffmpeg.org/) para conversão opcional de áudio)
- **Camada de compatibilidade mobile:** Shim próprio em `cordova.js` desenvolvido no PortLans para emular o evento `deviceready` e APIs básicas de APKs TyranoScript
- **Comunidade:** Comunidade PortMaster e entusiastas de portáteis Linux ARM64 que documentam soluções para dispositivos de 1 GB de RAM.

---

## Licença

MIT para os scripts e a documentação do PortLans. As visual novels, o NW.js, o PortMaster e o Westonpack pertencem aos seus respectivos autores.

