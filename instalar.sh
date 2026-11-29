#!/bin/bash
set -e

echo "============================================================"
echo " Instalador - PortLans TyranoScript / NW.js"
echo "============================================================"

if [ -n "${PREFIX:-}" ] && [[ "$PREFIX" == *com.termux* ]]; then
  echo "[1/3] Atualizando pacotes base no Termux..."
  pkg update -y || true
  pkg install -y python ffmpeg curl coreutils sed grep binutils zstd xz-utils tar
else
  echo "[1/3] Ambiente Linux detectado (fora do Termux)."
fi

if [ -d /storage/emulated/0 ] && [ ! -w /storage/emulated/0 ]; then
  echo "[2/3] Solicitando permissao de armazenamento (toque em Permitir)..."
  termux-setup-storage || true
  sleep 2
else
  echo "[2/3] Acesso ao armazenamento verificado."
fi

echo "[3/3] Instalando comandos (portar-tyrano, correcao-tyrano, portlans-tyrano)..."
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
chmod +x "$SCRIPT_DIR/portlans-tyrano.sh"
bash "$SCRIPT_DIR/portlans-tyrano.sh" --instalar-comandos

echo ""
echo "Instalacao concluida! Rode: portlans-tyrano --verificar"

