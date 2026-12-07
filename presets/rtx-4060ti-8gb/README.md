# Preset RTX 4060 Ti 8GB (1080p + Maxima Calidad / Fluidez) para LarpCity v1.2.4

Configuracion lista para copiar encima del paquete oficial **LarpCity v1.2.4 - Windows NVIDIA (FULL)**, optimizada para tarjetas **NVIDIA RTX 4060 Ti 8GB** (y otras RTX 40 de 8 GB de VRAM) en monitores **1920x1080 (hasta 144 Hz+)**, con **32 GB de RAM**, **SSD** y **mando Xbox / XInput** (GameSir, Xbox, etc.).

> **Aviso importante:** Este preset **no contiene archivos del juego ni binarios o DLLs propietarios** (ni `larp.exe`, ni NVIDIA DLSS, ni AMD FSR, ni Agility SDK). Se aplica sobre la descarga oficial `larp-v1.2.4-windows-nvidia-FULL.zip` (o equivalente v1.2.4+) de [larpcity/larp/releases](https://github.com/larpcity/larp/releases).

---

## Que incluye este paquete

| Archivo | Funcion |
|---|---|
| `series-x-1080p.cmd` | Lanzador principal: ejecuta el perfil **Series X** (maxima calidad y Ray Tracing) forzado a salida nativa **1080p** con parche automatico de UI y un `stream_budget` seguro de **2200 MB** para no saturar 8 GB de VRAM. |
| `bin/launch.ps1` | Script lanzador adaptado con las optimizaciones de memoria, DirectStorage, compilacion en vivo, audio y pantalla completa sin bordes. |
| `options.ini` | Mantiene `frame_rate = 60` y `stream_budget = default` (compatible con el actualizador oficial `update-from-old-folder.ps1`). |
| `data/7952987A/settings.ini` | Perfil grafico inicial editable en vivo desde el menu **`F10`** (DLSS Quality + DLSS Frame Generation 2x + Reflex Boost + texturas al maximo). |
| `setup-rtx4060ti-RunAsAdmin.bat` | Asistente unico (Ejecutar como administrador) para configurar NVIDIA Shader Heap (`1024 MiB`), exclusion de Windows Defender en `cache\pipelines` y Pagefile administrado por el sistema. |

---

## Optimizaciones incluidas y por que

### 1. Launcher y entorno (`bin/launch.ps1` + `series-x-1080p.cmd`)
- **Series X a 1080p (`-Resolution 1080p -DefaultStreamBudget 2200`):** evita renderizar y reservar targets en 4K (inutiles en un monitor 1080p) mientras conserva el nivel visual de Series X dentro de 8 GB de VRAM.
- **`LARP_DISPLAY_MODE = 'borderless'`:** abre directamente en pantalla completa sin bordes para aprovechar frecuencias altas (144 Hz) y DLSS Frame Generation.
- **`LARP_CONTROLS = 'pad'` y `LARP_PROMPTS = 'xbox'`:** pensado para mandos Xbox / GameSir en modo XInput con iconos A/B/X/Y.
  - *¿Jugas con teclado y mouse?* Cambia `LARP_CONTROLS = 'pad'` por `LARP_CONTROLS = 'auto'` (o `'mnk'`) en `bin/launch.ps1`.
- **`LARP_DSTORAGE_CACHE_GB = '16'`:** limita la cache descomprimida de DirectStorage a 16 GB (el valor por defecto es 256 GB y puede llenar discos SSD de 480–500 GB).
- **`LARP_DSTORAGE_STAGING_MB = '64'`:** duplica el buffer de staging (de 32 a 64 MiB) aprovechando 32 GB de RAM para suavizar el streaming desde SSD.
- **`LARP_PIPELINE_WAIT_MS = '8'` y `LARP_KEEP_WORLD_LOAD = '1'`:** reduce tirones por compilacion de pipelines al entrar al mundo y al conducir rapido por zonas nuevas.
- **`LARP_AUDIO_LOCK = '1'`:** fija los buffers XMA en memoria para evitar cortes o chasquidos de audio en sesiones largas.
- **`LARP_KEPT_MIPS_MB = '256'`:** acota la retencion de mipmaps no usados para dejar margen libre en tarjetas de 8 GB VRAM.
- **`LARP_DESCRIPTOR_STRIPES = '1'`:** reduce contencion en tablas de descriptores en CPUs de 6 nucleos.

### 2. Perfil grafico en vivo (`data/7952987A/settings.ini`)
Todas estas opciones pueden modificarse en tiempo real dentro del juego con **`F10`**:
- `language = es`: interfaz `F9` / `F10` en espanol.
- `upscaler = dlss` + `upscaler_mode = quality` + `upscaler_sharpening = 0.2`: usa **DLSS 4 (Preset M)** en modo **Quality** (66.7% interno -> 1080p), logrando una nitidez muy superior al modo *Performance* por defecto. *(Podes probar `ultra quality` en `F10` usando `series-x-1080p.cmd`, pero **nunca uses `upscaler_mode = native` con `series-s.cmd`** porque provoca el crash `+0x2219650`).*
- `frame_generation = 2x` + `frame_generator = dlss`: duplica la fluidez mediante **DLSS-G nativo de RTX 40** con exclusion de HUD (`LARP_FG_HUDLESS=1` por defecto).
- `reflex = boost`: baja latencia de entrada y mantiene frecuencias estables en la RTX 4060 Ti.
- `texture_detail = full` y `motion_blur = off`.

---

## Instalacion paso a paso

1. Descarga y extrae el paquete oficial **`larp-v1.2.4-windows-FULL.zip`** (Windows NVIDIA) desde [larpcity/larp/releases](https://github.com/larpcity/larp/releases) en una carpeta aparte (por ejemplo `C:\Juegos\Larp`, nunca dentro de la carpeta del juego).
2. Copia el contenido de `presets/rtx-4060ti-8gb/` dentro de la raiz de tu carpeta `Larp\` (sobrescribiendo `options.ini` y `bin\launch.ps1`, y agregando `series-x-1080p.cmd`, `setup-rtx4060ti-RunAsAdmin.bat` y `data\7952987A\settings.ini`).
3. Ejecuta **`configure.cmd`** y selecciona la carpeta donde esta `game_scarlett_master.exe` (junto a los `.rpf` y `data\ttdb\graphics\ttdb_graphics.ttpf`).
4. Haz clic derecho en **`setup-rtx4060ti-RunAsAdmin.bat`** -> **Ejecutar como administrador**:
   - Sube el Shader Heap de NVIDIA para `larp.exe` a **`1024 MiB`** (ideal para 8–10 GB VRAM; evita el crash `0x887A0005`).
   - Excluye `cache\pipelines` de Windows Defender para acelerar la primera compilacion de shaders.
   - Permite activar el **Pagefile administrado por el sistema** (recomendado para evitar crashes `-1073740791` / `WaterTarget`; si lo cambias, reinicia Windows antes de jugar).
5. **Si tu procesador tiene grafica integrada (ej. Ryzen 7000/9000 o Intel no-F):** ve a *Configuracion de Windows -> Sistema -> Pantalla -> Graficos*, agrega `Larp\bin\larp.exe` y seleccionalo en **Alto rendimiento (RTX 4060 Ti)**.
6. Cierra **Steam** (evita conflictos de Steam Input con mandos Xbox) y apps que consuman mucha VRAM en segundo plano (navegadores con muchas pestanas, Wallpaper Engine, overlays).
7. Inicia con **`series-x-1080p.cmd`**.
   - El primer inicio compila todos los shaders (barra de progreso arriba; **no lo cierres**). Al llegar al 100%, en la pantalla gris presiona **A / Start / Enter**.

---

## Ajustes rapidos en juego (`F9` y `F10`)

- Presiona **`F9`** para ver el panel de rendimiento y la fila de **VRAM**:
  - Si la VRAM se acerca al 95–100% o aparece inestabilidad tras varios minutos de conduccion: abre **`F10`** y baja **Detalle de texturas** a `1 level down` (o `upscaler_mode` a `balanced`), o baja `stream_budget` a `2000` en `options.ini`.
  - Si aun con esos ajustes la placa de 8 GB va justa en una zona pesada, inicia con **`series-s.cmd`** (reserva menos memoria base manteniendo todas las optimizaciones de `launch.ps1` y `settings.ini`).
- **Si ves bloques cuadrados en sombras del sol (problema conocido de v1.2.4 en NVIDIA):** abre `data\7952987A\settings.ini` y quita el `;` de las 3 lineas comentadas bajo `[untested]` (`directional_screen_space_shadow_quality = 0`, `rt_directional_shadows = low`, `shadow_soft_shadows = low`).
