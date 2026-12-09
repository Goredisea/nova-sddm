#!/usr/bin/env bash
# Desinstala Nova SDDM.
# Uso: sudo bash tools/uninstall.sh [--yes-user-dir]
# Sin flags borra solo /usr/share/sddm/themes/nova. No toca tu ~/.face.icon
# ni tu configuración de SDDM: si Current=nova sigue activo, SDDM caerá al
# tema por defecto de tu distro tras desinstalar; cambia Current antes si
# quieres elegir otro tema.

set -euo pipefail

THEME_DIR="/usr/share/sddm/themes/nova"

if [[ ! -d "$THEME_DIR" ]]; then
  echo "Nova no está instalado en $THEME_DIR (nada que hacer)."
  exit 0
fi

echo "Esto borrará $THEME_DIR"
read -r -p "¿Continuar? [s/N] " respuesta
case "$respuesta" in
  s|S|sí|si|y|Y) ;;
  *) echo "Cancelado."; exit 0 ;;
esac

rm -rf "$THEME_DIR"
echo "Nova desinstalado."
echo "Si /etc/sddm.conf.d/* sigue con Current=nova, elige otro tema o borra esa línea."
