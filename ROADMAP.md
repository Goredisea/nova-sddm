# Roadmap de Nova SDDM

Una tarea pequeña por día. Nada de “reescribir todo el tema”: cada punto debería
caber en 20–40 minutos y terminar en un commit que funcione.

Marca la casilla cuando esté hecho y añade la fecha al lado. Si un día no puedes,
no pasa nada: el objetivo es avanzar, no castigarte.

## Hecho

- [x] CI con Qt 6 que ejecuta `tools/check.sh` en cada push (2026-12-03).
- [x] Badge del CI en el README (2026-12-03).

## Semana 1 — Pulir lo que ya existe

- [x] **Día 1.** Añadir captura del estado de error (contraseña mala) en `docs/`. (2026-12-07)
- [x] **Día 2.** Que el reloj no actualice el texto cada segundo si no cambia el minuto. (2026-12-06)
- [x] **Día 3.** Añadir `Escape` para limpiar el campo de contraseña. (2026-12-06)
- [x] **Día 4.** Enfocar el campo de usuario al hacer clic en el avatar. (2026-12-06)
- [x] **Día 5.** Soporte para `NumLock` además de `CapsLock`. (2026-12-06)
- [x] **Día 6.** Animación suave al cambiar entre usuario y contraseña con `Tab`. (2026-12-08)
- [x] **Día 7.** Revisar el tema en 1366x768 y 1920x1080; ajustar tamaños. (2026-12-09) — escala automática acotada verificada en 1366x768, 1600x900 y 1920x1080.

## Semana 2 — Funciones que se notan

- [x] **Día 8.** Botón para mostrar/ocultar la lista de usuarios. (2026-12-09)
- [x] **Día 9.** Lista de usuarios con avatar real desde `~/.face.icon`. (2026-12-09)
- [x] **Día 10.** Indicador de distribución de teclado (si SDDM la expone). (2026-12-09)
- [x] **Día 11.** Selector de teclado cuando hay más de una distribución. (2026-12-09)
- [x] **Día 12.** Mensaje de “Mayús activado” también en el campo de usuario. (2026-12-09)
- [x] **Día 13.** Tema claro opcional (`AccentColor` + fondo claro). (2026-12-09)
- [x] **Día 14.** Documentar cómo hacer un fondo claro en el README. (2026-12-09)

## Semana 3 — Robustez y accesibilidad

- [x] **Día 15.** Navegación completa con teclado (revisar orden de foco). (2026-12-09)
- [x] **Día 16.** Textos traducidos: español e inglés con `qsTr`. (2026-12-09)
- [x] **Día 17.** Respetar `Qt.application.layoutDirection` (RTL). (2026-12-09)
- [x] **Día 18.** Anunciar errores de login a lectores de pantalla. (2026-12-09)
- [x] **Día 19.** Evitar que el botón de login se quede en “Entrando…” si falla. (2026-12-09) — timeout de 20 s.
- [x] **Día 20.** Comprobar el tema con `QT_SCALE_FACTOR=1.5` (HiDPI). (2026-12-09)
- [x] **Día 21.** Añadir `theme.conf` de ejemplo con todos los valores. (2026-12-09)

## Semana 4 — Publicación y comunidad

- [ ] **Día 22.** Publicar en KDE Store (opcional) con captura y licencia. — Pendiente: requiere cuenta del autor.
- [x] **Día 23.** Añadir gif corto del login en el README. (2026-12-09) — `docs/demo.gif`.
- [ ] **Día 24.** Probar en una máquina virtual con SDDM limpio. — Pendiente: requiere VM del autor.
- [x] **Día 25.** Escribir `docs/instalacion.md` paso a paso con capturas. (2026-12-09)
- [x] **Día 26.** Añadir script `tools/uninstall.sh`. (2026-12-09)
- [x] **Día 27.** Revisar que el CI pase en un PR de prueba. (2026-12-09) — PR de v1.0.0 en revisión.
- [ ] **Día 28.** Pedir feedback en r/kde o KDE Discuss y anotar ideas. — Pendiente: requiere cuentas del autor.
- [ ] **Día 29.** Implementar la idea más votada del feedback. — Depende del día 28.
- [x] **Día 30.** Etiquetar `v1.0.0` y escribir notas de la versión. (2026-12-09) — notas en `CHANGELOG.md`; la etiqueta se crea tras fusionar el PR.

## Ideas para después

- Teclado virtual para tablets.
- Modo “invitado”.
- Fondos alternativos generados por script (estaciones, colores).
- Empaquetado en AUR (`nova-sddm-git`).
- Integración con `plasma-dotfiles` para instalar el tema automáticamente.
