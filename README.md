# PortLans TyranoScript / NW.js — versão 0.1-beta

> **Status:** Versão `0.1-beta` (boot nativo, saves em RAM e tela esticada 640×480 validados)

Ferramenta e **wiki aberta** que, a partir de **uma cópia sua** de um jogo ou visual novel feito em **TyranoScript / HTML5 / NW.js**, gera um **port nativo ARM64 de uso pessoal** para consoles **Anbernic RG35XX 2024 (H700) / R36S** rodando **Knulli / ArkOS + Westonpack**. Tudo é feito direto do **celular ou tablet Android**, usando o **Termux** (sem precisar de PC).

> **English (short):** PortLans TyranoScript builds a personal-use native ARM64 port of a TyranoScript / NW.js game you own (APK or folder) for Anbernic/R36S handhelds running Knulli/PortMaster + Westonpack, directly from an Android device via Termux. Ports are for your own device only.

---

## Antes de tudo: leia isto

- **Uso pessoal.** O port é para o seu aparelho, feito a partir da sua cópia original. **Não é pacote para distribuir.**
- **Não envie** os ports gerados ao PortMaster nem a outros catálogos ou repositórios.
- O PortLans **não inclui jogos**, **não inclui binários proprietários protegidos** (`nw`, `libs/` ou `weston_pkg`) e **não remove proteções**.
- Use apenas jogos que você possui, respeitando as leis e licenças do seu país.
- É um projeto **hobista, didático e em beta**. O funcionamento base já está validado em 1 GB de RAM e agora evoluímos as otimizações. Veja o [KNOWN_ISSUES.md](KNOWN_ISSUES.md).

---

## Para quem é este projeto (Projeto Wiki)

Foi feito por um hobista, **de leigo para leigo**. Além de montar a "casca" pronta do port no Termux, este repositório funciona como uma **wiki passo a passo** explicando cada peça por baixo dos panos (lançador `.sh`, compositor `Westonpack`, saves em RAM `/tmp`, injeção `cordova.js` com `MutationObserver` e controles `.gptk`).

- **[Tutorial completo + Explicação linha por linha do `.sh`](docs/TUTORIAL.md)**
- **[Guia de Otimizações Futuras (1 GB de RAM / H700)](docs/OTIMIZACOES-FUTURAS.md)**

---

## O que ele faz

- **Lê APK ou pasta de jogo:** extrai `assets/www` de um APK TyranoScript / Cordova ou copia uma pasta de jogo (Windows, Linux ou Android). APKs de RPG Maker MV/MZ são recusados com aviso para você usar o `PortLans-RPGMAKER-MV-MZ`.
- **Normaliza e limpa o pacote:** ajusta nomes de pastas/arquivos para minúsculo (padrão Linux) e limpa sobras de Windows/Android (`*.exe`, `*.dll`, `nw.pak`, `icudtl.dat`, `cordova.js` antigo).
- **Monta a "Casca" nativa ARM64 (`package.json` + `cordova.js`):** injeta `"inject_js_end": "cordova.js"` sem editar o `index.html` original, cria o shim Cordova/Android para não travar no boot, trava o limite de heap V8 (`--max-old-space-size=256`) e força a tela cheia esticada `640×480` via `MutationObserver`.
- **Integra sua base ARM64 automaticamente:** se você colocar o binário `nw`, a pasta `libs/` e o `weston_pkg_0.2.squashfs` uma única vez na pasta 3, todo port novo já recebe esses arquivos prontos.
- **Configura controles e saves seguros em RAM (`/tmp`):** gera o `.gptk` com mouse no D-Pad/analógico e cria o lançador `.sh` isolando o perfil do Chromium em `/tmp` (evita travamentos de `SingletonLock` em cartões FAT32/exFAT) e salvando o progresso no cartão SD ao sair com **Select + Start**.
- **Diagnostica logs de erro (`correcao-tyrano`):** analisa o `log.txt` colocado na pasta 5 (bibliotecas `.so` ausentes, `SingletonLock`, estouro de RAM) e gera o relatório na pasta 6.

### Componentes da "Casca" injetada

| Componente | Função |
|---|---|
| `package.json` (`inject_js_end`) | Carrega `cordova.js` no fim da página sem alterar o `index.html` do jogo, define janela `640×480` e limita a heap V8 a `256 MB`. |
| `cordova.js` (Shim Mobile) | Simula `window.cordova`, `navigator.app` e o evento `deviceready` para jogos extraídos de APK não travarem no boot. |
| `MutationObserver` (Tela Cheia) | Vigia `#tyrano_base` e força escala `640×480` sem faixas pretas de jogos 16:9, mantendo o clique do cursor alinhado nos botões. |
| Perfil em RAM (`/tmp`) | Roda `--user-data-dir` na memória RAM (`/tmp`) durante o jogo e copia `savedata/Default` de volta ao cartão SD ao sair. |
| `game.gptk` (Controles) | Mapeia D-Pad/analógico para mouse, `A` clique esquerdo, `B` clique direito, `L2` cursor lento (precisão) e `Y` (`Ctrl`) para pular diálogos. |
| Logger `--diag` (opcional) | Mede FPS e uso de memória `jsHeap` a cada 15 segundos direto no `log.txt`. |

### Tamanho da tela

- **Padrão (esticado `640×480`):** mantém a resolução interna do jogo e estica `#tyrano_base` via `MutationObserver` até preencher toda a tela 4:3 sem barras pretas.
- **`--sem-esticar`:** mantém o shim do Cordova para abrir o jogo, mas desativa o esticamento forçado (mantém a proporção original do jogo).

---

## Instalação rápida

Você precisa de um **celular ou tablet Android** e do **Termux** (instale pelo **F-Droid** ou GitHub; a versão da Play Store está desatualizada). Depois:

```sh
pkg install -y git
git clone https://github.com/yuki-bits/PortLans-TyranoScript
cd PortLans-TyranoScript
bash instalar.sh
```

---

## Como atualizar

**Jeito mais fácil (online):**

```sh
portlans-tyrano --atualizar
```

Ele compara a sua versão com a do GitHub. Se houver uma nova, salva um backup da versão atual em `_sistema/backup/` e atualiza sem tocar nos seus ports nem nos seus logs.

**Jeito pelo repositório (quem instalou com `git clone`):**

```sh
cd PortLans-TyranoScript
git pull
bash instalar.sh
```

---

## Comandos principais

| Comando | Para quê |
|---|---|
| `portar-tyrano` | Gera a casca e o port a partir do APK ou da pasta colocada na pasta 1. |
| `correcao-tyrano` | Lê os logs da pasta 5 e prepara o diagnóstico na pasta 6. |
| `portlans-tyrano --verificar` | Confere se o Termux, Python, pastas e base `nw` + `libs/` estão prontos. |
| `portlans-tyrano --atualizar` | Baixa a versão mais recente do GitHub e atualiza (faz backup antes). |
| `portlans-tyrano --help` | Lista todas as opções (`--sem-esticar`, `--diag`, `--webp`, `--audio-ogg`). |

---

## Pastas no Android (em `/storage/emulated/0/PortLans-Tyrano/`)

| Pasta | Para quê |
|---|---|
| `1 - Coloque seu APK ou jogo aqui` | Entrada: coloque aqui o APK ou a pasta extraída do jogo TyranoScript / HTML5. |
| `2 - Jogos portados` | Saída: pasta do port pronto + arquivo `.sh`. Copie ambos para `roms/ports/` do aparelho. |
| `3 - Base NWjs e Westonpack` | Coloque aqui uma única vez sua base ARM64 (`nw`, `libs/` e `weston_pkg_0.2.squashfs`) para cópia automática. |
| `4 - Log do codigo (Termux)` | Log de cada port gerado no Termux. |
| `5 - Correcao de jogo` | Coloque aqui o `log.txt` de algum jogo que falhou no console. |
| `6 - Correcoes prontas` | Uma pasta por jogo com o diagnóstico (`RELATORIO.txt`) e o `log_lido.txt`. |
| `_sistema` | Scripts internos e backups de atualização do PortLans TyranoScript. |

---

## O que o PortLans **não** faz

- Não apaga nem altera a cópia original do seu jogo (trabalha sempre sobre uma cópia).
- Não distribui o binário `nw`, bibliotecas `.so` de terceiros nem o `weston_pkg_0.2.squashfs` dentro do GitHub.
- Não garante que visual novels pesadas em Full HD rodem sem otimização prévia de imagens/áudio em 1 GB de RAM.
- Não salva progresso se você desligar o aparelho direto no botão físico em vez de sair pelo **Select + Start** (pois os saves ficam em `/tmp` até o encerramento normal).

---

## Documentação

- [Tutorial completo + Explicação linha por linha do `.sh`](docs/TUTORIAL.md)
- [Guia de Otimizações Futuras (1 GB de RAM / H700)](docs/OTIMIZACOES-FUTURAS.md)
- [Bugs conhecidos e limitações](KNOWN_ISSUES.md)
- [Compatibilidade: relatos de aparelhos e jogos](COMPATIBILIDADE.md)
- [Agradecimentos e ferramentas usadas](AGRADECIMENTOS.md)
- [Roadmap (próximos passos)](ROADMAP.md)

## Licença

[MIT](LICENSE). Vale para os scripts e documentação do PortLans. Os jogos, o NW.js e o Westonpack pertencem aos seus respectivos autores.
