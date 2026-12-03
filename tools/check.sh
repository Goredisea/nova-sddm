#!/usr/bin/env bash
# Comprobaciones rápidas del tema Nova SDDM.
# Uso: tools/check.sh

set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

fallos=0

check_file() {
  if [[ -f "$1" ]]; then
    echo "ok   $1"
  else
    echo "FALTA $1"
    fallos=$((fallos + 1))
  fi
}

check_file Main.qml
check_file theme.conf
check_file metadata.desktop
check_file preview.png
check_file assets/background.png
check_file assets/icons/power.svg
check_file assets/icons/reboot.svg
check_file assets/icons/sleep.svg
check_file assets/icons/hibernate.svg
check_file components/Clock.qml
check_file components/LoginCard.qml
check_file components/PowerBar.qml
check_file components/SessionPicker.qml
check_file components/IconButton.qml

for clave in Name MainScript ConfigFile Theme-API QtVersion; do
  if grep -q "^${clave}=" metadata.desktop; then
    echo "ok   metadata: $clave"
  else
    echo "FALTA metadata: $clave"
    fallos=$((fallos + 1))
  fi
done

# El tema no debe depender de rutas personales.
if grep -rn "/home/ziima" --include="*.qml" . >/dev/null 2>&1; then
  echo "AVISO hay rutas /home/ziima en QML"
  fallos=$((fallos + 1))
fi

QML_LINT=""
if command -v qmllint6 >/dev/null 2>&1; then
  QML_LINT=qmllint6
elif [[ -x /usr/lib/qt6/bin/qmllint ]]; then
  QML_LINT=/usr/lib/qt6/bin/qmllint
elif command -v qmllint >/dev/null 2>&1; then
  QML_LINT=qmllint
fi

if [[ -n "$QML_LINT" ]]; then
  while IFS= read -r -d '' archivo; do
    if "$QML_LINT" "$archivo"; then
      echo "ok   qmllint ${archivo#./}"
    else
      echo "FALLO qmllint ${archivo#./}"
      fallos=$((fallos + 1))
    fi
  done < <(find . -name '*.qml' -not -path './.git/*' -print0)
else
  echo "aviso: qmllint no instalado (pacman -S qt6-declarative)"
fi

if [[ $fallos -gt 0 ]]; then
  echo
  echo "$fallos problema(s) encontrados"
  exit 1
fi

echo
echo "Todo en orden."
