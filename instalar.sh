#!/bin/bash
# =============================================================================
# PortLans TyranoScript - instalador/atualizador para Termux (Android)
# Instala o comando PortLansTyranoScript e cria a estrutura de pastas.
# Nao apaga jogos, logs, plugins, correcoes nem userdata (saves).
# Uso: bash instalar.sh
# Para testar sem Termux: PORTLANS_MODO_TESTE=1 bash instalar.sh
# PORTLANS_REF pode fixar uma tag/commit ao atualizar via git.
# =============================================================================
PORTLANS_AUTO_UPDATE=1
AQUI="$(cd "$(dirname "$0")" && pwd)"
SCRIPT="$AQUI/PortLansTyranoScript.sh"
INSTALADOR="$AQUI/instalar.sh"
REF="${PORTLANS_REF:-main}"
REPO_RAW="https://raw.githubusercontent.com/yuki-bits/PortLans-TyranoScript/$REF"

say()  { printf '\n==> %s\n' "$*"; }
fail() { printf '\n[ERRO] %s\n' "$*"; exit 1; }

validar_script() {
  local f="$1" papel="$2"
  [ -s "$f" ] || { echo "arquivo vazio: $papel"; return 1; }
  head -n 1 "$f" | grep -Eq '^(#! */bin/(ba)?sh|#! */usr/bin/env (ba)?sh)' || {
    echo "shebang invalido: $papel"; return 1;
  }
  bash -n "$f" 2>/dev/null || { echo "sintaxe bash invalida: $papel"; return 1; }
  case "$papel" in
    PortLansTyranoScript.sh)
      grep -q '^PORTLANS_VERSAO=' "$f" || { echo "sem PORTLANS_VERSAO: $papel"; return 1; } ;;
    instalar.sh)
      grep -q '^PORTLANS_AUTO_UPDATE=1$' "$f" || { echo "sem marcador do atualizador: $papel"; return 1; } ;;
  esac
  return 0
}

if [ "${PORTLANS_MODO_TESTE:-0}" != "1" ] && { [ -z "${PREFIX:-}" ] || [[ "$PREFIX" != *com.termux* ]]; }; then
  echo "Este instalador e para o Termux (Android)."
  echo "Em Linux/PC, para testar: PORTLANS_MODO_TESTE=1 bash instalar.sh"
  echo "Ou instale os comandos manualmente:"
  echo "  PORTLANS_DIR=\"\$HOME/PortLans-Tyrano\" bash PortLansTyranoScript.sh --instalar-comandos"
  exit 1
fi

if [ "${PORTLANS_MODO_TESTE:-0}" != "1" ]; then
  say "1/5 Verificando atualizacoes no GitHub (ref: $REF)"
  [ "$REF" = "main" ] && echo "Aviso: 'main' e branch movel. Para fixar: PORTLANS_REF=v1.0 bash instalar.sh"
  if command -v curl >/dev/null 2>&1; then
    TMP="$(mktemp -d "$AQUI/.portlans-update.XXXXXX" 2>/dev/null || mktemp -d)" || fail "Nao consegui criar temporaria."
    trap 'rm -rf "$TMP"' EXIT
    if curl -fsSL --retry 2 --connect-timeout 20 "$REPO_RAW/PortLansTyranoScript.sh" -o "$TMP/PortLansTyranoScript.sh" \
       && curl -fsSL --retry 2 --connect-timeout 20 "$REPO_RAW/instalar.sh" -o "$TMP/instalar.sh"; then
      if validar_script "$TMP/PortLansTyranoScript.sh" "PortLansTyranoScript.sh" \
         && validar_script "$TMP/instalar.sh" "instalar.sh"; then
        REMOTO="$(grep -m1 '^PORTLANS_VERSAO=' "$TMP/PortLansTyranoScript.sh" | cut -d'"' -f2)"
        LOCAL="$(grep -m1 '^PORTLANS_VERSAO=' "$SCRIPT" 2>/dev/null | cut -d'"' -f2 || true)"
        if cmp -s "$TMP/PortLansTyranoScript.sh" "$SCRIPT" && cmp -s "$TMP/instalar.sh" "$INSTALADOR"; then
          echo "Ja esta atualizado (versao ${REMOTO:-desconhecida})."
        else
          printf '\nAtualizar de %s para %s? [s/N] ' "${LOCAL:-desconhecida}" "${REMOTO:-desconhecida}"
          resp=""
          read -r resp || resp=""
          case "$resp" in
            s|S|sim|SIM|Sim)
              STAMP="$(date +%Y%m%d_%H%M%S)"
              [ ! -f "$SCRIPT" ] || cp -p "$SCRIPT" "$SCRIPT.bak_$STAMP" || fail "Falha no backup do script."
              [ ! -f "$INSTALADOR" ] || cp -p "$INSTALADOR" "$INSTALADOR.bak_$STAMP" || fail "Falha no backup do instalador."
              chmod +x "$TMP/PortLansTyranoScript.sh" "$TMP/instalar.sh"
              mv -f "$TMP/PortLansTyranoScript.sh" "$SCRIPT" || fail "Falha ao atualizar o script."
              if ! mv -f "$TMP/instalar.sh" "$INSTALADOR"; then
                [ ! -f "$SCRIPT.bak_$STAMP" ] || mv -f "$SCRIPT.bak_$STAMP" "$SCRIPT"
                fail "Falha ao atualizar o instalador. Script restaurado."
              fi
              echo "Atualizado para $REMOTO. Backups: .bak_$STAMP"
              exec env PORTLANS_PULOU_AUTOUPDATE=1 bash "$INSTALADOR" "$@"
              ;;
            *) echo "Atualizacao cancelada. Arquivos locais preservados." ;;
          esac
        fi
      else
        echo "Aviso: validacao basica falhou. Arquivos locais preservados."
      fi
    else
      echo "Aviso: nao foi possivel consultar o GitHub. Continuando com os arquivos locais."
    fi
    trap - EXIT
    rm -rf "$TMP"
  else
    echo "Aviso: curl ausente; pulando verificacao de atualizacao."
  fi
fi

[ -f "$SCRIPT" ] || fail "PortLansTyranoScript.sh nao esta na mesma pasta do instalador ($AQUI)."
validar_script "$SCRIPT" "PortLansTyranoScript.sh" || fail "O script local nao passou na validacao."

if [ "${PORTLANS_MODO_TESTE:-0}" = "1" ]; then
  echo "Modo teste concluido: instalador e script validados. Nada foi instalado."
  exit 0
fi

say "2/5 Acesso ao armazenamento do celular"
if [ -w /storage/emulated/0 ] 2>/dev/null; then
  echo "ok, ja liberado."
else
  echo "O Android vai pedir permissao: toque em PERMITIR."
  termux-setup-storage
  for _ in 1 2 3 4 5 6 7 8 9 10; do
    [ -w /storage/emulated/0 ] 2>/dev/null && break
    sleep 2
  done
  [ -w /storage/emulated/0 ] 2>/dev/null || fail "Sem acesso ao armazenamento. Rode termux-setup-storage e tente novamente."
  echo "ok, liberado."
fi

say "3/5 Atualizando a lista de pacotes"
pkg update -y || echo "(aviso: nao consegui atualizar a lista; tentando instalar mesmo assim)"

say "4/5 Instalando dependencias basicas"
pkg install -y python curl ffmpeg coreutils sed grep binutils zstd xz-utils tar unzip || \
  fail "Nao consegui instalar as dependencias. Veja docs/INSTALACAO-NO-TERMUX.md."

say "5/5 Criando pastas e o comando PortLansTyranoScript"
bash "$SCRIPT" --instalar-comandos || fail "Nao consegui criar o comando e as pastas."

cat <<'FIM'

Pronto! PortLans TyranoScript 1.0 instalado.
Seus jogos, logs e correcoes ficam em /storage/emulated/0/PortLans-Tyrano
e nao sao apagados por este instalador.

Como usar:
  1) Coloque o NW.js ARM64 manualmente em:
     PortLans-Tyrano > "3 - Base NWjs e Westonpack/nwjs/"
  2) Rode: PortLansTyranoScript --montar-base
  3) Coloque seu APK/pasta em "1 - Coloque seu APK ou jogo aqui"
  4) Rode: PortLansTyranoScript "Nome do Jogo"
  5) Copie a pasta amarela e o .sh para roms/ports/ do console.

Conferir ambiente: PortLansTyranoScript --verificar
Atualizar: bash instalar.sh   (ou PORTLANS_REF=v1.0 bash instalar.sh)
FIM
