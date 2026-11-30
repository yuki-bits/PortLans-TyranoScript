#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INSTALLER="$ROOT/instalar.sh"
ENGINE="$ROOT/PortLansTyranoScript.sh"

fail() {
  printf '[FALHOU] %s\n' "$*" >&2
  exit 1
}

[ -s "$INSTALLER" ] || fail "instalar.sh ausente ou vazio"
[ -s "$ENGINE" ] || fail "PortLansTyranoScript.sh ausente ou vazio"

bash -n "$INSTALLER" || fail "erro de sintaxe em instalar.sh"
bash -n "$ENGINE" || fail "erro de sintaxe em PortLansTyranoScript.sh"

grep -q '^PORTLANS_AUTO_UPDATE=1$' "$INSTALLER" || fail "marcador de atualizacao ausente no instalador"
grep -q '^PORTLANS_VERSAO="1.0"$' "$ENGINE" || fail "versao 1.0 ausente no motor"
grep -q 'PortLansTyranoScript.sh' "$INSTALLER" || fail "instalador nao referencia o motor"
grep -q -- '--instalar-comandos' "$INSTALLER" || fail "instalador nao cria o comando"
grep -qiE 'liso|mediano|travado' "$ENGINE" || fail "aviso de desempenho ausente no motor"

PORTLANS_MODO_TESTE=1 bash "$INSTALLER" >/dev/null || fail "modo teste do instalador falhou"

if command -v shellcheck >/dev/null 2>&1; then
  shellcheck -S error "$INSTALLER" "$ENGINE" || fail "ShellCheck encontrou erros"
else
  printf '[INFO] ShellCheck nao instalado; pulando analise estatica.\n'
fi

printf '[OK] Smoke tests concluidos (instalador + motor 1.0).\n'
