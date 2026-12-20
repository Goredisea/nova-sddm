#!/usr/bin/env bash
# Lanza el greeter en modo prueba con el tema actual.
# Uso: bash tools/preview.sh [ruta-al-tema] [args extra de sddm-greeter-qt6]

set -euo pipefail

THEME_DIR="${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
shift || true

if command -v sddm-greeter-qt6 >/dev/null 2>&1; then
  GREETER=sddm-greeter-qt6
elif command -v sddm-greeter >/dev/null 2>&1; then
  GREETER=sddm-greeter
else
  echo "No se encontró sddm-greeter-qt6 ni sddm-greeter en PATH." >&2
  exit 1
fi

exec "$GREETER" --test-mode --theme "$THEME_DIR" "$@"
