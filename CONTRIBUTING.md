# Contribuir a Nova SDDM

¡Gracias por querer mejorar el tema! Antes de abrir un pull request:

1. Ejecuta las comprobaciones locales:

   ```bash
   bash tools/check.sh
   ```

   Deben pasar sin errores (incluye `qmllint` y la compilación de
   traducciones).

2. Mantén el estilo del código existente:
   - QML con indentación de 4 espacios.
   - Textos visibles con `qsTr(...)` y su traducción en `translations/es.ts`.
   - Sin rutas personales ni dependencias de imágenes con copyright.

3. Si cambias la configuración, actualiza a la vez `theme.conf`,
   `theme.conf.example` y la tabla del `README.md`.

4. Si añades una función visible, súmala al `CHANGELOG.md` y, si aplica,
   marca la tarea correspondiente en `ROADMAP.md`.

5. Explica en el PR qué cambia y cómo lo probaste (resolución, tema claro,
   teclado, etc.).
