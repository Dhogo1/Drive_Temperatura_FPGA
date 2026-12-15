#!/usr/bin/env bash
# -----------------------------------------------------------------------------
# compilar.sh - compila o projeto no Quartus pela linha de comando (Linux)
#
# Uso, na raiz do repositorio:
#   ./scripts/compilar.sh            # so compila
#   ./scripts/compilar.sh --gravar   # compila e grava via USB-Blaster
#
# Requer quartus_sh no PATH, ou QUARTUS_BIN apontando para .../quartus/bin
# -----------------------------------------------------------------------------
set -euo pipefail

PROJETO="Drive_Temperatura_FPGA"
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
BIN="${QUARTUS_BIN:-}"
SH="${BIN:+$BIN/}quartus_sh"
PGM="${BIN:+$BIN/}quartus_pgm"

command -v "$SH" >/dev/null || { echo "quartus_sh nao encontrado (defina QUARTUS_BIN)"; exit 1; }

cd "$RAIZ/quartus"
echo "== Compilando $PROJETO =="
"$SH" --flow compile "$PROJETO"

echo "== Resumo =="
grep -E "Flow Status|Total logic elements|Total registers|Total pins|Device" \
    "output_files/$PROJETO.flow.rpt"

if [[ "${1:-}" == "--gravar" ]]; then
    echo "== Gravando na placa =="
    "$PGM" -m jtag -o "p;output_files/$PROJETO.sof"
fi
