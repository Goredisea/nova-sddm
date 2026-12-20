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
check_file theme.conf.example
check_file metadata.desktop
check_file preview.png
check_file docs/error-state.png
check_file docs/instalacion.md
check_file docs/pruebas.md
check_file docs/demo.gif
check_file README.md
check_file ROADMAP.md
check_file CHANGELOG.md
check_file assets/background.png
check_file assets/background-light.png
check_file assets/icons/power.svg
check_file assets/icons/reboot.svg
check_file assets/icons/sleep.svg
check_file assets/icons/hibernate.svg
check_file assets/icons/power-dark.svg
check_file assets/icons/user.svg
check_file components/Clock.qml
check_file components/LoginCard.qml
check_file components/PowerBar.qml
check_file components/SessionPicker.qml
check_file components/KeyboardPicker.qml
check_file components/Avatar.qml
check_file components/GhostButton.qml
check_file components/IconButton.qml
check_file tools/uninstall.sh
check_file tools/preview.sh
check_file CONTRIBUTING.md
check_file .editorconfig
check_file .gitattributes
check_file translations/es.ts
check_file translations/es.qm

for clave in Name MainScript ConfigFile Screenshot Theme-API QtVersion TranslationsDirectory Version; do
  if grep -q "^${clave}=" metadata.desktop; then
    echo "ok   metadata: $clave"
  else
    echo "FALTA metadata: $clave"
    fallos=$((fallos + 1))
  fi
done

for clave in Background DimBackgroundImage ScaleImageCropped needsFullUserModel LightTheme ShowClock Clock24h ShowPowerButtons ShowUserList ShowKeyboard AccentColor AccentColorAlt; do
  if grep -qE "^#?[[:space:]]*${clave}=" theme.conf; then
    echo "ok   theme.conf: $clave"
  else
    echo "FALTA theme.conf: $clave"
    fallos=$((fallos + 1))
  fi
done

# El tema no debe depender de rutas personales.
if grep -rn "/home/ziima" --include="*.qml" . >/dev/null 2>&1; then
  echo "AVISO hay rutas /home/ziima en QML"
  fallos=$((fallos + 1))
fi

# Las traducciones deben estar completas y compiladas.
if grep -q 'type="unfinished"' translations/es.ts; then
  echo "FALLO hay traducciones sin terminar en translations/es.ts"
  fallos=$((fallos + 1))
fi

LRELEASE=""
if command -v lrelease6 >/dev/null 2>&1; then
  LRELEASE=lrelease6
elif command -v lrelease >/dev/null 2>&1; then
  LRELEASE=lrelease
fi

if [[ -n "$LRELEASE" ]]; then
  if "$LRELEASE" translations/es.ts -qm /tmp/nova-es-check.qm >/tmp/nova-lrelease.log 2>&1; then
    if grep -qE "and [1-9][0-9]* unfinished" /tmp/nova-lrelease.log; then
      echo "FALLO lrelease: traducciones sin terminar"
      fallos=$((fallos + 1))
    else
      echo "ok   lrelease translations/es.ts"
    fi
  else
    echo "FALLO lrelease translations/es.ts"
    fallos=$((fallos + 1))
  fi
else
  echo "aviso: lrelease no instalado (pacman -S qt6-tools)"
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
    if "$QML_LINT" "$archivo" >/tmp/nova-qmllint.log 2>&1; then
      echo "ok   qmllint ${archivo#./}"
    else
      echo "FALLO qmllint ${archivo#./}"
      cat /tmp/nova-qmllint.log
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
