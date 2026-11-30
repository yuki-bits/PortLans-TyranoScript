#!/bin/bash
# =============================================================================
#  PortLans TyranoScript / NW.js - versao 1.0
#
#  Gera, a partir de uma copia SUA (legitima) de um jogo TyranoScript / HTML5
#  (APK ou pasta), um port de USO PESSOAL para Anbernic RG35XX 2024 (H700) /
#  R36S (Knulli / ArkOS + NW.js + Westonpack), direto do Android pelo Termux.
#
#  IMPORTANTE: o port gerado e para o SEU dispositivo, a partir da SUA copia.
#  Nao e um pacote para distribuir e NAO deve ser enviado ao PortMaster.
#  O PortLans nao inclui jogos, nao remove protecoes e nao descriptografa nada.
#
#  Uso principal (Termux):
#    PortLansTyranoScript "Nome do Jogo"   <- informe o nome; o jogo vai na pasta 1
#
#  Outros modos:
#    PortLansTyranoScript --montar-base       confere o NW.js manual e baixa as libs
#    PortLansTyranoScript --verificar         confere o ambiente no Termux
#    PortLansTyranoScript --atualizar         atualiza pelo GitHub (com backup)
#    PortLansTyranoScript --corrigir          analisa logs da pasta 5 (saida na pasta 6)
#    PortLansTyranoScript --aplicar-log <log> analisa um log especifico
#    PortLansTyranoScript --instalar-comandos cria o comando no Termux
#
#  IMPORTANTE - o que e manual e o que e automatico:
#    MANUAL : colocar o jogo em "1 - Coloque seu APK ou jogo aqui";
#             colocar a pasta nwjs/ (com o executavel 'nw') em
#             "3 - Base NWjs e Westonpack"; informar o nome do jogo no comando.
#    AUTO   : baixar as ~282 libs ARM64, gerar casca, launcher, game.gptk,
#             configuracoes de GPU e auditoria. O port sai pronto para abrir de primeira.
#
#  Opcoes de port:
#    --entrada=caminho  usa um APK/pasta especifico em vez de escolher da pasta 1
#    --nome=Nome        alternativa ao nome posicional
#    --escala=N         fator de escala do Chromium (padrao: 640 / largura do projeto; ex.: 0.5, 0.66)
#    --esticar        EXPERIMENTAL: estica o #tyrano_base ate preencher a tela (sem faixas pretas)
#    --diag           log periodico de FPS e memoria dentro do jogo
#    --audio-ogg      converte .m4a/.aac para .ogg (ffmpeg) e ajusta as referencias em data/
#    --ajustar-caixa  renomeia arquivos cujo MAIUSCULO/minusculo difere da referencia nos .ks
#    -h, --help       mostra esta ajuda
#
#  Variaveis opcionais: PORTLANS_DIR (pasta base), PORTLANS_V8_MB (limite de heap V8,
#  padrao 256), PORTLANS_WESTON_MODE (padrao "drm gl kiosk crusty_x11egl"), PORTLANS_FORCAR=1
#  (ignora a checagem de engine).
# =============================================================================
set -Ee
trap 'echo "ERRO: o script parou na linha $LINENO. Veja o log na pasta 4." >&2' ERR

PORTLANS_VERSAO="1.0"
PORTLANS_DIR="${PORTLANS_DIR:-/storage/emulated/0/PortLans-Tyrano}"
PASTA_ENTRADA="$PORTLANS_DIR/1 - Coloque seu APK ou jogo aqui"
BASE_PORTS="${BASE_PORTS:-$PORTLANS_DIR/2 - Jogos portados}"
PASTA_BASE_RUNTIME="$PORTLANS_DIR/3 - Base NWjs e Westonpack"
PASTA_LOG_FERRAMENTA="$PORTLANS_DIR/4 - Log do codigo (Termux)"
PASTA_CORRECAO="$PORTLANS_DIR/5 - Correcao de jogo (coloque os logs aqui)"
PASTA_PRONTAS="$PORTLANS_DIR/6 - Correcoes prontas (pegue aqui, por jogo)"
PASTA_SISTEMA="$PORTLANS_DIR/_sistema"
export BASE_PORTS
export PORTLANS_PASTA_PRONTAS="$PASTA_PRONTAS"

ENTRADA=""
OPT_ENTRADA=""
OPT_NOME=""
OPT_ESTICAR=0
OPT_ESCALA=""
OPT_MONTAR_BASE=0
OPT_DIAG=0
OPT_AUDIO_OGG=0
OPT_AJUSTAR_CAIXA=0
OPT_CORRIGIR=0
OPT_APLICAR_LOG=0
OPT_INSTALAR=0
OPT_VERIFICAR=0
OPT_ATUALIZAR=0
OPTS_REPASSAR=()

uso() {
  echo "PortLans TyranoScript / NW.js v$PORTLANS_VERSAO"
  echo "Uso   : PortLansTyranoScript \"Nome do Jogo\"   (o jogo vai na pasta 1)"
  echo "Manual: coloque o jogo na pasta 1 e o nwjs/ na pasta 3; o resto e automatico."
  echo "Extras: PortLansTyranoScript --montar-base | --verificar | --atualizar | --corrigir | --instalar-comandos"
}

# O nome do port e SEMPRE informado pelo usuario: o script nunca inventa.
pedir_nome() {
  local sugerido="${1:-}" resposta=""
  if [ -n "$OPT_NOME" ]; then
    printf '%s' "$OPT_NOME"
    return 0
  fi
  echo "" >&2
  echo "[1/8] O nome do port e obrigatorio e NAO sera inventado pelo script." >&2
  [ -n "$sugerido" ] && echo "      Origem: $sugerido" >&2
  if [ -r /dev/tty ] && { exec 3</dev/tty; } 2>/dev/null; then
    read -r -p "      Nome do jogo/port: " resposta <&3 || resposta=""
    exec 3<&-
  else
    read -r -p "      Nome do jogo/port: " resposta || resposta=""
  fi
  if [ -z "$resposta" ]; then
    echo "ERRO: nome nao informado. Rode com --nome=NomeDoJogo." >&2
    return 1
  fi
  printf '%s' "$resposta"
}

for arg in "$@"; do
  case "$arg" in
    --nome=*) OPT_NOME="${arg#*=}" ;;
    --entrada=*) OPT_ENTRADA="${arg#*=}" ;;
    --esticar) OPT_ESTICAR=1; OPTS_REPASSAR+=("$arg") ;;
    --sem-esticar) OPT_ESTICAR=0 ;;
    --escala=*) OPT_ESCALA="${arg#*=}"; OPTS_REPASSAR+=("$arg") ;;
    --montar-base) OPT_MONTAR_BASE=1 ;;
    --diag) OPT_DIAG=1; OPTS_REPASSAR+=("$arg") ;;
    --audio-ogg) OPT_AUDIO_OGG=1; OPTS_REPASSAR+=("$arg") ;;
    --ajustar-caixa) OPT_AJUSTAR_CAIXA=1; OPTS_REPASSAR+=("$arg") ;;
    --webp) echo "AVISO: --webp foi removido (o NW.js le WebP nativamente; converter quebraria as referencias dos .ks)." ;;
    --corrigir) OPT_CORRIGIR=1 ;;
    --aplicar-log) OPT_APLICAR_LOG=1 ;;
    --instalar-comandos) OPT_INSTALAR=1 ;;
    --verificar) OPT_VERIFICAR=1 ;;
    --atualizar) OPT_ATUALIZAR=1 ;;
    -h|--help) uso; exit 0 ;;
    -*) echo "ERRO: opcao desconhecida: $arg"; uso; exit 2 ;;
    *)
      # Aceita: PortLansTyranoScript "Nome"  |  "Nome" <caminho>  |  <caminho> "Nome"
      if [ -n "$ENTRADA" ]; then
        if [ -z "$OPT_NOME" ]; then OPT_NOME="$arg"; else echo "AVISO: argumento extra ignorado: $arg"; fi
      elif [ -e "$arg" ]; then
        ENTRADA="$arg"
      elif [ -z "$OPT_NOME" ]; then
        OPT_NOME="$arg"
      else
        echo "AVISO: argumento extra ignorado: $arg"
      fi
      ;;
  esac
done

# ----------------------------------------------------------------------------
# Comandos globais no Termux
# ----------------------------------------------------------------------------
instalar_comandos() {
  local modo="${1:-}" bindir self copia_ferr vcopia novo
  if [ -z "${PREFIX:-}" ] || [ ! -d "${PREFIX}/bin" ] || [ ! -w "${PREFIX}/bin" ]; then
    if [ "$modo" != "silencioso" ]; then echo "AVISO: fora do Termux (ou sem permissao em \$PREFIX/bin)."; fi
    return 0
  fi
  bindir="$PREFIX/bin"
  self="$(readlink -f -- "$0" 2>/dev/null || echo "$0")"
  copia_ferr="$PASTA_SISTEMA/PortLansTyranoScript.sh"
  mkdir -p "$PASTA_SISTEMA" 2>/dev/null || return 0

  if [ "$self" != "$(readlink -f -- "$copia_ferr" 2>/dev/null || echo "$copia_ferr")" ]; then
    vcopia=$(grep -m1 '^PORTLANS_VERSAO=' "$copia_ferr" 2>/dev/null | cut -d'"' -f2 || true)
    novo=0
    if [ -z "$vcopia" ] || [ "$(printf '%s\n%s\n' "$vcopia" "$PORTLANS_VERSAO" | sort -V | tail -n 1)" = "$PORTLANS_VERSAO" ]; then
      novo=1
    fi
    if [ "$novo" -eq 1 ]; then cp -f -- "$self" "$copia_ferr" 2>/dev/null || true; fi
  fi
  [ -f "$copia_ferr" ] || return 0

  if [ "$modo" != "silencioso" ] || [ ! -x "$bindir/PortLansTyranoScript" ] || [ ! -x "$bindir/correcao-tyrano" ] || [ ! -x "$bindir/portlans-tyrano" ]; then
    printf '#!%s/bin/bash\nexec bash %q "$@"\n' "$PREFIX" "$copia_ferr" > "$bindir/PortLansTyranoScript"
    printf '#!%s/bin/bash\nexec bash %q --corrigir "$@"\n' "$PREFIX" "$copia_ferr" > "$bindir/correcao-tyrano"
    printf '#!%s/bin/bash\nexec bash %q "$@"\n' "$PREFIX" "$copia_ferr" > "$bindir/portlans-tyrano"
    chmod +x "$bindir/PortLansTyranoScript" "$bindir/correcao-tyrano" "$bindir/portlans-tyrano" 2>/dev/null || true
    echo "== Comando instalado: PortLansTyranoScript \"Nome do Jogo\""
    echo "== Atalhos mantidos: correcao-tyrano, portlans-tyrano"
  fi
}

# ----------------------------------------------------------------------------
# Pastas no Android
# ----------------------------------------------------------------------------
portlans_init() {
  if ! mkdir -p "$PASTA_ENTRADA" "$BASE_PORTS" "$PASTA_BASE_RUNTIME" \
       "$PASTA_LOG_FERRAMENTA" "$PASTA_CORRECAO" "$PASTA_PRONTAS" "$PASTA_SISTEMA" 2>/dev/null; then
    echo "AVISO: nao consegui criar '$PORTLANS_DIR'. No Termux rode antes: termux-setup-storage"
    return 0
  fi

  if [ ! -f "$PORTLANS_DIR/LEIA-ME.txt" ]; then
    cat > "$PORTLANS_DIR/LEIA-ME.txt" << 'TXT'
PORTLANS TYRANOSCRIPT / NW.JS - versao 1.0

Gera ports nativos ARM64 (Anbernic RG35XX 2024 / R36S / Knulli + Westonpack)
a partir de uma copia SUA de um jogo TyranoScript / HTML5 (APK ou pasta).

MANUAL: coloque o jogo na pasta 1, o NW.js ARM64 (pasta nwjs/ com 'nw') na
pasta 3 e informe o NOME do jogo no comando.
AUTO: baixa as libs, gera a casca, o launcher, o game.gptk e as flags GPU.

COMANDOS NO TERMUX:
  PortLansTyranoScript "Nome do Jogo"  -> gera o port com esse nome
  PortLansTyranoScript --montar-base   -> confere o NW.js manual e baixa as libs (1 vez)
  PortLansTyranoScript --verificar     -> confere o ambiente
  correcao-tyrano                      -> analisa os logs da pasta 5

PASSO A PASSO RAPIDO:
  1) Coloque o NW.js manualmente em "3 - Base NWjs e Westonpack/nwjs/".
  2) Coloque o APK ou a pasta do jogo em "1 - Coloque seu APK ou jogo aqui".
  3) No Termux, digite: PortLansTyranoScript "Nome do Jogo"
  4) Copie a pasta do jogo (pasta amarela) + o arquivo .sh de "2 - Jogos portados"
     para a pasta roms/ports/ do console (mesclando, sem apagar saves).

DESEMPENHO ESPERADO (sem citar titulos):
  - LISO: abre e roda com fluidez; poucas imagens grandes e audio leve.
  - MEDIANO: abre e da para jogar, com pausas em trocas de cena e Xwayland em software.
  - TRAVADO: nao abre, fica em tela preta ou fecha sozinho; mais comum em
    projetos com assets muito pesados para 1 GB de RAM.
TXT
  fi

  if [ ! -f "$PASTA_ENTRADA/LEIA-ME.txt" ]; then
    printf '%s\n' \
      "Coloque aqui o APK do jogo TyranoScript (ou a pasta do jogo com index.html e tyrano/)." \
      "Depois digite no Termux: PortLansTyranoScript \"Nome do Jogo\"" \
      "O NW.js vai manualmente na pasta 3; as libs o script baixa sozinho." > "$PASTA_ENTRADA/LEIA-ME.txt"
  fi
  if [ ! -f "$BASE_PORTS/LEIA-ME.txt" ]; then
    printf '%s\n' \
      "Aqui ficam os ports prontos: a pasta amarela do jogo + o arquivo .sh com o nome informado." \
      "Copie ambos para roms/ports/ no cartao SD do console (mesclando, sem apagar saves)." > "$BASE_PORTS/LEIA-ME.txt"
  fi
  if [ ! -f "$PASTA_BASE_RUNTIME/LEIA-ME.txt" ]; then
    printf '%s\n' \
      "Base ARM64 preparada UMA UNICA VEZ:" \
      "  - nwjs/  (MANUAL): baixe o tar.gz oficial ARM64, extraia e coloque a pasta com 'nw' e 'lib/'. O script NAO baixa nem escolhe a versao." \
      "  - libs/  (AUTO): ~282 bibliotecas .so ARM64 do Debian Bookworm, symlinks resolvidos." \
      "  Rode 'PortLansTyranoScript --montar-base' para conferir o NW.js e baixar as libs." \
      "  O weston_pkg_0.2.squashfs vem do PortMaster/libs do console (ou coloque em libs/)." \
      "Tudo desta pasta e copiado para cada port novo." > "$PASTA_BASE_RUNTIME/LEIA-ME.txt"
  fi
  if [ ! -f "$PASTA_CORRECAO/LEIA-ME.txt" ]; then
    printf '%s\n' \
      "Coloque aqui o log.txt de um jogo que travou no console (pode renomear: Nome_do_Jogo.txt)." \
      "Depois digite no Termux: correcao-tyrano" > "$PASTA_CORRECAO/LEIA-ME.txt"
  fi

  if [ "$OPT_INSTALAR" -ne 1 ]; then instalar_comandos silencioso; fi
  return 0
}

# ----------------------------------------------------------------------------
# Verificar / atualizar
# ----------------------------------------------------------------------------
verificar_ambiente() {
  local falta=0
  ok()  { echo " [OK]       $*"; }
  nok() { echo " [FALTA]    $*"; falta=1; }
  opc() { echo " [OPCIONAL] $*"; }

  echo "== PortLans TyranoScript $PORTLANS_VERSAO: verificacao =="
  if [ -d /storage/emulated/0 ] && [ -w /storage/emulated/0 ]; then
    ok "acesso ao armazenamento (/storage/emulated/0)"
  else
    nok "sem acesso ao armazenamento -> rode: termux-setup-storage"
  fi
  if command -v python3 >/dev/null 2>&1; then ok "python3 instalado"; else nok "python3 ausente -> pkg install python"; fi
  if command -v curl >/dev/null 2>&1; then ok "curl instalado (atualizacao online)"; else opc "curl ausente -> pkg install curl"; fi
  if command -v ffmpeg >/dev/null 2>&1; then ok "ffmpeg instalado (--audio-ogg)"; else opc "ffmpeg ausente -> pkg install ffmpeg"; fi

  if [ -f "$PASTA_BASE_RUNTIME/nwjs/nw" ] && [ -d "$PASTA_BASE_RUNTIME/libs" ]; then
    ok "base ARM64 pronta em: $PASTA_BASE_RUNTIME"
  else
    opc "base incompleta em: $PASTA_BASE_RUNTIME -> coloque o nwjs/ manualmente e rode: PortLansTyranoScript --montar-base"
  fi
  return "$falta"
}

atualizar_online() {
  local url dest tmp novo_v atual_v maior resp bk
  url="${PORTLANS_URL_ATUALIZACAO:-https://raw.githubusercontent.com/yuki-bits/PortLans-TyranoScript/main/PortLansTyranoScript.sh}"
  dest="$PASTA_SISTEMA/PortLansTyranoScript.sh"
  echo "== PortLans TyranoScript: buscando atualizacao (atual: $PORTLANS_VERSAO)"
  command -v curl >/dev/null 2>&1 || { echo "ERRO: curl nao encontrado (pkg install curl)"; return 1; }
  mkdir -p "$PASTA_SISTEMA/backup" 2>/dev/null || return 1

  tmp="$(mktemp "${TMPDIR:-/tmp}/portlans_tyrano_XXXXXX")"
  if ! curl -fsSL --connect-timeout 15 --max-time 180 -o "$tmp" "$url"; then
    rm -f "$tmp"; echo "ERRO: falha ao baixar do GitHub. Verifique sua internet."; return 1
  fi
  if ! head -n 1 "$tmp" | grep -q '^#!' || ! bash -n "$tmp" 2>/dev/null; then
    rm -f "$tmp"; echo "ERRO: arquivo baixado invalido ou com erro de sintaxe. Nada alterado."; return 1
  fi
  novo_v=$(grep -m1 '^PORTLANS_VERSAO=' "$tmp" | cut -d'"' -f2 || true)
  atual_v="$PORTLANS_VERSAO"
  if [ -z "$novo_v" ] || [ "$novo_v" = "$atual_v" ]; then
    rm -f "$tmp"; echo "== Voce ja esta na versao mais recente ($atual_v)."; return 0
  fi
  maior=$(printf '%s\n%s\n' "$atual_v" "$novo_v" | sort -V | tail -n 1)
  if [ "$maior" != "$novo_v" ]; then
    rm -f "$tmp"; echo "== Versao do GitHub ($novo_v) nao e mais nova que a atual ($atual_v)."; return 0
  fi
  echo "== Nova versao disponivel: $novo_v (atual: $atual_v)"
  read -r -p "   Atualizar agora? Um backup sera salvo antes. [s/N] " resp || resp="n"
  case "$resp" in s|S|sim|SIM|y|Y) ;; *) rm -f "$tmp"; echo "== Cancelado."; return 0 ;; esac

  if [ -f "$dest" ]; then
    bk="$PASTA_SISTEMA/backup/portlans_tyrano_${atual_v}_$(date +%Y%m%d_%H%M%S).sh"
    if cp -f -- "$dest" "$bk" 2>/dev/null; then echo "   Backup salvo em: $bk"; fi
  fi
  cp -f -- "$tmp" "$dest.novo" && mv -f -- "$dest.novo" "$dest" && chmod +x "$dest"
  rm -f "$tmp"
  echo "== Atualizado com sucesso para $novo_v!"
}

# ----------------------------------------------------------------------------
# Diagnostico de logs (correcao-tyrano)
# ----------------------------------------------------------------------------
diagnosticar_log() {
  local log="$1" nome out achou=0 linhas lib
  nome="$(basename "$log")"; nome="${nome%.*}"
  out="$PASTA_PRONTAS/$nome"
  mkdir -p "$out"
  {
    echo "DIAGNOSTICO PortLans TyranoScript $PORTLANS_VERSAO"
    echo "Log analisado: $log"
    echo "Data: $(date '+%Y-%m-%d %H:%M:%S')"
    echo "------------------------------------------------------------"
  } > "$out/DIAGNOSTICO.txt"

  achei() {  # achei "titulo" "o que fazer"
    achou=1
    { echo ""; echo "[ACHADO] $1"; echo "  -> $2"; } >> "$out/DIAGNOSTICO.txt"
  }

  if grep -qiE 'SingletonLock|profile .*in use|ProcessSingleton' "$log"; then
    achei "Perfil do Chromium travado (SingletonLock)." \
          "O lancador ja usa /tmp. Se aparecer de novo, confira se o jogo anterior foi encerrado e se o launcher e o gerado por esta versao."
  fi
  if grep -qE 'error while loading shared libraries' "$log"; then
    lib=$(grep -m1 -oE 'loading shared libraries: [^:]+' "$log" | sed 's/.*: //')
    achei "Falta uma biblioteca: ${lib:-desconhecida}." \
          "Coloque essa .so ARM64 na pasta libs/ da base (pasta 3) e gere o port de novo."
  fi
  if grep -qE "GLIBC_[0-9.]+' not found|version .GLIBC" "$log"; then
    achei "Versao de GLIBC incompativel com o binario nw." \
          "Use um NW.js/Westonpack compilado para a mesma base do seu Knulli."
  fi
  if grep -qiE 'segmentation fault|SIGSEGV|core dumped|Illegal instruction' "$log"; then
    achei "Falha grave (crash) no navegador." \
          "Tente gerar de novo sem --esticar, com --escala menor e PORTLANS_V8_MB menor (ex.: 192). Se persistir, envie o log completo."
  fi
  if grep -qiE 'out of memory|allocation failed|oom|Killed$|std::bad_alloc' "$log"; then
    achei "Memoria insuficiente (1 GB)." \
          "Feche outros apps, evite jogos com muitas imagens enormes e veja o log --diag (FPS/memoria)."
  fi
  if grep -qE 'Unknown GL option' "$log"; then
    achei "Chamada do westonwrap.sh com parametros a menos (Exit 127)." \
          "O westonwrap exige 4 parametros antes do jogo: backend renderer shell BIBLIOTECA_GL. Use 'drm gl kiosk crusty_x11egl'. Gere o .sh de novo."
  fi
  if grep -qiE 'pixman' "$log"; then
    achei "Westonpack caiu no renderizador pixman (tela preta/congelada)." \
          "O backend deve ser 'drm gl kiosk crusty_x11egl' (OpenGL ES pela Mali). Gere o .sh de novo com esta versao."
  fi
  if grep -qiE 'falling back to sw|glamor.*not available' "$log"; then
    achei "Xwayland caiu para renderizacao por software (glamor/GBM indisponivel)." \
          "O launcher desta versao ja usa 'drm gl kiosk crusty_x11egl', --use-gl=egl e sem --disable-gpu: e o melhor modo que aparece na tela. Compare o [PortLans-diag]."
  fi
  if grep -qiE 'event processing lagging behind|system is too slow' "$log"; then
    atraso=$(grep -m1 -oE 'lagging behind by [0-9]+ms' "$log" || true)
    achei "Weston/libinput avisou que o processamento de entrada esta atrasado (${atraso:-atraso})." \
          "E a prova direta de saturacao de CPU: o compositor nao acompanha o ritmo. Confira o [PortLans-diag] no launcher desta versao."
  fi
  if grep -qiE "Can.t load EGL/GL library" "$log"; then
    achei "O Weston carregou o libEGL.so errado (LD_LIBRARY_PATH global)." \
          "O LD_LIBRARY_PATH deve ir so no 'env ... nw' do jogo, nunca exportado antes do westonwrap."
  fi
  if grep -qE 'Function not implemented \(38\)' "$log"; then
    achei "SingletonLock no cartao SD (exFAT/FAT32 sem symlink)." \
          "O perfil precisa ficar em /tmp (RAM). O .sh gerado por esta versao ja faz isso."
  fi
  if grep -qiE 'weston|westonwrap|compositor|Failed to create|EGL|GLX|Could not connect to display' "$log"; then
    achei "Problema com Westonpack / video." \
          "Confirme weston_pkg_0.2.squashfs em PortMaster/libs ou na pasta libs/ do port, e teste outro valor de WESTON_MODE no .sh (padrao: drm gl kiosk crusty_x11egl)."
  fi
  if grep -qiE 'mount: |squashfs' "$log"; then
    achei "Possivel falha ao montar o squashfs." \
          "Veja se o arquivo existe e se o Knulli permite mount (PM_CAN_MOUNT)."
  fi
  if grep -qiE 'ERR_FILE_NOT_FOUND|Failed to load resource|Cannot find module|404 \(Not Found\)' "$log"; then
    linhas=$(grep -iE 'ERR_FILE_NOT_FOUND|Failed to load resource|Cannot find module|404' "$log" | head -n 8)
    achei "Arquivo nao encontrado pelo jogo (muito comum: MAIUSCULO/minusculo)." \
          "Gere de novo com --ajustar-caixa. Primeiras linhas:"
    printf '%s\n' "$linhas" | sed 's/^/     /' >> "$out/DIAGNOSTICO.txt"
  fi
  if grep -qE 'Uncaught|TypeError|ReferenceError|SyntaxError' "$log"; then
    linhas=$(grep -E 'Uncaught|TypeError|ReferenceError|SyntaxError' "$log" | head -n 8)
    achei "Erro de JavaScript (plugin do Tyrano ou codigo Cordova)." \
          "Se citar cordova/device/navigator.app, o shim do cordova.js precisa cobrir essa chamada. Primeiras linhas:"
    printf '%s\n' "$linhas" | sed 's/^/     /' >> "$out/DIAGNOSTICO.txt"
  fi
  if grep -qiE 'FPS|\[PortLans-diag\]' "$log"; then
    linhas=$(grep -E '\[PortLans-diag\]' "$log" | tail -n 3)
    if [ -n "$linhas" ]; then
      achei "Registro de desempenho (--diag) encontrado." "Ultimas leituras:"
      printf '%s\n' "$linhas" | sed 's/^/     /' >> "$out/DIAGNOSTICO.txt"
    fi
  fi

  if [ "$achou" -eq 0 ]; then
    { echo ""; echo "Nenhum padrao conhecido encontrado. Envie o log completo para analise manual."; } >> "$out/DIAGNOSTICO.txt"
  fi
  cp -f -- "$log" "$out/log_original.txt" 2>/dev/null || true
  echo " >> $nome: diagnostico em \"$out/DIAGNOSTICO.txt\""
}

corrigir_pasta() {
  local f n=0
  echo "== PortLans TyranoScript: analisando logs de \"$PASTA_CORRECAO\""
  shopt -s nullglob
  for f in "$PASTA_CORRECAO"/*.txt "$PASTA_CORRECAO"/*.log; do
    case "$(basename "$f")" in LEIA-ME.txt) continue ;; esac
    diagnosticar_log "$f"
    n=$((n+1))
  done
  shopt -u nullglob
  if [ "$n" -eq 0 ]; then echo "Nenhum log encontrado. Coloque o log.txt do jogo em: $PASTA_CORRECAO"; fi
}


# ----------------------------------------------------------------------------
# Base: o NW.js e MANUAL (usuario escolhe e coloca); as libs sao automaticas.
# ----------------------------------------------------------------------------
garantir_libs() {
  if [ -f "$PASTA_BASE_RUNTIME/libs/libnspr4.so" ]; then
    echo "[BASE] libs/ ja existe, pulando."
    return 0
  fi
  if [ -n "${PREFIX:-}" ] && [[ "$PREFIX" == *com.termux* ]]; then
    pkg install -y binutils xz-utils tar python >/dev/null 2>&1 || true
  fi
  command -v ar >/dev/null 2>&1 || { echo "ERRO: 'ar' ausente (pkg install binutils)."; return 1; }
  echo "[BASE] Resolvendo e baixando as bibliotecas Linux ARM64 (Debian Bookworm)..."
    python3 - "$PASTA_BASE_RUNTIME/libs" << 'PYEOF'
import gzip, os, re, shutil, subprocess, sys, urllib.request
from pathlib import Path

tmp = Path.home() / "deb_base_tmp"
shutil.rmtree(tmp, ignore_errors=True)
ext = tmp / "ext"
ext.mkdir(parents=True)
out = Path(sys.argv[1])
shutil.rmtree(out, ignore_errors=True)
out.mkdir(parents=True, exist_ok=True)

mirror = "https://deb.debian.org/debian"
raw = gzip.decompress(
    urllib.request.urlopen(f"{mirror}/dists/bookworm/main/binary-arm64/Packages.gz", timeout=45).read()
).decode("utf-8", "ignore")

pkgs, provides, deps = {}, {}, {}
cur = None
for line in raw.splitlines():
    if line.startswith("Package: "):
        cur = line[9:].strip(); deps[cur] = []
    elif line.startswith("Filename: ") and cur:
        pkgs[cur] = line[10:].strip()
    elif line.startswith("Provides: ") and cur:
        for p in line[10:].split(","):
            vp = re.split(r"[\s(:]", p.strip())[0]
            if vp and vp not in provides: provides[vp] = cur
    elif line.startswith("Depends: ") and cur:
        for g in line[9:].split(","):
            dp = re.split(r"[\s(:]", g.split("|")[0].strip())[0]
            if dp: deps[cur].append(dp)

roots = [
    "libnspr4","libnss3","libgtk-3-0","libgbm1","libasound2","libpulse0",
    "libxss1","libxtst6","libx11-xcb1","libxcb-dri3-0","libxshmfence1",
    "libudev1","libpci3","libsecret-1-0","libnotify4","libxkbcommon-x11-0",
    "libcups2","libdbus-1-3","libatk-bridge2.0-0","libxrandr2","libxcomposite1",
    "libxdamage1","libxcursor1","libxi6"
]
block = {"libc6","libgcc-s1","libstdc++6","libc-bin","libcrypt1"}
queue, resolved = list(roots), set()

while queue:
    item = queue.pop(0)
    real = item if item in pkgs else provides.get(item)
    if not real or real in resolved or real in block: continue
    if not (real.startswith("lib") or real == "zlib1g"): continue
    resolved.add(real)
    queue.extend(deps.get(real, []))

for i, p in enumerate(sorted(resolved), 1):
    print(f"  [{i}/{len(resolved)}] {p}")
    deb = tmp / "pkg.deb"
    urllib.request.urlretrieve(f"{mirror}/{pkgs[p]}", deb)
    subprocess.run(["ar", "x", str(deb)], cwd=tmp, check=True)
    for d in tmp.glob("data.tar*"):
        subprocess.run(["tar", "-xf", str(d), "-C", str(ext)], check=True)
        d.unlink()
    deb.unlink()

def resolve_real(p_obj):
    c = p_obj
    for _ in range(12):
        if not c.is_symlink(): return c if c.is_file() else None
        lk = os.readlink(c)
        nxt = (ext / lk.lstrip("/")) if lk.startswith("/") else (c.parent / lk)
        c = Path(os.path.normpath(str(nxt)))
    return None

skip = ("libc.so","libm.so","libdl.so","librt.so","libpthread.so","libresolv.so","ld-linux","libgcc_s","libstdc++","libutil.so","libanl.so","libcrypt.so")
count = 0
for root, _, fns in os.walk(ext):
    if "/lib/" not in root.replace("\\", "/") + "/": continue
    for fn in fns:
        if ".so" not in fn or fn.startswith(skip): continue
        rf = resolve_real(Path(root) / fn)
        if rf: shutil.copyfile(rf, out / fn); count += 1

shutil.rmtree(tmp, ignore_errors=True)
print(f"[BASE] Concluido! {count} bibliotecas prontas.")
PYEOF
  echo "== libs/ prontas."
}

# O NW.js e escolhido e colocado pelo usuario (MANUAL). As libs sao baixadas.
montar_base() {
  echo "== Conferindo a base em: $PASTA_BASE_RUNTIME"
  if [ ! -f "$PASTA_BASE_RUNTIME/nwjs/nw" ]; then
    echo "ERRO: NW.js nao encontrado em \"$PASTA_BASE_RUNTIME/nwjs/nw\"."
    echo "O NW.js e MANUAL: baixe o tar.gz oficial ARM64"
    echo "  https://dl.nwjs.io/<versao>/nwjs-<versao>-linux-arm64.tar.gz"
    echo "extraia e coloque a pasta 'nwjs/' (com o executavel 'nw') em:"
    echo "  $PASTA_BASE_RUNTIME"
    return 1
  fi
  garantir_libs || return 1
  echo "== Base pronta: NW.js (manual) + libs (automaticas)."
}

# ----------------------------------------------------------------------------
# Modos que terminam aqui
# ----------------------------------------------------------------------------
if [ "$OPT_VERIFICAR" -eq 1 ]; then if verificar_ambiente; then exit 0; else exit 1; fi; fi
if [ "$OPT_ATUALIZAR" -eq 1 ]; then if atualizar_online; then exit 0; else exit 1; fi; fi
portlans_init
if [ "$OPT_INSTALAR" -eq 1 ]; then instalar_comandos; exit 0; fi
if [ "$OPT_MONTAR_BASE" -eq 1 ]; then if montar_base; then exit 0; else exit 1; fi; fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "ERRO: python3 nao encontrado. Rode: bash instalar.sh"
  exit 1
fi

if [ "$OPT_APLICAR_LOG" -eq 1 ] && [ -n "$ENTRADA" ]; then
  if [ -f "$ENTRADA" ]; then diagnosticar_log "$ENTRADA"; else echo "ERRO: log nao encontrado: $ENTRADA"; exit 1; fi
  exit 0
fi
if [ "$OPT_APLICAR_LOG" -eq 1 ] || [ "$OPT_CORRIGIR" -eq 1 ]; then
  corrigir_pasta
  exit 0
fi

# ----------------------------------------------------------------------------
# Resolve a entrada: --entrada, caminho informado, ou o item da pasta 1.
# O nome do port e sempre o informado pelo usuario (nunca inventado).
# ----------------------------------------------------------------------------
if [ -n "$OPT_ENTRADA" ]; then ENTRADA="$OPT_ENTRADA"; fi
if [ -z "$ENTRADA" ]; then
  itens=()
  shopt -s nullglob
  for item in "$PASTA_ENTRADA"/*; do
    case "$(basename "$item")" in LEIA-ME.txt|*.bak|*.tmp) continue ;; esac
    itens+=("$item")
  done
  shopt -u nullglob
  if [ "${#itens[@]}" -eq 1 ]; then
    ENTRADA="${itens[0]}"
  elif [ "${#itens[@]}" -gt 1 ]; then
    if [ -n "$OPT_NOME" ]; then
      alvo="$(printf '%s' "$OPT_NOME" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/_/g')"
      for item in "${itens[@]}"; do
        base="$(basename "$item")"; base="${base%.*}"
        cand="$(printf '%s' "$base" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/_/g')"
        if [[ -n "$alvo" && ( "$cand" == *"$alvo"* || "$alvo" == *"$cand"* ) ]]; then
          ENTRADA="$item"; break
        fi
      done
    fi
    if [ -z "$ENTRADA" ]; then
      echo "ERRO: ha ${#itens[@]} itens na pasta 1."
      echo "Deixe apenas o jogo desejado la ou use --entrada=caminho/do/apk_ou_pasta."
      printf 'Itens encontrados:\n'
      for item in "${itens[@]}"; do printf '  - %s\n' "$(basename "$item")"; done
      exit 1
    fi
  else
    echo "ERRO: pasta 1 vazia. Coloque o APK ou a pasta do jogo em: $PASTA_ENTRADA"
    exit 1
  fi
fi

# ----------------------------------------------------------------------------
# A partir daqui: portar UM jogo
# ----------------------------------------------------------------------------
LOG_FERR="$PASTA_LOG_FERRAMENTA/port_$(date +%Y%m%d_%H%M%S).txt"
exec > >(tee -a "$LOG_FERR") 2>&1

if [ -d "$ENTRADA" ]; then ENTRADA=$(cd "$ENTRADA" && pwd); fi
if [ ! -e "$ENTRADA" ]; then echo "ERRO: nao encontrei: $ENTRADA"; exit 1; fi

WORK="$(mktemp -d "${TMPDIR:-/tmp}/portlans_tyrano_work_XXXXXX")"
trap 'rm -rf "$WORK"' EXIT
PYLIB="$WORK/lib.py"

cat > "$PYLIB" << 'PYEOF'
import os, re, sys, json, shutil, zipfile, unicodedata

def cmd_nome(a):
    s = unicodedata.normalize("NFKD", a[0]).encode("ascii", "ignore").decode()
    s = re.sub(r"[^A-Za-z0-9._-]+", "_", s).strip("._-")
    print(s or "jogo_tyrano")

def cmd_apk(a):
    apk, dest = a
    n = 0
    try:
        z = zipfile.ZipFile(apk)
    except Exception:
        sys.exit(2)
    with z:
        for m in z.namelist():
            if m.startswith("assets/www/") and not m.endswith("/"):
                rel = m[len("assets/www/"):]
                if ".." in rel.split("/"):
                    continue
                t = os.path.join(dest, rel)
                os.makedirs(os.path.dirname(t), exist_ok=True)
                with z.open(m) as f, open(t, "wb") as o:
                    shutil.copyfileobj(f, o)
                n += 1
    print(n)

def _procura(base, prof=4):
    base = os.path.abspath(base)
    for raiz, dirs, files in os.walk(base):
        d = os.path.relpath(raiz, base).count(os.sep) if raiz != base else 0
        if d >= prof:
            dirs[:] = []
        if "index.html" in files and ("tyrano" in dirs or "data" in dirs):
            return raiz
    return None

def cmd_raiz(a):
    base, extra = a
    r = _procura(base)
    if not r:
        for raiz, dirs, files in os.walk(base):
            if "package.nw" in files:
                os.makedirs(extra, exist_ok=True)
                try:
                    with zipfile.ZipFile(os.path.join(raiz, "package.nw")) as z:
                        z.extractall(extra)
                except Exception:
                    break
                r = _procura(extra)
                break
    if not r:
        sys.exit(3)
    print(r)

def cmd_config(a):
    www = a[0]
    w = h = 0
    p = os.path.join(www, "data", "system", "Config.tjs")
    if os.path.isfile(p):
        t = open(p, encoding="utf-8", errors="ignore").read()
        mw = re.search(r"^\s*;?\s*scWidth\s*=?\s*(\d+)", t, re.M)
        mh = re.search(r"^\s*;?\s*scHeight\s*=?\s*(\d+)", t, re.M)
        if mw and mh:
            w, h = int(mw.group(1)), int(mh.group(1))
    print(w, h)

def cmd_escala(a):
    """Descobre a escala pela largura real do jogo.

    Ordem: Config.tjs -> System.json -> package.json (somente se NAO for uma
    casca ja gerada pelo PortLans, que sempre tem window.width=640).
    """
    www = a[0]
    w = 0
    cfg = os.path.join(www, "data", "system", "Config.tjs")
    if os.path.isfile(cfg):
        m = re.search(r"^\s*;?\s*scWidth\s*=?\s*(\d+)",
                      open(cfg, encoding="utf-8", errors="ignore").read(), re.M)
        if m:
            w = int(m.group(1))
    if w <= 0:
        sj = os.path.join(www, "data", "System.json")
        if os.path.isfile(sj):
            try:
                w = int(json.load(open(sj, encoding="utf-8-sig")).get("advanced", {}).get("screenWidth") or 816)
            except Exception:
                w = 0
    if w <= 0:
        pkg = os.path.join(www, "package.json")
        if os.path.isfile(pkg):
            try:
                d = json.load(open(pkg, encoding="utf-8-sig"))
                if d.get("inject-js-end") != "cordova.js":
                    w = int(d.get("window", {}).get("width") or 0)
            except Exception:
                w = 0
    if w > 0:
        print(max(0.4, min(1.0, round(640.0 / w, 2))))
    else:
        print("0.5")

def cmd_css(a):
    p = os.path.join(a[0], "index.html")
    if not os.path.isfile(p):
        return
    h = open(p, encoding="utf-8", errors="ignore").read()
    c = "<style>html,body{margin:0!important;padding:0!important;width:100%!important;height:100%!important;overflow:hidden!important;background:#000!important;display:flex!important;align-items:center!important;justify-content:center!important;}</style>"
    if "justify-content:center!important" not in h:
        h = h.replace("</head>", c + "</head>", 1) if "</head>" in h else c + h
        open(p, "w", encoding="utf-8").write(h)

def cmd_pacote(a):
    www, nome, mb, escala = a[0], a[1], a[2], a[3]
    p = os.path.join(www, "package.json")
    d = {}
    if os.path.isfile(p):
        try:
            d = json.load(open(p, encoding="utf-8-sig"))
        except Exception:
            d = {}
    d.pop("inject_js_end", None)
    d["name"] = re.sub(r"[^a-z0-9_-]+", "-", nome.lower()).strip("-") or "jogo"
    if not d.get("main") or not os.path.isfile(os.path.join(www, str(d.get("main")))):
        d["main"] = "index.html"
    w = {"title": nome, "width": 640, "height": 480, "fullscreen": True,
         "frame": False, "toolbar": False, "resizable": False}
    d["window"] = w
    d["chromium-args"] = "--no-sandbox --disable-gpu --disable-gpu-compositing --disable-dev-shm-usage --autoplay-policy=no-user-gesture-required --force-device-scale-factor=" + str(escala)
    d["js-flags"] = "--max-old-space-size=" + str(mb)
    d["inject-js-end"] = "cordova.js"
    json.dump(d, open(p, "w", encoding="utf-8"), ensure_ascii=False, indent=2)

EXT = r"png|jpe?g|gif|webp|ogg|mp3|m4a|aac|wav|mp4|webm|ks|js|css|json|ttf|otf|woff2?"
RX = re.compile(r"([^\s\"'=\[\]<>|,;]+?\.(?:%s))(?=[\"'\s\]\[<>,;|]|$)" % EXT, re.I)

def _indice(www):
    exato, baixo = {}, {}
    for raiz, _, files in os.walk(www):
        for f in files:
            exato.setdefault(f, []).append(os.path.join(raiz, f))
            baixo.setdefault(f.lower(), set()).add(f)
    return exato, baixo

def _refs(www):
    refs = {}
    for raiz, _, files in os.walk(www):
        if os.sep + "tyrano" in raiz + os.sep or raiz.endswith(os.sep + "tyrano"):
            continue
        for f in files:
            if not f.lower().endswith(".ks"):
                continue
            try:
                t = open(os.path.join(raiz, f), encoding="utf-8", errors="ignore").read()
            except Exception:
                continue
            for m in RX.finditer(t):
                b = m.group(1).replace("\\", "/").split("/")[-1]
                if "%" in b or "{" in b or "&" in b:
                    continue
                refs.setdefault(b.lower(), set()).add(b)
    return refs

def cmd_caixa(a):
    www, ajustar = a[0], a[1] == "1"
    exato, baixo = _indice(www)
    refs = _refs(www)
    diverg, ausentes = [], 0
    for low, escritos in refs.items():
        for b in escritos:
            if b in exato:
                continue
            if low in baixo:
                diverg.append((b, low))
            else:
                ausentes += 1
    diverg = sorted(set(diverg))
    renom = 0
    if ajustar and diverg:
        for b, low in diverg:
            escritos = refs[low]
            reais = baixo[low]
            if len(reais) != 1:
                continue
            real = next(iter(reais))
            if len(exato[real]) != 1 or b in exato:
                continue
            if any(e in exato for e in escritos):
                continue
            src = exato[real][0]
            dst = os.path.join(os.path.dirname(src), b)
            if not os.path.exists(dst):
                os.rename(src, dst)
                renom += 1
                exato.setdefault(b, []).append(dst)
    print("CAIXA_DIVERGENTES=%d" % len(diverg))
    print("CAIXA_RENOMEADOS=%d" % renom)
    print("REFS_SEM_ARQUIVO=%d" % ausentes)
    for b, low in diverg[:10]:
        print("  exemplo: .ks pede '%s' mas existe '%s'" % (b, next(iter(baixo[low]))))

def cmd_auditoria(a):
    www = a[0]
    total = 0
    grandes, videos, m4a = [], 0, 0
    for raiz, _, files in os.walk(www):
        for f in files:
            p = os.path.join(raiz, f)
            try:
                s = os.path.getsize(p)
            except OSError:
                continue
            total += s
            if s > 20 * 1024 * 1024:
                grandes.append((s, os.path.relpath(p, www)))
            fl = f.lower()
            if fl.endswith((".mp4", ".mov", ".avi", ".flv", ".wmv")):
                videos += 1
            if fl.endswith((".m4a", ".aac")):
                m4a += 1
    mb = total // (1024 * 1024)
    print(" [INFO] Tamanho do www: %d MB (recomendado < 900 MB para 1 GB de RAM)" % mb)
    pj = os.path.join(www, "package.json")
    try:
        d = json.load(open(pj, encoding="utf-8"))
        ok = os.path.isfile(os.path.join(www, d.get("main", "index.html")))
        print(" [%s] package.json valido (main existe)" % ("OK" if ok else "ERRO"))
        inj = d.get("inject-js-end")
        print(" [%s] inject-js-end -> %s" % ("OK" if inj and os.path.isfile(os.path.join(www, inj)) else "ERRO", inj))
    except Exception:
        print(" [ERRO] package.json ausente ou invalido")
    for s, r in sorted(grandes, reverse=True)[:5]:
        print(" [AVISO] arquivo grande (%d MB): %s" % (s // (1024 * 1024), r))
    if videos:
        print(" [AVISO] %d video(s) mp4/mov: o NW.js padrao nao tem codec H.264; podem nao tocar." % videos)
    if m4a:
        print(" [AVISO] %d audio(s) m4a/aac: podem nao tocar no NW.js padrao (use --audio-ogg)." % m4a)

if __name__ == "__main__":
    globals()["cmd_" + sys.argv[1]](sys.argv[2:])
PYEOF

py() { python3 "$PYLIB" "$@"; }

# ----------------------------------------------------------------------------
# [1/8] Origem
# ----------------------------------------------------------------------------
etapa1_origem() {
  local bruto raiz n
  echo "[1/8] Lendo a origem: $ENTRADA"
  if [ -d "$ENTRADA" ]; then
    NOME_SUGERIDO="$(basename "$ENTRADA")"
  else
    NOME_SUGERIDO="$(basename "$ENTRADA")"; NOME_SUGERIDO="${NOME_SUGERIDO%.*}"
  fi
  if ! NOME_BASE="$(pedir_nome "$NOME_SUGERIDO")"; then exit 1; fi
  NOME_LIMPO="$(py nome "$NOME_BASE")"
  DEST_DIR="$BASE_PORTS/$NOME_LIMPO"
  GAME_WWW="$DEST_DIR/www"

  if [ -e "$DEST_DIR" ]; then
    echo "      Ja existe um port com esse nome; ele sera refeito do zero."
    if [ -d "$DEST_DIR/userdata" ]; then
      echo "      Saves preservados (userdata/) antes de refazer o port."
      mkdir -p "$WORK/userdata_anterior"
      cp -a "$DEST_DIR/userdata/." "$WORK/userdata_anterior/" 2>/dev/null || true
    fi
    rm -rf "$DEST_DIR"
  fi
  rm -f "$BASE_PORTS/$NOME_LIMPO.sh"
  mkdir -p "$GAME_WWW"
  bruto="$WORK/bruto"; mkdir -p "$bruto"

  if [ -f "$ENTRADA" ]; then
    case "${ENTRADA,,}" in
      *.apk|*.zip|*.nw)
        if ! n=$(py apk "$ENTRADA" "$bruto"); then
          echo "ERRO: nao consegui abrir '$ENTRADA' como ZIP/APK."; exit 1
        fi
        if [ "${n:-0}" -eq 0 ]; then
          # Pode ser um zip comum (sem assets/www): extrai tudo
          python3 - "$ENTRADA" "$bruto" << 'PY2'
import sys, zipfile
zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])
PY2
        fi
        ;;
      *) echo "ERRO: formato nao suportado (use APK, ZIP ou pasta)."; exit 1 ;;
    esac
  else
    cp -a "$ENTRADA/." "$bruto/"
  fi

  if ! raiz=$(py raiz "$bruto" "$WORK/pkgnw"); then
    echo "ERRO: nao achei index.html + pasta tyrano/ (ou data/). Isso nao parece um jogo TyranoScript."
    exit 1
  fi

  if [ -f "$raiz/js/rpg_core.js" ] || [ -f "$raiz/js/rmmz_core.js" ]; then
    if [ "${PORTLANS_FORCAR:-0}" != "1" ]; then
      echo "ERRO: este projeto e RPG Maker, nao TyranoScript. Use a ferramenta correta (ou PORTLANS_FORCAR=1)."
      exit 1
    fi
  fi
  if [ ! -d "$raiz/tyrano" ] && [ "${PORTLANS_FORCAR:-0}" != "1" ]; then
    echo "ERRO: nao encontrei a pasta tyrano/ (motor TyranoScript). Use PORTLANS_FORCAR=1 para ignorar."
    exit 1
  fi

  cp -a "$raiz/." "$GAME_WWW/"
  echo "      Jogo: $NOME_LIMPO  |  origem do www: ${raiz#$bruto}"
}

# ----------------------------------------------------------------------------
# [2/8] Limpeza (sem renomear arquivos: as referencias dos .ks usam a caixa original)
# ----------------------------------------------------------------------------
etapa2_limpar() {
  echo "[2/8] Limpando sobras de Windows/Android (nomes de arquivos NAO sao alterados)..."
  find "$GAME_WWW" -maxdepth 1 \( -iname '*.exe' -o -iname '*.dll' -o -iname 'nw.pak' \
    -o -iname 'nw_100_percent.pak' -o -iname 'nw_200_percent.pak' -o -iname 'resources.pak' \
    -o -iname 'icudtl.dat' -o -iname 'natives_blob.bin' -o -iname 'snapshot_blob.bin' \
    -o -iname 'v8_context_snapshot.bin' -o -iname 'credits.html' -o -iname 'cordova.js' \
    -o -iname 'cordova_plugins.js' \) -type f -delete
  rm -rf "$GAME_WWW/swiftshader" "$GAME_WWW/__MACOSX" 2>/dev/null || true
  if [ -d "$GAME_WWW/locales" ] && ls "$GAME_WWW/locales/"*.pak >/dev/null 2>&1; then rm -rf "$GAME_WWW/locales"; fi
  find "$GAME_WWW" \( -iname 'Thumbs.db' -o -iname 'desktop.ini' -o -iname '*.lnk' -o -name '.DS_Store' \) -type f -delete
}

# ----------------------------------------------------------------------------
# [3/8] Casca: package.json + cordova.js (shim + tela esticada)
# ----------------------------------------------------------------------------
etapa3_casca() {
  local wh stretch
  echo "[3/8] Gerando a casca NW.js (package.json + cordova.js + CSS de centralizacao)..."
  wh="$(py config "$GAME_WWW")"
  GAME_W="${wh% *}"; GAME_H="${wh#* }"
  if [ "${GAME_W:-0}" -gt 0 ]; then
    echo "      Resolucao do jogo (Config.tjs): ${GAME_W}x${GAME_H}"
  else
    echo "      Config.tjs sem scWidth/scHeight: o cordova.js vai ler o tamanho em tempo de execucao."
  fi
  if [ -n "$OPT_ESCALA" ] && [[ "$OPT_ESCALA" =~ ^[0-9]*\.?[0-9]+$ ]] && \
     awk -v e="$OPT_ESCALA" 'BEGIN { exit !(e >= 0.4 && e <= 2.0) }'; then
    ESCALA="$OPT_ESCALA"
  else
    if [ -n "$OPT_ESCALA" ]; then
      echo "      [AVISO] --escala=$OPT_ESCALA invalido (use entre 0.4 e 2.0). Calculando automaticamente..."
    fi
    ESCALA="$(py escala "$GAME_WWW")"
  fi
  echo "      Escala do Chromium (640 / largura do jogo): $ESCALA  (mude com --escala=N)"
  py pacote "$GAME_WWW" "$NOME_LIMPO" "${PORTLANS_V8_MB:-256}" "$ESCALA"
  py css "$GAME_WWW"

  if [ "$OPT_ESTICAR" -eq 1 ]; then stretch="true"; else stretch="false"; fi

  {
    printf '/* PortLans TyranoScript %s - gerado automaticamente (uso pessoal). */\n' "$PORTLANS_VERSAO"
    printf 'var __PL_STRETCH = %s, __PL_DIAG = %s, __PL_W = %s, __PL_H = %s;\n' \
      "$stretch" "$([ "$OPT_DIAG" -eq 1 ] && echo true || echo false)" "${GAME_W:-0}" "${GAME_H:-0}"
    cat << 'JSEOF'
(function () {
  if (window.__portlans_ok) return;
  window.__portlans_ok = true;

  /* ---- Shim Cordova / mobile: evita travar em chamadas que so existem no Android ---- */
  function sair() {
    try { require('nw.gui').App.quit(); } catch (e) { try { window.close(); } catch (e2) {} }
  }
  var noop = function () {};
  window.cordova = window.cordova || {
    platformId: 'android', version: '0.0.0', exec: noop,
    require: function () { return {}; }, define: noop,
    addDocumentEventHandler: noop, fireDocumentEvent: noop,
    plugins: {}, file: {}
  };
  window.device = window.device || { platform: 'Android', cordova: '0.0.0', model: 'PortLans', version: '10', uuid: 'portlans' };
  window.plugins = window.plugins || {};
  navigator.app = navigator.app || { exitApp: sair, backHistory: noop, clearHistory: noop, loadUrl: noop };
  navigator.splashscreen = navigator.splashscreen || { hide: noop, show: noop };
  window.StatusBar = window.StatusBar || { hide: noop, show: noop, overlaysWebView: noop };
  window.Keyboard = window.Keyboard || { hide: noop, show: noop };
  window.AndroidFullScreen = window.AndroidFullScreen || { immersiveMode: function (ok) { if (ok) ok(); }, leanMode: noop };

  function deviceready() {
    try { document.dispatchEvent(new Event('deviceready')); } catch (e) {}
  }
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', function () { setTimeout(deviceready, 50); });
  } else {
    setTimeout(deviceready, 50);
  }

  /* ---- Tela esticada: preenche toda a tela 4:3 sem faixas pretas ---- */
  var travado = false;
  function tamanhoOriginal(b) {
    var w = __PL_W, h = __PL_H;
    if (!w || !h) {
      try {
        w = parseFloat(window.TYRANO.kag.config.scWidth);
        h = parseFloat(window.TYRANO.kag.config.scHeight);
      } catch (e) {}
    }
    if (!w || !h) { w = parseFloat(b.style.width) || b.offsetWidth; h = parseFloat(b.style.height) || b.offsetHeight; }
    return [w, h];
  }
  function esticar() {
    var b = document.getElementById('tyrano_base');
    if (!b || travado) return;
    var wh = tamanhoOriginal(b);
    if (!wh[0] || !wh[1]) return;
    var t = 'scale(' + (window.innerWidth / wh[0]) + ',' + (window.innerHeight / wh[1]) + ')';
    if (b.style.transform === t && b.style.left === '0px') return;
    travado = true;
    b.style.setProperty('transform', t, 'important');
    b.style.setProperty('transform-origin', '0 0', 'important');
    b.style.setProperty('position', 'absolute', 'important');
    b.style.setProperty('left', '0px', 'important');
    b.style.setProperty('top', '0px', 'important');
    b.style.setProperty('margin', '0', 'important');
    travado = false;
  }
  if (__PL_STRETCH) {
    var obs = new MutationObserver(function () { esticar(); });
    function ligar() {
      obs.observe(document.documentElement, { childList: true, subtree: true });
      var b = document.getElementById('tyrano_base');
      if (b) obs.observe(b, { attributes: true, attributeFilter: ['style'] });
      esticar();
    }
    if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', ligar); else ligar();
    window.addEventListener('resize', esticar);
    setInterval(function () {
      var b = document.getElementById('tyrano_base');
      if (b && !b.__pl_obs) { b.__pl_obs = true; obs.observe(b, { attributes: true, attributeFilter: ['style'] }); }
      esticar();
    }, 1000);
  }

  /* ---- Diagnostico (--diag): FPS e memoria a cada 10 s no log ---- */
  if (__PL_DIAG) {
    var frames = 0, t0 = Date.now();
    (function tick() { frames++; requestAnimationFrame(tick); })();
    setInterval(function () {
      var dt = (Date.now() - t0) / 1000, mem = '';
      try { mem = ' heapMB=' + Math.round(performance.memory.usedJSHeapSize / 1048576); } catch (e) {}
      console.log('[PortLans-diag] fps=' + (frames / dt).toFixed(1) + mem);
      frames = 0; t0 = Date.now();
    }, 10000);
  }
  window.addEventListener('error', function (e) { console.log('[PortLans-erro] ' + e.message + ' @ ' + e.filename + ':' + e.lineno); });
})();
JSEOF
  } > "$GAME_WWW/cordova.js"
}

# ----------------------------------------------------------------------------
# [4/8] Audio (opcional)
# ----------------------------------------------------------------------------
etapa4_audio() {
  local f n=0 out
  if [ "$OPT_AUDIO_OGG" -ne 1 ]; then
    echo "[4/8] Audio: sem conversao (use --audio-ogg se os .m4a nao tocarem)."
    return 0
  fi
  if ! command -v ffmpeg >/dev/null 2>&1; then
    echo "[4/8] AVISO: ffmpeg ausente (pkg install ffmpeg). Audio nao convertido."
    return 0
  fi
  echo "[4/8] Convertendo .m4a/.aac para .ogg e ajustando referencias em data/ e index.html..."
  while IFS= read -r -d '' f; do
    out="${f%.*}.ogg"
    if ffmpeg -nostdin -loglevel error -y -i "$f" -c:a libvorbis -q:a 4 "$out"; then
      rm -f -- "$f"; n=$((n+1))
    else
      echo "      [AVISO] falhou: $f"; rm -f -- "$out"
    fi
  done < <(find "$GAME_WWW" \( -iname '*.m4a' -o -iname '*.aac' \) -type f -print0)
  if [ "$n" -gt 0 ]; then
    find "$GAME_WWW" -type f \( -name '*.ks' -o -name '*.json' -o -name '*.js' -o -name '*.tjs' -o -name '*.html' -o -name '*.css' \) \
      -exec sed -i -E 's/\.(m4a|M4A|aac|AAC)([^A-Za-z0-9_])/.ogg\2/g' {} + 2>/dev/null || true
  fi
  echo "      $n arquivo(s) convertido(s)."
}

# ----------------------------------------------------------------------------
# [5/8] Maiusculas/minusculas
# ----------------------------------------------------------------------------
etapa5_caixa() {
  local ajustar=0
  if [ "$OPT_AJUSTAR_CAIXA" -eq 1 ]; then ajustar=1; fi
  echo "[5/8] Conferindo MAIUSCULO/minusculo entre os .ks e os arquivos reais..."
  py caixa "$GAME_WWW" "$ajustar" | sed 's/^/      /'
  if [ "$ajustar" -eq 0 ]; then
    echo "      (Se houver divergentes e o jogo nao achar arquivos no console, gere de novo com --ajustar-caixa.)"
  fi
}

# ----------------------------------------------------------------------------
# [6/8] Base NW.js + Westonpack
# ----------------------------------------------------------------------------
etapa6_base() {
  echo "[6/8] Preparando a base ARM64 (NW.js manual + libs automaticas)..."
  if ! montar_base; then
    echo "ERRO: base incompleta. O port nao sai pronto de primeira."
    exit 1
  fi
  cp -a "$PASTA_BASE_RUNTIME/nwjs" "$DEST_DIR/nwjs"
  cp -a "$PASTA_BASE_RUNTIME/libs" "$DEST_DIR/libs"
  chmod +x "$DEST_DIR/nwjs/nw" 2>/dev/null || true
  mkdir -p "$DEST_DIR/userdata"
  if [ -d "$WORK/userdata_anterior" ]; then
    cp -a "$WORK/userdata_anterior/." "$DEST_DIR/userdata/" 2>/dev/null || true
    echo "      Saves restaurados para userdata/."
  fi
  echo "      Base copiada para o port (nwjs/ + libs/)."
}

# ----------------------------------------------------------------------------
# [7/8] game.gptk + lancador
# ----------------------------------------------------------------------------
etapa7_lancador() {
  local SH_FILE="$BASE_PORTS/$NOME_LIMPO.sh"
  echo "[7/8] Gerando game.gptk e $NOME_LIMPO.sh (Unix LF)..."
  cat > "$DEST_DIR/game.gptk" << 'GPTKEOF'
# PortLans TyranoScript - D-Pad controla o mouse (console sem analogico)
# Tem que ficar DENTRO da pasta do jogo: roms/ports/<jogo>/game.gptk
up = mouse_movement_up
dpad_mouse_step = 10
a = mouse_left
b = mouse_right
x = space
y = enter
l1 = mouse_left
l2 = mouse_slow
r1 = mouse_left
r2 = enter
start = enter
select = esc
mouse_slow_scale = 35
mouse_delay = 16
GPTKEOF

  {
    printf '#!/bin/bash\n'
    printf '# Gerado pelo PortLans TyranoScript v%s - port de USO PESSOAL (copia propria). Nao distribuir; nao submeter ao PortMaster.\n' "$PORTLANS_VERSAO"
    printf 'GAME_NAME=%q\n' "$NOME_LIMPO"
    printf 'ESCALA=%q\n' "$ESCALA"
    printf 'WESTON_MODE=%q\n' "${PORTLANS_WESTON_MODE:-drm gl kiosk crusty_x11egl}"
    cat << 'SHEOF'
XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi

if [ ! -f "$controlfolder/control.txt" ]; then
  echo "ERRO: $controlfolder/control.txt nao encontrado."
  exit 1
fi
source "$controlfolder/control.txt"
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

GAMEDIR="/$directory/ports/$GAME_NAME"
cd "$GAMEDIR" || exit 1

> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1

export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"

weston_dir=/tmp/weston_pkg
PERFIL="/tmp/${GAME_NAME}_userdata"
GPTOKEYB_PID=""

# Saida unica: salva o perfil, mata gptokeyb/weston e devolve o video ao menu.
# O trap tambem roda em erro/CTRL+C, entao o save nao depende de Select+Start.
finalizar() {
  local rc=$?
  trap - EXIT
  if [ -d "$PERFIL" ]; then
    rm -f "$PERFIL"/Singleton* 2>/dev/null || true
    rm -rf "$PERFIL/Default/Cache" "$PERFIL/Default/Code Cache" \
           "$PERFIL/Default/GPUCache" "$PERFIL/ShaderCache" "$PERFIL/GrShaderCache" 2>/dev/null || true
    mkdir -p "$GAMEDIR/userdata"
    cp -rL "$PERFIL/." "$GAMEDIR/userdata/" 2>/dev/null || true
    sync
    rm -rf "$PERFIL"
  fi
  [ -n "$GPTOKEYB_PID" ] && kill "$GPTOKEYB_PID" 2>/dev/null || true
  $ESUDO killall -9 wp_weston seatd 2>/dev/null || true
  $ESUDO umount "$weston_dir" 2>/dev/null || true
  if command -v python3 >/dev/null 2>&1; then
    python3 -c 'import fcntl, os; fd=os.open("/dev/tty1", os.O_RDWR); fcntl.ioctl(fd, 0x4B3A, 0x00); os.close(fd)' 2>/dev/null || true
  fi
  if command -v pm_finish >/dev/null 2>&1; then pm_finish; fi
  return "$rc"
}
trap finalizar EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# Localiza o squashfs do Westonpack (PortMaster -> port)
weston_sq=""
for _cand in \
  "$controlfolder/libs/weston_pkg_0.2.squashfs" \
  "$GAMEDIR/libs/weston_pkg_0.2.squashfs" \
  "/userdata/roms/ports/PortMaster/libs/weston_pkg_0.2.squashfs" \
  "/roms/ports/PortMaster/libs/weston_pkg_0.2.squashfs" \
  "/roms2/ports/PortMaster/libs/weston_pkg_0.2.squashfs"; do
  if [ -f "$_cand" ]; then weston_sq="$_cand"; break; fi
done
if [ -z "$weston_sq" ]; then
  echo "ERRO: weston_pkg_0.2.squashfs nao encontrado (PortMaster/libs ou libs/ do port)."
  exit 1
fi
if [ ! -f "$GAMEDIR/nwjs/nw" ]; then
  echo "ERRO: $GAMEDIR/nwjs/nw ausente. Coloque o NW.js ARM64 manualmente na pasta 3 do PortLans e gere o port de novo."
  exit 1
fi

$ESUDO mkdir -p "$weston_dir"
$ESUDO umount "$weston_dir" 2>/dev/null || true
if ! $ESUDO mount "$weston_sq" "$weston_dir"; then
  echo "ERRO: falha ao montar $weston_sq em $weston_dir."
  exit 1
fi

# Perfil do Chromium na RAM (/tmp): exFAT/FAT32 nao suportam o SingletonLock.
mkdir -p "$GAMEDIR/userdata"
rm -rf "$PERFIL"; mkdir -p "$PERFIL"
cp -r "$GAMEDIR/userdata/." "$PERFIL/" 2>/dev/null || true
rm -f "$PERFIL"/Singleton* 2>/dev/null || true

chmod +x "$GAMEDIR/nwjs/nw" 2>/dev/null || true

$GPTOKEYB "nw" -c "$GAMEDIR/game.gptk" &
GPTOKEYB_PID=$!
if command -v pm_platform_helper >/dev/null 2>&1; then
  pm_platform_helper "$GAMEDIR/nwjs/nw"
fi

# westonwrap.sh exige EXATAMENTE 4 parametros antes do jogo: backend renderer shell gl_option.
# WESTON_MODE pode ser alterado no .sh sem editar esta linha.
read -r -a _wm <<< "$WESTON_MODE"
if [ "${#_wm[@]}" -ne 4 ]; then _wm=(drm gl kiosk crusty_x11egl); fi

# O LD_LIBRARY_PATH vai SO no 'env ... nw' (global quebraria o libEGL do Weston).
$ESUDO env CRUSTY_BLOCK_INPUT=1 CRUSTY_FPS=1 "$weston_dir/westonwrap.sh" "${_wm[@]}" \
  env -u DBUS_SESSION_BUS_ADDRESS LD_LIBRARY_PATH="$GAMEDIR/libs:$GAMEDIR/nwjs/lib" \
  "$GAMEDIR/nwjs/nw" \
  --use-gl=egl --no-sandbox \
  --disable-dev-shm-usage \
  --autoplay-policy=no-user-gesture-required \
  --enable-logging=stderr \
  --force-device-scale-factor="$ESCALA" \
  --js-flags="--max-old-space-size=${PORTLANS_V8_MB:-256}" \
  --user-data-dir="$PERFIL" \
  "$GAMEDIR/www"

exit 0
SHEOF
  } > "$SH_FILE"

  # --enable-logging=stderr ja vai no launcher: o console do jogo sempre aparece
  # no log.txt (e o [PortLans-diag], quando usado, tambem).

  sed -i 's/\r$//' "$SH_FILE"
  chmod +x "$SH_FILE"
  cat > "$DEST_DIR/AVISO-USO-PESSOAL.txt" << 'AVISO'
PORT DE USO PESSOAL - gerado pelo PortLans TyranoScript

Este port foi criado a partir de uma copia do jogo que o proprio usuario possui,
para rodar no dispositivo dele. NAO e um pacote para distribuicao:
  - nao publique, nao compartilhe e nao suba este port em nenhum site ou repositorio;
  - nao envie ao PortMaster nem a outro catalogo de ports;
  - o PortLans nao inclui jogos, nao remove protecoes e nao descriptografa arquivos.
AVISO
}

# ----------------------------------------------------------------------------
# [8/8] Auditoria final
# ----------------------------------------------------------------------------
etapa8_auditoria() {
  local SH_FILE="$BASE_PORTS/$NOME_LIMPO.sh"
  echo "[8/8] Auditoria final..."
  if bash -n "$SH_FILE" 2>/dev/null; then echo " [OK] Sintaxe do lancador validada."; else echo " [ERRO] Falha de sintaxe em $SH_FILE"; fi
  if grep -q $'\r' "$SH_FILE"; then echo " [ERRO] Lancador contem CRLF."; fi
  py auditoria "$GAME_WWW"
  if [ ! -f "$DEST_DIR/nwjs/nw" ] || [ ! -d "$DEST_DIR/libs" ]; then
    echo " [ERRO] O port NAO ficou completo (falta nwjs/nw ou libs/)."
  else
    echo " [OK] Port completo: nwjs/ (que voce colocou) + libs/ (baixadas automaticamente)."
  fi
  echo " [INFO] Tamanho do port: $(du -sm "$DEST_DIR" | awk '{print $1}') MB"
  echo " >> PRONTO: copie a PASTA AMARELA \"$DEST_DIR\" e o launcher \"$SH_FILE\" para roms/ports/."
  echo " >> Dentro da pasta do port ja esta o game.gptk (cruzinha = mouse; A = clique)."
  echo " >> DESEMPENHO ESPERADO neste hardware (1 GB, Xwayland em software):"
  echo "      LISO    - abre e roda com fluidez (projetos leves)."
  echo "      MEDIANO - abre e da para jogar, com pausas em trocas de cena."
  echo "      TRAVADO - nao abre, tela preta ou fecha sozinho (assets muito pesados)."
  echo " >> Se travar: copie o log.txt da pasta do jogo para \"$PASTA_CORRECAO\" e digite: correcao-tyrano"
  echo "=================================================================="
}

echo "=================================================================="
echo " PortLans TyranoScript $PORTLANS_VERSAO"
echo "=================================================================="
etapa1_origem
etapa2_limpar
etapa3_casca
etapa4_audio
etapa5_caixa
etapa6_base
etapa7_lancador
etapa8_auditoria

