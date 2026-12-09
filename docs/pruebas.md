# Pruebas

Comprobaciones automáticas:

```bash
bash tools/check.sh
```

Verifica archivos obligatorios, claves de `metadata.desktop` y `theme.conf`,
que no haya traducciones sin terminar, que `translations/es.ts` compile con
`lrelease` y que todos los QML pasen `qmllint`. La misma comprobación corre en
GitHub Actions (`.github/workflows/qml.yml`) en cada push y PR.

## Matriz manual verificada para v1.0.0

Probado con `sddm-greeter-qt6 --test-mode` sobre el backend VNC de Qt
(render por software) y capturas OCR de cada estado:

| Caso | Resultado |
| --- | --- |
| 1366x768 (oscuro, es_ES) | Sin recortes; avisos de Bloq Mayús/Num al enfocar cada campo |
| 1600x900 / 1920x1080 | Escala automática, sin deformar |
| `QT_SCALE_FACTOR=1.5` | HiDPI: la UI crece sin solapar textos |
| `LightTheme=true` | Panel claro, texto e iconos oscuros, fondo claro |
| Locale `es_ES` e `en_US` | `qsTr` + `translations/es.qm`; fecha localizada |
| Locale RTL (`ar_EG`) | Fecha localizada en árabe y textos RTL; el espejado completo depende de `layoutDirection` de la app (`LayoutMirroring` en `Main.qml`) |
| Lista de usuarios (2 cuentas) | Avatares, nombre real, marca de cuenta actual, teclado navegable |
| Avatar `~/.face.icon` | Foto recortada en círculo (Canvas, también en software) |
| Sin foto | Inicial sobre degradado |
| Login fallido | Mensaje de error, sacudida, contraseña limpia y botón recuperado (en test-mode se dispara el mismo estado que emite `loginFailed` en real) |
| Bloq Mayús / Bloq Num | Avisos bajo el campo enfocado |
| `Escape` | Limpia contraseña y mensajes |
| Timeout de login (20 s) | El botón no se queda en “Iniciando sesión…” si SDDM no responde |

## Capturas

- `preview.png`: pantalla principal 1600x900.
- `docs/error-state.png`: estado de error tras contraseña incorrecta.
- `docs/demo.gif`: flujo completo (usuario → contraseña → error).
- `docs/light.png`: tema claro (`LightTheme=true`).

## Reproducción manual rápida

```bash
sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/nova
# Tamaño concreto:
QT_QPA_PLATFORM='vnc:size=1366x768' sddm-greeter-qt6 --test-mode --theme .
# Claro:
#   LightTheme="true" en theme.conf
# Español:
LANG=es_ES.UTF-8 LC_ALL=es_ES.UTF-8 sddm-greeter-qt6 --test-mode --theme .
```

## Pendiente (requiere entorno externo)

- [ ] Instalación en máquina virtual con SDDM limpio y reinicio real
      (día 24 del roadmap).
- [ ] Publicación en KDE Store (día 22).
- [ ] Feedback en r/kde o KDE Discuss (día 28) e idea más votada (día 29).

Esas tres tareas necesitan cuenta/VM del autor; no se dan por hechas sin
evidencia.
