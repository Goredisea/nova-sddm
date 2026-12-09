# Registro de cambios

Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/).
Las versiones siguen [SemVer](https://semver.org/lang/es/).

## [1.0.0] - 2026-12-09

Primera versión estable: completa el roadmap de 30 días (días 7–21, 23,
25–27 y 30). Quedan pendientes, por requerir cuentas/entornos externos, la
publicación en KDE Store (día 22), la prueba en VM limpia (día 24) y el
feedback de comunidad (días 28–29).

### Añadido

- **Lista de usuarios** con avatar real desde `~/.face.icon`
  (`needsFullUserModel`), nombre real, marca de cuenta actual y navegación
  completa con teclado (`ShowUserList`).
- **Avatar circular con Canvas**: el recorte funciona también en render por
  software (MultiEffect no pinta nada en VNC/offscreen).
- **Tema claro opcional** (`LightTheme`): panel claro, texto e iconos oscuros
  y `assets/background-light.*`.
- **Selector de teclado**: etiqueta con la distribución actual y menú cuando
  hay más de una (`ShowKeyboard`, API `keyboard.layouts/currentLayout`).
- **Traducciones**: inglés como idioma fuente con `qsTr` y español compilado
  (`translations/es.ts`/`es.qm`, `TranslationsDirectory` en metadata).
- **Fecha localizada** con `Qt.formatDate(..., Locale.LongFormat)` y
  capitalización manual de la primera letra.
- **RTL**: `LayoutMirroring` según `Qt.application.layoutDirection`.
- **Accesibilidad**: roles y nombres accesible, anuncio de errores con
  `Accessible.announce`, avisos de Bloq Mayús/Num también en el campo de
  usuario.
- **Seguridad de UX**: timeout de 20 s si SDDM no responde (el botón no se
  queda bloqueado en “Signing in…”).
- **Documentación**: `docs/instalacion.md`, `docs/pruebas.md`, demo GIF,
  capturas de error y tema claro, `theme.conf.example`.
- **Script** `tools/uninstall.sh`.
- **Responsive/HiDPI**: escala automática `min(width/1600, height/900)`
  acotada, fondos por pantalla vía `screenModel.geometry`.

### Cambiado

- `tools/check.sh`: valida componentes nuevos, claves de metadata/tema,
  traducciones completas y compilables, y pasa `qmllint` a todos los QML.
- CI: instala `qt6-tools` para compilar las traducciones en cada push/PR.

### Corregido

- La cabecera ahora usa `currentUser` (no solo `lastUser`) y su avatar real.
- `Escape` ya no limpia el usuario al editarlo; solo limpia el error.
- Botón Ver/Ocultar repositionado en RTL.
- Todas las claves de `theme.conf` viven en `[General]`: SDDM/QSettings solo
  expone sin prefijo las claves de esa sección; en otras secciones el QML
  recibiría `Clock/ShowClock` etc. y la configuración no tendría efecto.

## [0.1.0] - 2026-12-03 a 2026-12-08

Días 1–6 del roadmap: captura de error, reloj eficiente, Escape, foco desde
avatar, Bloq Num, animación de foco y CI con badge.
