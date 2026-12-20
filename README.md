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
<summary>Ver estado de error, tema claro y demo</summary>

![Error de inicio de sesión](docs/error-state.png)

![Tema claro](docs/light.png)

![Demo del login](docs/demo.gif)

</details>

## ✨ Qué trae

- Reloj grande con fecha localizada, en 24 h o 12 h; solo se repinta al cambiar el minuto.
- Tarjeta de login con avatar real desde `~/.face.icon` (recorte circular) o la
  inicial sobre degradado si no hay foto. Haz clic en el avatar para volver al
  campo de usuario.
- **Lista de usuarios** con fotos, nombre real y navegación con teclado.
- Campo de contraseña con botón **Ver / Ocultar** y **Escape** para limpiarlo.
- Aviso cuando **Bloq Mayús** o **Bloq Num** están activados, en ambos campos.
- Selector de sesión (Plasma Wayland, X11, etc.).
- Indicador y selector de distribución de teclado cuando SDDM la expone.
- Botones de suspender, hibernar, reiniciar y apagar, respetando lo que permita SDDM.
- Animación de sacudida y mensaje cuando fallas la contraseña. Si SDDM no
  responde, un timeout de 20 s recupera el botón.
- **Tema claro opcional** (`LightTheme=true`): panel claro, texto e iconos
  oscuros y fondo claro incluido.
- **Inglés y español** con `qsTr` (`translations/es.qm`); fechas según locale.
- Accesibilidad: roles/nombres para lectores de pantalla y anuncio de errores.
- Responsive y HiDPI: escala automática en portátiles pequeños y 4K.
- Fondo original (`assets/background.svg` + `.png`) generado por script, sin
  imágenes con copyright de terceros.
- Colores configurables sin tocar QML.

## 📦 Instalación

```bash
git clone https://github.com/Goredisea/nova-sddm.git
sudo cp -r nova-sddm /usr/share/sddm/themes/
```

Guía paso a paso con problemas frecuentes: [docs/instalacion.md](docs/instalacion.md).

Edita `/etc/sddm.conf` (o crea `/etc/sddm.conf.d/nova.conf`):

```ini
[Theme]
Current=nova
```

Cierra sesión y vuelve a entrar para verlo.

### Probar sin reiniciar

```bash
bash tools/preview.sh /usr/share/sddm/themes/nova
# o directamente:
sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/nova
```

En equipos lentos el primer render puede tardar unos segundos: es normal.

## ⚙️ Configuración

Todo se ajusta en `theme.conf` (plantilla completa en `theme.conf.example`).
Todas las claves van en la sección `[General]`: SDDM solo expone sin prefijo
las claves de esa sección.

| Clave | Por defecto | Para qué |
| --- | --- | --- |
| `Background` | según `LightTheme` | Imagen de fondo (relativa o absoluta). Vacía = `assets/background.png` o `assets/background-light.png`. |
| `DimBackgroundImage` | `0.35` / `0.18` | Oscurece el fondo para que se lea el formulario (claro/oscuro). |
| `ScaleImageCropped` | `true` | Recorta para llenar la pantalla o ajusta la imagen completa. |
| `LightTheme` | `false` | Tema claro: panel, texto e iconos claros/oscuros según el caso. |
| `ShowClock` | `true` | Muestra u oculta el reloj. |
| `Clock24h` | `true` | Formato de 24 h o 12 h. |
| `ShowPowerButtons` | `true` | Muestra u oculta los botones de energía. |
| `ShowUserList` | `true` | Botón para elegir entre cuentas del sistema. |
| `ShowKeyboard` | `true` | Indicador/selector de distribución de teclado. |
| `AccentColor` | `#ff5fa2` | Color principal (botón, foco, avatar). |
| `AccentColorAlt` | `#7c5cff` | Segundo color del degradado. |
| `TextColor` / `MutedColor` | automáticos | Texto principal/secundario. Descomenta en `theme.conf` para forzarlos. |

¿Quieres tu propio fondo? Cambia `Background` por la ruta de tu imagen y listo.
Para un fondo claro, pon `LightTheme=true` y apunta `Background` a tu imagen
clara (o deja `Background` vacío para usar el claro incluido).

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
haya rutas personales, que las traducciones estén completas y que los QML pasen
`qmllint`. La misma comprobación corre en GitHub Actions en cada push y PR.
Matriz de pruebas manual (resoluciones, HiDPI, RTL, claro): [docs/pruebas.md](docs/pruebas.md).

## 🗑️ Desinstalar

```bash
sudo bash tools/uninstall.sh
# o manualmente:
sudo rm -rf /usr/share/sddm/themes/nova
```

Y borra la línea `Current=nova` de la configuración de SDDM (o elige otro tema).

## ⚠️ Compatibilidad

- **SDDM 0.21 o superior** con **Qt 6** (lo que usa Arch actualmente).
- Probado en **Plasma 6.8.3**.
- Si tu SDDM es antiguo y usa Qt 5, este tema no cargará: actualiza SDDM.
- Incluye lista de usuarios con avatares, selector de teclado, tema claro,
  traducciones es/en y soporte RTL. Sin teclado virtual (ver
  [roadmap](ROADMAP.md)).

## 🗺️ Roadmap

Las tareas diarias viven en [ROADMAP.md](ROADMAP.md). La idea es una mejora
pequeña por día, con commits de verdad.

## 📝 Registro de cambios

Ver [CHANGELOG.md](CHANGELOG.md). La versión actual es **1.0.0** (ver
`Version=1.0.0` en `metadata.desktop`).

## 📄 Licencia

MIT. Haz lo que quieras con el tema, pero conserva el aviso de copyright.
