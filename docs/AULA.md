# Aula completa — Como nasce um port TyranoScript

Esta é a aula de fundo da wiki. O tutorial te ensina **a fazer**; esta aula te ensina **a entender o que você fez**.
Ela foi escrita para quem nunca programou: cada termo técnico é explicado no momento em que aparece e depois volta
no dicionário do final. Não é necessário saber inglês, Linux ou JavaScript para acompanhar.

> **Regra desta aula:** uso pessoal, a partir de uma cópia sua. Aqui não há nome de projeto, link de download de
> conteúdo protegido nem incentivo à distribuição. O objetivo é aprender como a engrenagem funciona.

---

## Sumário

1. Parte 1 — O que é um port, afinal
2. Parte 2 — As três camadas de um port
3. Parte 3 — O mapa de pastas (uma a uma)
4. Parte 4 — A montagem, passo a passo
5. Parte 5 — Por que as bibliotecas ARM64 existem
6. Parte 6 — Por que o NW.js é manual e o resto é automático
7. Parte 7 — Como o launcher pensa (GPU, tela e saves)
8. Parte 8 — Controles: o que o `game.gptk` traduz
9. Parte 9 — Para que tipo de projeto serve
10. Parte 10 — Como ler um log como um técnico
11. Parte 11 — Dicionário dos termos técnicos
12. Parte 12 — Exercícios para fixar o aprendizado

---

<a id="aula-1"></a>
## Parte 1 — O que é um port, afinal

**Port** é a ação de adaptar um programa escrito para um ambiente a outro ambiente. Aqui, o programa é um projeto
visual feito para navegador/APK e o ambiente de destino é um console Linux de 1 GB de RAM com tela 640×480.

Pense em três palavras que costumam ser confundidas:

| Palavra | O que é | O que acontece aqui |
|---|---|---|
| **Emulação** | Um programa imita outro aparelho (um emulador de Android, por exemplo) | Não é o caminho deste projeto |
| **Port nativo** | O código original roda direto no sistema de destino, sem imitar outro aparelho | É exatamente o que o PortLans monta |
| **Wrapper** | Uma "caixa" que embrulha o programa para ele encontrar o que precisa | É parte do port: o `.sh`, o `cordova.js` e o `game.gptk` são wrappers |

Um port não é uma conversão de jogo. Os arquivos do projeto continuam sendo os mesmos. O que muda é o **ambiente
ao redor deles**: quem executa, quais bibliotecas estão disponíveis, como a tela é desenhada e como os botões
viram cliques.

> **Analogia:** o projeto é o ator; o NW.js é o palco; as bibliotecas são a iluminação e o som; o launcher é o
> diretor que diz onde o palco fica e como a câmera enquadra. O ator não muda — o cenário é preparado para ele.

---

<a id="aula-2"></a>
## Parte 2 — As três camadas de um port

Entender as camadas evita confusão quando algo dá errado. Sempre pergunte: **em qual camada está o problema?**

### Camada 1 — Os dados do projeto

É o que você colocou na pasta 1: `index.html`, a pasta `tyrano/`, arquivos `.ks` (roteiro), imagens, áudio e
`Config.tjs` (configuração de resolução). O script **não inventa nada aqui**. Ele lê, copia e normaliza.

- Se um arquivo falta no original, o port não o recria.
- Se o nome do arquivo tem caixa diferente da chamada no roteiro, o script pode avisar (opção `--ajustar-caixa`).
- Se há conteúdo criptografado, o script **apenas avisa** — não descriptografa.

### Camada 2 — O executador (runtime)

Aqui é o **NW.js**: Chromium (o mesmo núcleo de um navegador) + Node.js empacotados num binário ARM64. Ele é quem
lê o `index.html` e desenha a cena. Você escolhe a versão e coloca o binário na pasta 3 — o script não baixa nem
decide qual usar, porque a escolha é sua e a responsabilidade pela compatibilidade também.

O NW.js sozinho não basta: ele foi compilado para desktop Linux e espera um monte de bibliotecas do sistema.
É por isso que existe a camada 3.

### Camada 3 — O sistema de destino

Knulli ou ArkOS rodam em ARM64 com tela 640×480. O console não traz todas as bibliotecas que o NW.js espera, e o
cartão costuma ser exFAT/FAT32 — sistemas que **não guardam links simbólicos**. O PortLans prepara essa camada:
baixa bibliotecas, resolve links, escreve o launcher com as flags de vídeo que funcionam e cria o arquivo de
controles.

> **Regra de ouro para diagnosticar:** tela preta com erro de `.so` faltando = camada 3. Tela preta com erro de
> JavaScript = camada 2 ou 1. Projeto que nem abre no navegador do celular = camada 1.

---

<a id="aula-3"></a>
## Parte 3 — O mapa de pastas (uma a uma)

Tudo acontece em `/storage/emulated/0/PortLans-Tyrano/`. As pastas numeradas formam um fluxo: **entrada → saída →
base → registros → correção**.

| Pasta | Quem mexe | O que guarda | O que nunca fazer |
|---|---|---|---|
| `1 - Coloque seu APK ou jogo aqui` | **Você** | Sua cópia: APK, ZIP ou pasta do projeto | Não coloque conteúdo de terceiros; não apague o original |
| `2 - Jogos portados` | **Script** (saída) | A pasta amarela do port + o launcher `.sh` | Não apague um port antes de copiar os saves dele |
| `3 - Base NWjs e Westonpack` | **Você** + script | `nwjs/` manual; `libs/` baixada automaticamente | Não troque o `nw` pelo script; não apague `libs/` se quiser reusar a base |
| `4 - Log do codigo (Termux)` | Script | Um registro por geração (`port_AAAA.txt`) | Não é lixo: é o histórico que explica o que o script fez |
| `5 - Correcao de jogo (coloque os logs aqui)` | **Você** | O `log.txt` trazido do console quando travou | Não coloque saves aqui; só logs de texto |
| `6 - Correcoes prontas (pegue aqui, por jogo)` | Script | `DIAGNOSTICO.txt` e arquivos corrigidos | Não aplique uma correção semi-entendida sem ler o diagnóstico |
| `_sistema` | Script | Cópia interna do motor, backups e lista aprendida | Não edite à mão; é a "memória" da ferramenta |

### Por que a numeração importa

A ordem não é estética: ela conta a história. A pasta 1 é entrada, a 2 é saída, a 3 é infraestrutura, a 4 é
memória do processo, a 5 é o problema reportado e a 6 é a resposta. Quando você entende essa sequência, entender
o log fica fácil — cada etapa do log tem uma pasta correspondente.

> **Saves:** ficam dentro da pasta do port no console, em `userdata/`. O launcher copia esse perfil para a RAM
> (`/tmp`) antes de abrir e devolve ao sair usando `trap`. Nunca desligue o aparelho no botão de energia: o `trap`
> não roda e o progresso pode se perder. Saia sempre com **Select + Start**.

---

<a id="aula-4"></a>
## Parte 4 — A montagem, passo a passo

Cada etapa aparece no log como `[n/8]`. Saber o que acontece em cada uma transforma o log de "texto estranho" em
um relatório legível.

### [1/8] Origem — abrir a embalagem

Se a entrada é um **APK**, o script o abre (um APK é só um ZIP com outro nome) e procura `assets/www/`. Se é uma
**ZIP**, faz o mesmo. Se é uma **pasta**, localiza a raiz procurando `index.html` e `tyrano/`.

> **O que entra:** sua cópia. **O que sai:** uma pasta de trabalho temporária. **Por que:** o script nunca mexe no
> original — ele trabalha num clone descartável.

### [2/8] Limpeza — tirar o lixo sem tocar no conteúdo

Remove sobras de Windows (`Thumbs.db`, `.DS_Store`) e metadados de assinatura do Android. Não renomeia arquivos do
projeto nesta etapa.

> **Por que:** esses arquivos não têm função no Linux e podem confundir a auditoria. Eles não são o jogo.

### [3/8] Casca — criar o que o projeto espera encontrar

Um projeto TyranoScript que veio de APK espera estar dentro de um app Android. Ele procura um objeto `cordova` e
o evento `deviceready`. No NW.js isso não existe; se a página só ficasse esperando, a tela seria preta para sempre.

O script escreve então um `cordova.js` pequeno (um **shim**) que:

- define `window.cordova` com os métodos que os projetos costumam chamar;
- dispara `deviceready` depois que a página carrega;
- intercepta `pause`/`resume` para não quebrar áudio;
- registra erros no `log.txt`.

O `package.json` recebe `"inject-js-end": "cordova.js"`, o que significa: "inicie este arquivo depois do código do
projeto, no momento certo". Também entra um CSS que centraliza o desenho na tela (desligável com `--sem-esticar`).

> **Palavra nova — shim:** um pedacinho de código que finge ser algo que o programa espera. Ele não melhora o jogo;
> ele apenas responde "presente!" para uma chamada que, sem ele, não teria resposta.

### [4/8] Áudio (opcional) — converter para o formato que o runtime lê

Com `--audio-ogg` e `ffmpeg` instalado, arquivos `.m4a`/`.aac` viram `.ogg` e as referências nos arquivos `.ks`
são atualizadas. Sem a opção, nada é convertido — o port continua funcionando se o runtime aceitar o áudio original.

### [5/8] Caixa (opcional) — acertar MAIÚSCULO/minúsculo

cartões exFAT/FAT32 não diferenciam caixa. Se o roteiro chama ` BG001.png` mas o arquivo se chama `bg001.png`,
no cartão os dois "são iguais" e o arquivo some. Com `--ajustar-caixa`, o script corrige a grafia chamada nos
`.ks` para bater com o nome real.

> **Por que isso existe no Linux e não no Windows:** sistemas de arquivos de console são case-insensitive por
> implementação, mas o código JavaScript dentro do runtime é case-sensitive. O conflito entre os dois gera o erro.

### [6/8] Base — montar o sistema ao redor do NW.js

O script confere `nwjs/nw` (que você colocou) e baixa ~282 bibliotecas ARM64 do Debian Bookworm. Depois extrai os
`.so`, resolve os symlinks e monta `libs/`. Detalhes na Parte 5.

### [7/8] Launcher e controles — o que o usuário vê

São gerados dois arquivos que não são o jogo, mas são essenciais:

- **`.sh` (launcher):** um pequeno script que prepara o ambiente, ajusta a escala, inicia o Weston com as flags de
  GPU corretas, abre o NW.js e devolve o perfil no final.
- **`game.gptk`:** o tradutor de botões. Fica **dentro da pasta do port**, não no `.sh`, para você poder editar a
  velocidade do cursor sem recriar o port.

### [8/8] Auditoria — conferir antes de entregar

O script valida a sintaxe do `.sh`, confere `nwjs/nw`, `libs/`, `package.json`, confere a ordem das etapas e informa
tamanho final e desempenho esperado. Se algo faltou, ele avisa antes de você copiar para o console.

> **O nome do port nunca é inventado.** Ele é exatamente o que você digitou no comando. Isso evita surpresa na hora
> de identificar qual port é qual na pasta `roms/ports/`.

---

<a id="aula-5"></a>
## Parte 5 — Por que as bibliotecas ARM64 existem

Esta é a pergunta que mais aparece, e a resposta é técnica.

O binário `nwjs-linux-arm64` foi compilado para **desktop Linux**. Ele foi ligado a bibliotecas como GTK, NSS, X11
e EGL. "Ligado" aqui significa: quando o programa abre, ele pede ao sistema esses arquivos `.so`
(**shared objects**, bibliotecas compartilhadas). Se algum não está no caminho de busca, o programa morre antes de
mostrar qualquer janela — e o erro costuma dizer `error while loading shared libraries`.

O Knulli/ArkOS é um sistema enxuto para jogos. Ele não traz o conjunto completo de bibliotecas de desktop. Então:

1. o script pega pacotes `.deb` do **Debian Bookworm arm64** (mesma arquitetura do console, mesma ABI);
2. extrai os `.so` para `libs/`;
3. **resolve os symlinks**. Um symlink é um "atalho" para outro arquivo. No Linux normal isso funciona; em exFAT/
   FAT32, o formato do cartão, não funciona. O script copia o arquivo real no lugar do atalho.
4. o launcher aponta o executador para essa pasta, usando variáveis de ambiente e `rpath`.

> **Palavra nova — ABI:** o "contrato" binário entre o programa e o sistema: tamanho de ponteiro, convenção de
> chamada, versão do C library. Mesmo sendo ARM64 dos dois lados, uma libc incompatível quebra o contrato. Por isso
> a origem Bookworm importa — é a combinação que casou com o NW.js na prática.

**O que você controla:** a versão do NW.js. **O que o script controla:** todas as dependências dessa versão. Essa
divisão existe para que a escolha do runtime seja sua, mas o port ainda saia **funcionando de primeira**.

---

<a id="aula-6"></a>
## Parte 6 — Por que o NW.js é manual e o resto é automático

Três decisões, três motivos:

| Decisão | Motivo |
|---|---|
| **Você coloca o NW.js** | É um binário grande, com licença própria e versões incompatíveis entre si. Quem decide a versão assume a compatibilidade. O script não tem como saber qual você prefere. |
| **Você informa o nome** | O nome faz parte da identidade do port na pasta `roms/ports/`. Inventar um nome causaria duplicatas e confusão. |
| **O script baixa as libs** | É trabalho repetitivo, previsível e chato: 282 arquivos, symlinks, caminhos. Automatizar evita erro humano. |

> **Consequência prática:** se o `nw` não estiver em `3 - Base NWjs e Westonpack/nwjs/`, o script para e explica.
> Ele não substitui o seu binário por outro "parecido". Isso é intencional.

---

<a id="aula-7"></a>
## Parte 7 — Como o launcher pensa (GPU, tela e saves)

O `.sh` gerado é pequeno, mas cada linha tem um motivo. Entender o launcher é entender metade do port.

### Escala da tela

A tela do console tem 640×480 pontos. Um projeto pode declarar 1280×720 ou 1920×1080 no `Config.tjs`. Em vez de
editar o projeto (o que quebraria referências de imagem), o launcher usa o **fator de escala do Chromium**:

```
escala = 640 / largura declarada
```

Um projeto de 1280 usa `0.5`: o Chromium desenha a página na metade e ela cabe. O padrão é calculado, não fixo —
forçar `0.4` em projeto pequeno deixa sprites e textos finos. Use `--escala=` apenas se souber o que está fazendo.

### Perfil em RAM e a proteção dos saves

O Chromium cria um `SingletonLock` usando symlink. Como exFAT/FAT32 não suportam symlink, o navegador acha que já
existe outra instância aberta e se recusa a iniciar. O launcher resolve assim:

1. copia `userdata/` da pasta do port para `/tmp/<nome>_userdata` (RAM);
2. aponta o navegador para lá com `--user-data-dir`;
3. ao sair, copia de volta para `userdata/` usando **`trap`**.

> **Palavra nova — trap:** um mecanismo do shell que diz "rode isto mesmo se o programa der erro ou for interrompido".
> É por isso que o save sobrevive até a um fechamento inesperado — desde que o sistema tenha terminado o script.

### Flags de vídeo

O `westonwrap.sh` do Westonpack exige quatro parâmetros antes do comando: `backend renderer shell biblioteca_gl`.
O modo antigo (`system`) fazia o compositor cair para `pixman` (desenho em software) e a tela ficava preta.

O launcher usa:

```
WESTON_MODE=drm gl kiosk crusty_x11egl
--use-gl=egl
sem --disable-gpu
env -u DBUS_SESSION_BUS_ADDRESS
CRUSTY_FPS=1
--force-device-scale-factor=<calculado>
```

- **`drm`/`gl`/`kiosk`:** fala direto com a placa de vídeo, usa OpenGL e ocupa a tela toda.
- **`crusty_x11egl`:** a biblioteca de EGL que faz o Xwayland conversar com a GPU.
- **`--use-gl=egl`:** orienta o Chromium a desenhar por EGL, não por software.
- **`env -u DBUS_SESSION_BUS_ADDRESS`:** remove a variável do D-Bus herdada do Termux; sem isso o NW.js perde tempo
  com um aviso inofensivo.
- **`--enable-logging=stderr`:** manda os erros para o `log.txt`, que é o que a correção lê.

### Por que não usar modo headless

Em teste, o modo headless chegou a ~44 FPS — mas **sem imagem**. Um port que não aparece não é port. Por isso o
launcher insiste no modo com GPU mesmo sendo mais lento em alguns momentos.

---

<a id="aula-8"></a>
## Parte 8 — Controles: o que o `game.gptk` traduz

O hardware não tem analógico, e um visual novel espera **mouse e clique**. O `gptokeyb` lê o `game.gptk` e traduz:

| Botão do console | Ação dentro do projeto |
|---|---|
| D-pad | Move o cursor do mouse |
| A | Clique esquerdo (avança diálogo) |
| B | Clique direito |
| L1 / R1 | Clique esquerdo |
| L2 | Cursor lento (clique com `+`) |
| Start | Enter |
| Select | Esc |

O arquivo fica dentro da pasta do port. Se o cursor estiver rápido ou devagar, edite `dpad_mouse_step` nele — não
precisa gerar o port de novo.

---

<a id="aula-9"></a>
## Parte 9 — Para que tipo de projeto serve

| Tipo de projeto | Serve? | O que acontece |
|---|---|---|
| TyranoScript exportado em HTML5 / APK | **Sim** | É o caso pensado desde o início: `index.html` + `tyrano/` |
| TyranoScript com áudio `.m4a`/`.aac` | **Sim, com opção** | Use `--audio-ogg` e tenha `ffmpeg` instalado |
| Projeto TyranoScript com nomes de arquivo em caixa inconsistente | **Sim, com opção** | Use `--ajustar-caixa` |
| RPG Maker MV/MZ | **Não** | Use o repositório irmão, que usa a runtime `pmjs` |
| Unity, Godot, LÖVE, jogos com binário próprio | **Não** | São outras engines; este script não reconhece a estrutura |
| Conteúdo criptografado ou protegido | **Não** | O script avisa e não descriptografa |

> **Como saber se o seu projeto é TyranoScript:** procure a pasta `tyrano/` e um `index.html` que carrega
> `tyrano/libs.js` e `tyrano/engine/`. Se não estiver lá, provavelmente é outra engine.

---

<a id="aula-10"></a>
## Parte 10 — Como ler um log como um técnico

O log da pasta 4 conta o que o script tentou. O `log.txt` trazido do console conta o que o port fez. O comando
`correcao-tyrano` cruza os dois e procura padrões conhecidos:

| Padrão no log | Significado provável | O que fazer |
|---|---|---|
| `error while loading shared libraries` | Faltou uma `.so` na camada 3 | Rode `--montar-base` de novo |
| `SingletonLock` / instância já aberta | Perfil em filesystem que não aceita symlink | Confirme que o launcher usa `/tmp` |
| `glamor ... not available` / `falling back to sw` | Xwayland caiu para software | É limitação do hardware; não é erro do seu projeto |
| `EIO` / `fsync` | Cartão com problema de escrita | Troque o cartão ou copie de novo |
| `Uncaught TypeError` em `tyrano/libs.js` | Erro dentro do projeto | Use `--diag` e rode a correção por log |
| Tela preta sem erro | Escala ou `cordova.js` | Refaça com o nome correto e sem `--sem-esticar` |

> **Leia o `DIAGNOSTICO.txt` antes de aplicar qualquer arquivo da pasta 6.** Ele diz qual padrão foi encontrado e
> qual opção usar na próxima geração. A correção não apaga saves — mas você deve entender o que muda.

---

<a id="aula-11"></a>
## Parte 11 — Dicionário dos termos técnicos

| Termo | Significado em linguagem simples | Onde aparece |
|---|---|---|
| **port** | Adaptação de um programa para outro sistema | Todo o projeto |
| **port nativo** | Roda direto no sistema, sem emular outro aparelho | README |
| **wrapper** | Caixa que entrega ao programa o que ele espera | `.sh`, `cordova.js` |
| **APK** | Pacote de app Android — internamente é um ZIP | Pasta 1 |
| **assets/www** | Onde o projeto mora dentro do APK | Etapa 1 |
| **runtime** | Programa que executa o código do projeto | NW.js |
| **engine** | O motor do jogo; aqui, TyranoScript | Camada 1 |
| **NW.js** | Chromium + Node.js em um executável | Pasta 3 |
| **Chromium** | Núcleo de navegador que desenha a página | Launcher |
| **Node.js** | Parte do NW.js que roda código fora do navegador | `package.json` |
| **ARM64** | Tipo de processador do console e do celular | Bibliotecas |
| **ABI** | Contrato binário entre programa e sistema | Por que Bookworm |
| **glibc** | Biblioteca C básica do Linux; parte do contrato | Debian |
| **`.so`** | Biblioteca compartilhada; um arquivo de código reutilizável | `libs/` |
| **symlink** | Atalho para outro arquivo; exFAT não suporta | Etapa 6 |
| **exFAT / FAT32** | Formatos de cartão usados no console | Saves e libs |
| **`.deb`** | Pacote de instalação do Debian; de onde as libs saem | Etapa 6 |
| **`rpath`** | Caminho extra onde o programa procura bibliotecas | Launcher |
| **shim** | Código que finge ser algo esperado pelo programa | `cordova.js` |
| **`deviceready`** | Evento que o projeto espera para começar | Etapa 3 |
| **`Config.tjs`** | Arquivo onde o projeto declara resolução | Escala |
| **escala** | Fator que reduz o desenho para caber na tela | `--force-device-scale-factor` |
| **CSS** | Regras de aparência da página | Etapa 3 |
| **GPU** | Placa de vídeo; desenha mais rápido que a CPU | Flags |
| **EGL** | Interface para falar com a GPU | `crusty_x11egl` |
| **Wayland / Xwayland** | Servidor de tela e sua ponte para apps X11 | Weston |
| **compositor** | Programa que decide onde cada janela aparece | Weston |
| **`pixman`** | Desenho em software, sem GPU | Modo que falhou |
| **`Mali-G31`** | GPU do hardware H700 | Limitação conhecida |
| **DRM / KMS** | Forma de acessar a placa de vídeo direto | `WESTON_MODE` |
| **D-Bus** | Barramento de mensagens do sistema; herdá-lo do Termux atrapalha | `env -u` |
| **`trap`** | Mecanismo que garante uma ação ao sair, mesmo com erro | Saves |
| **`userdata/`** | Perfil do navegador dentro da pasta do port | Saves |
| **`gptokeyb`** | Tradutor de botões do console | Controles |
| **`game.gptk`** | Arquivo de mapeamento dos botões | Dentro da pasta do port |
| **`.sh`** | Script de lançamento; não é um executável compilado | Saída |
| **shebang** | Primeira linha do `.sh` que diz qual interpretador usar | Launcher |
| **LF / CRLF** | Fim de linha Unix vs. Windows; quebra o `.sh` se errado | Geração do launcher |
| **log** | Registro do que aconteceu; a ferramenta principal de diagnóstico | Pastas 4 e 5 |
| **`fsync` / `EIO`** | Escrita confirmada / erro de entrada e saída no cartão | Diagnóstico |
| **polyfill** | Código que implementa uma função que o ambiente não tem | `cordova.js` |
| **fallback** | Plano B quando o caminho principal falha | GPU → software |
| **watchdog** | Vigia que reinicia o programa se ele travar | Logs de erro |
| **`squashfs`** | Formato de imagem de sistema usado por runtime de console | Westonpack |
| **PortMaster** | Catálogo de ports — **não** é destino destes ports | Regras do projeto |
| **Knulli / ArkOS** | Sistemas de console onde o port roda | Destino |

---

<a id="aula-12"></a>
## Parte 12 — Exercícios para fixar o aprendizado

1. **Ache as camadas.** Abra a pasta 2, escolha um port seu e aponte: onde estão os dados, onde está o executador,
   onde estão as bibliotecas. Escreva em papel antes de olhar o log.
2. **Leia um log antigo.** Abra um `port_*.txt` da pasta 4 e sublinhe as oito etapas. Compare com a Parte 4.
3. **Explique o symlink para outra pessoa.** Se conseguir explicar por que o perfil vai para `/tmp`, você entendeu a
   parte mais importante do launcher.
4. **Mude o `game.gptk`.** Ajuste `dpad_mouse_step` num port seu e sinta a diferença no console. É o arquivo mais
   seguro para mexer.
5. **Traga um log e leia o diagnóstico.** Coloque um `log.txt` na pasta 5, rode `correcao-tyrano` e tente prever o
   que o `DIAGNOSTICO.txt` vai dizer antes de abri-lo.
6. **Teste o limite.** Rode `--diag` num projeto seu e compare os números com a classe **liso / mediano / travado**
   do README. Aprenda a diferença entre "meu projeto é pesado" e "o hardware limita".

> **Meta desta aula:** quando algo der errado, você deve conseguir dizer *em qual camada* está o problema e *qual
> arquivo* representa aquela camada. Isso é conhecimento de verdade — não decorar comando.

---

## Continue aprendendo

- [Como funciona — as 8 etapas](https://github.com/yuki-bits/PortLans-TyranoScript/blob/main/docs/COMO-FUNCIONA.md) — versão resumida, com as opções avançadas.
- [Correção automática por log](https://github.com/yuki-bits/PortLans-TyranoScript/blob/main/docs/CORRECAO-AUTOMATICA.md) — como o diagnóstico é montado.
- [Tutorial completo](https://github.com/yuki-bits/PortLans-TyranoScript/blob/main/docs/TUTORIAL.md) — o passo a passo para quem está começando agora.
- [Compatibilidade](https://github.com/yuki-bits/PortLans-TyranoScript/blob/main/COMPATIBILIDADE.md) — o teto medido e por que ele existe.

<div class="aviso-final">
<p class="aviso-titulo">Aviso final — esta aula é viva</p>
<p>A base desta aula veio de uma <strong>vivência real</strong>: o que funcionou, na prática, para eu conseguir jogar
<strong>meus próprios projetos</strong> no portátil. Cada explicação aqui nasceu de um teste no aparelho, de um log
lido e de um problema resolvido — não de um manual copiado.</p>
<p>Conforme eu vou aprendendo, esta parte da wiki <strong>vai sendo atualizada</strong>. Se eu achar uma rota de
otimização que melhore o desempenho, o motivo da mudança entra aqui: o que mudou, por que mudou e o que ficou igual.
Se surgir outro jeito de rodar que funcione melhor, ele entra com a mesma transparência.</p>
<p>Por isso, volte de tempos em tempos. Esta aula não é ponto final — é o registro aberto do que deu certo e do que
aprendemos pelo caminho.</p>
</div>
