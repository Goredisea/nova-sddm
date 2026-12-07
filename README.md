# Nova SDDM

![SDDM](https://img.shields.io/badge/SDDM-0.21%2B-6f42c1)
![Qt 6](https://img.shields.io/badge/Qt-6-41cd52)
![Plasma](https://img.shields.io/badge/KDE_Plasma-6-1d99f3)
![Licencia](https://img.shields.io/badge/licencia-MIT-ff5fa2)
[![QML](https://github.com/Goredisea/nova-sddm/actions/workflows/qml.yml/badge.svg)](https://github.com/Goredisea/nova-sddm/actions/workflows/qml.yml)

Tema de inicio de sesión para **SDDM** con estética de cantante virtual: violeta
profundo, rosa neón, un lucero con órbita y un formulario limpio que no parece
sacado de 2012.

![Nova SDDM](preview.png)

<details>
<summary>Ver estado de error</summary>

![Error de inicio de sesión](docs/error-state.png)

</details>

## ✨ Qué trae

- Reloj grande con fecha, en 24 h o 12 h; solo se repinta al cambiar el minuto.
- Tarjeta de login con avatar generado a partir de la inicial del usuario. Haz
  clic en el avatar para volver al campo de usuario.
- Campo de contraseña con botón **Ver / Ocultar** y **Escape** para limpiarlo.
- Aviso cuando **Bloq Mayús** o **Bloq Num** están activados.
- Selector de sesión (Plasma Wayland, X11, etc.).
- Botones de suspender, hibernar, reiniciar y apagar, respetando lo que permita SDDM.
- Animación de sacudida y mensaje cuando fallas la contraseña.
- Fondo original (`assets/background.svg` + `.png`) generado por script, sin
  imágenes con copyright de terceros.
- Colores configurables sin tocar QML.

## 📦 Instalación

```bash
git clone https://github.com/Goredisea/nova-sddm.git
sudo cp -r nova-sddm /usr/share/sddm/themes/
```

Edita `/etc/sddm.conf` (o crea `/etc/sddm.conf.d/nova.conf`):

```ini
[Theme]
Current=nova
```

Cierra sesión y vuelve a entrar para verlo.

### Probar sin reiniciar

```bash
sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/nova
```

En equipos lentos el primer render puede tardar unos segundos: es normal.

## ⚙️ Configuración

Todo se ajusta en `theme.conf`:

| Clave | Por defecto | Para qué |
| --- | --- | --- |
| `Background` | `assets/background.png` | Imagen de fondo (relativa o absoluta). |
| `DimBackgroundImage` | `0.35` | Oscurece el fondo para que se lea el formulario. |
| `ScaleImageCropped` | `true` | Recorta para llenar la pantalla o ajusta la imagen completa. |
| `ShowClock` | `true` | Muestra u oculta el reloj. |
| `Clock24h` | `true` | Formato de 24 h o 12 h. |
| `ShowPowerButtons` | `true` | Muestra u oculta los botones de energía. |
| `AccentColor` | `#ff5fa2` | Color principal (botón, foco, avatar). |
| `AccentColorAlt` | `#7c5cff` | Segundo color del degradado. |
| `TextColor` | `#f5f3ff` | Texto principal. |
| `MutedColor` | `#b9b2d6` | Texto secundario. |

¿Quieres tu propio fondo? Cambia `Background` por la ruta de tu imagen y listo.

## 🎨 Regenerar el fondo

El fondo es arte original generado con un script (SVG + `rsvg-convert`):

```bash
sudo pacman -S librsvg   # solo la primera vez
python3 tools/gen-background.py
```

Puedes cambiar los colores en `tools/gen-background.py` y volver a generarlo.

## 🧪 Comprobaciones

```bash
bash tools/check.sh
```

Verifica que estén todos los archivos, las claves de `metadata.desktop`, que no
haya rutas personales y que los QML pasen `qmllint`. La misma comprobación corre
en GitHub Actions en cada push.

## 🗑️ Desinstalar

```bash
sudo rm -rf /usr/share/sddm/themes/nova
```

Y borra la línea `Current=nova` de la configuración de SDDM.

## ⚠️ Compatibilidad

- **SDDM 0.21 o superior** con **Qt 6** (lo que usa Arch actualmente).
- Probado en **Plasma 6.8.3**.
- Si tu SDDM es antiguo y usa Qt 5, este tema no cargará: actualiza SDDM.
- Aún no incluye teclado virtual ni lista de usuarios con avatares; están en el
  [roadmap](ROADMAP.md).

## 🗺️ Roadmap

Las tareas diarias viven en [ROADMAP.md](ROADMAP.md). La idea es una mejora
pequeña por día, con commits de verdad.

## 📄 Licencia

MIT. Haz lo que quieras con el tema, pero conserva el aviso de copyright.
