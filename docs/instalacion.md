# Instalación paso a paso

Nova SDDM necesita **SDDM 0.21 o superior con Qt 6** (lo que trae Arch y la
mayoría de distros con Plasma 6). Si tu SDDM es de Qt 5, actualiza antes: este
tema no cargará en Qt 5.

## 1. Copia el tema

```bash
git clone https://github.com/Goredisea/nova-sddm.git
sudo cp -r nova-sddm /usr/share/sddm/themes/nova
```

> El directorio debe llamarse `nova` (así lo referencia `metadata.desktop`).
> Si copias como `/usr/share/sddm/themes/nova-sddm`, ajusta el nombre en el
> paso siguiente.

## 2. Activa el tema

Crea `/etc/sddm.conf.d/nova.conf`:

```ini
[Theme]
Current=nova
```

Comprueba que no haya otro fichero en `/etc/sddm.conf.d/` con un `Current=`
distinto que gane por orden alfabético posterior. Si existe, edita ese o
renombralo.

## 3. Prueba sin cerrar sesión

```bash
bash tools/preview.sh /usr/share/sddm/themes/nova
# o directamente:
sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/nova
```

Se abrirá una ventana con el greeter. En equipos lentos el primer render
puede tardar unos segundos. En modo de prueba el login siempre falla: es el
comportamiento de SDDM, no un error del tema. Sirve para ver el aspecto y
probar teclado, lista de usuarios y selector de sesión.

## 4. Configura (opcional)

Edita `/usr/share/sddm/themes/nova/theme.conf`. Copia primero
`theme.conf.example` si quieres ver todos los valores posibles comentados:

| Clave | Por defecto | Para qué |
| --- | --- | --- |
| `Background` | `assets/background.png` | Imagen de fondo (relativa o absoluta). Vacía = fondo según `LightTheme`. |
| `DimBackgroundImage` | `0.35` (oscuro) / `0.18` (claro) | Oscurece el fondo para que se lea el formulario. |
| `ScaleImageCropped` | `true` | Recorta para llenar la pantalla o ajusta la imagen completa. |
| `LightTheme` | `false` | Tema claro: panel claro, texto oscuro e iconos oscuros. |
| `ShowClock` / `Clock24h` | `true` / `true` | Reloj visible y formato 24 h o 12 h. |
| `ShowPowerButtons` | `true` | Botones de suspender/hibernar/reiniciar/apagar. |
| `ShowUserList` | `true` | Botón para elegir entre cuentas del sistema. |
| `ShowKeyboard` | `true` | Indicador/selector de distribución de teclado (si SDDM la expone). |
| `AccentColor` / `AccentColorAlt` | `#ff5fa2` / `#7c5cff` | Degradado principal. |
| `TextColor`, `MutedColor`, `WarningColor`, `ErrorColor` | automáticos | Descomenta en `theme.conf` solo para forzar otros colores. |

## 5. Avatares reales

Si cada usuario tiene foto en `~/.face.icon` (o en `/usr/share/sddm/faces/`),
Nova la muestra recortada en círculo en la cabecera y en la lista de
usuarios. Sin foto, muestra la inicial sobre el degradado. Ten en cuenta:

- SDDM solo entrega avatares si `EnableAvatars=true` en tu config de SDDM y
  el número de usuarios no supera `DisableAvatarsThreshold`.
- `needsFullUserModel="true"` (ya incluido) sirve la lista completa de
  cuentas; sin esa clave solo vendría el último usuario.

## 6. Reinicia y entra

Cierra sesión y vuelve a entrar en SDDM. Si algo falla, SDDM cae al tema por
defecto de tu distro: `sudo sddm-greeter-qt6 --test-mode --theme
/usr/share/sddm/themes/nova` reproduce el fallo en ventana para depurar.

## Desinstalar

```bash
sudo bash tools/uninstall.sh
# o manualmente:
sudo rm -rf /usr/share/sddm/themes/nova
```

Y borra `Current=nova` de `/etc/sddm.conf.d/nova.conf` (o elige otro tema).

## Problemas frecuentes

- **Pantalla negra / tema por defecto**: tu SDDM es de Qt 5. Actualiza SDDM.
- **Sin lista de usuarios**: `ShowUserList=false`, o solo hay una cuenta
  visible para SDDM. Revisa `needsFullUserModel` y `MinimumUid` en la config
  de SDDM.
- **Sin avatares**: revisa `EnableAvatars` y el umbral en la config de SDDM, y
  que la imagen exista y sea legible por el usuario `sddm`.
- **Texto cortado**: prueba la ventana de prueba a tu resolución real; el tema
  escala solo, pero un fondo propio muy oscuro puede pedir más
  `DimBackgroundImage`.
