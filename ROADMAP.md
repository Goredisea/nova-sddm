# Roadmap de Nova SDDM

Una tarea pequeña por día. Nada de “reescribir todo el tema”: cada punto debería
caber en 20–40 minutos y terminar en un commit que funcione.

Marca la casilla cuando esté hecho y añade la fecha al lado. Si un día no puedes,
no pasa nada: el objetivo es avanzar, no castigarte.

## Pendiente inmediato

- [ ] Autorizar el scope `workflow` de `gh` y subir el CI que ya está preparado
      en `.github/workflows/qml.yml`:

      ```bash
      gh auth refresh -s workflow
      git add .github
      git commit -m "CI: comprobar el tema en cada push"
      git push
      ```

      Ese workflow instala Qt 6 en un contenedor Arch y ejecuta `tools/check.sh`.

## Semana 1 — Pulir lo que ya existe

- [ ] **Día 1.** Añadir captura del estado de error (contraseña mala) en `docs/`.
- [ ] **Día 2.** Que el reloj no actualice el texto cada segundo si no cambia el minuto.
- [ ] **Día 3.** Añadir `Escape` para limpiar el campo de contraseña.
- [ ] **Día 4.** Enfocar el campo de usuario al hacer clic en el avatar.
- [ ] **Día 5.** Soporte para `NumLock` además de `CapsLock`.
- [ ] **Día 6.** Animación suave al cambiar entre usuario y contraseña con `Tab`.
- [ ] **Día 7.** Revisar el tema en 1366x768 y 1920x1080; ajustar tamaños.

## Semana 2 — Funciones que se notan

- [ ] **Día 8.** Botón para mostrar/ocultar la lista de usuarios.
- [ ] **Día 9.** Lista de usuarios con avatar real desde `~/.face.icon`.
- [ ] **Día 10.** Indicador de distribución de teclado (si SDDM la expone).
- [ ] **Día 11.** Selector de teclado cuando hay más de una distribución.
- [ ] **Día 12.** Mensaje de “Mayús activado” también en el campo de usuario.
- [ ] **Día 13.** Tema claro opcional (`AccentColor` + fondo claro).
- [ ] **Día 14.** Documentar cómo hacer un fondo claro en el README.

## Semana 3 — Robustez y accesibilidad

- [ ] **Día 15.** Navegación completa con teclado (revisar orden de foco).
- [ ] **Día 16.** Textos traducidos: español e inglés con `qsTr`.
- [ ] **Día 17.** Respetar `Qt.application.layoutDirection` (RTL).
- [ ] **Día 18.** Anunciar errores de login a lectores de pantalla.
- [ ] **Día 19.** Evitar que el botón de login se quede en “Entrando…” si falla.
- [ ] **Día 20.** Comprobar el tema con `QT_SCALE_FACTOR=1.5` (HiDPI).
- [ ] **Día 21.** Añadir `theme.conf` de ejemplo con todos los valores.

## Semana 4 — Publicación y comunidad

- [ ] **Día 22.** Publicar en KDE Store (opcional) con captura y licencia.
- [ ] **Día 23.** Añadir gif corto del login en el README.
- [ ] **Día 24.** Probar en una máquina virtual con SDDM limpio.
- [ ] **Día 25.** Escribir `docs/instalacion.md` paso a paso con capturas.
- [ ] **Día 26.** Añadir script `tools/uninstall.sh`.
- [ ] **Día 27.** Revisar que el CI pase en un PR de prueba.
- [ ] **Día 28.** Pedir feedback en r/kde o KDE Discuss y anotar ideas.
- [ ] **Día 29.** Implementar la idea más votada del feedback.
- [ ] **Día 30.** Etiquetar `v1.0.0` y escribir notas de la versión.

## Ideas para después

- Teclado virtual para tablets.
- Modo “invitado”.
- Fondos alternativos generados por script (estaciones, colores).
- Empaquetado en AUR (`nova-sddm-git`).
- Integración con `plasma-dotfiles` para instalar el tema automáticamente.
