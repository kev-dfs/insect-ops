# Insect Ops

Juego 3D por turnos en el que **insectos de 2 a 8 jugadores** se enfrentan en una **isla de cubos destructible**. Cada jugador controla de 1 a 4 insectos (Libélula, Saltamontes, Hormiga, Escarabajo, Termita, Abeja, Araña y Luciérnaga), cada uno con su habilidad, y usa un arsenal de 8 armas para sacar a los rivales del mapa o dejarlos sin vida. Gana el último jugador que conserve insectos.

- **Motor:** Godot 4.7.2 (GDScript, renderizador Forward+).
- **Plataforma:** Windows (los atajos `.bat` asumen Windows; el código en sí es multiplataforma).
- **Arte y sonido:** todo generado por código (texturas pixeladas, modelos de cubos y efectos de sonido). El proyecto no tiene archivos de imagen ni de audio.
- **Nombre:** Insect Ops (hasta la 0.1.0 se llamó "Bichos", nombre provisorio del prototipo).
- **Versión actual:** 0.11.0 beta (se ve abajo en el menú principal). Historial en [CHANGELOG.md](CHANGELOG.md).

> Este archivo es para quien va a **instalar, ejecutar o modificar** el proyecto. El reglamento completo para jugadores (tablas de daño, materiales, controles) está en [LEEME.md](LEEME.md).

---

## Índice

1. [Requisitos](#1-requisitos)
2. [Instalación paso a paso](#2-instalación-paso-a-paso)
3. [Cómo ejecutarlo](#3-cómo-ejecutarlo)
4. [Pruebas automáticas](#4-pruebas-automáticas)
5. [Cómo se juega (resumen)](#5-cómo-se-juega-resumen)
6. [Estructura del proyecto](#6-estructura-del-proyecto)
7. [Arquitectura del código](#7-arquitectura-del-código)
8. [Cambiar números y reglas](#8-cambiar-números-y-reglas)
9. [Especificaciones con OpenSpec](#9-especificaciones-con-openspec)
10. [Problemas comunes](#10-problemas-comunes)
11. [Estado y pendientes](#11-estado-y-pendientes)
12. [Versiones](#12-versiones)

---

## 1. Requisitos

| Requisito | Detalle |
|---|---|
| Sistema | Windows 10 u 11 de 64 bits |
| Godot | **4.7.2 estable** (versión estándar, no la de .NET/C#) |
| Tarjeta de video | Compatible con Vulkan (el proyecto usa Forward+) |
| Git | Solo para clonar el repositorio |
| winget | Viene con Windows 10/11 ("Instalador de aplicación" de Microsoft Store) |

No hay que instalar nada más: no hay dependencias, paquetes ni compilación.

## 2. Instalación paso a paso

**1. Clonar el repositorio**

```powershell
git clone https://github.com/kev-dfs/insect-ops
```

**2. Instalar Godot 4.7.2 con winget** (una sola vez por equipo)

```powershell
winget install --id GodotEngine.GodotEngine --version 4.7.2 --exact
```

winget deja dos ejecutables en esta carpeta, que es la que usan los `.bat`:

```
%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\
    Godot_v4.7.2-stable_win64.exe           ← con ventana (para jugar)
    Godot_v4.7.2-stable_win64_console.exe   ← muestra mensajes en la terminal (para pruebas)
```

Para comprobar que quedó bien:

```powershell
& "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64_console.exe" --version
```

Debe responder `4.7.2.stable.official...`.

> **¿Godot instalado de otra forma** (descargado de godotengine.org, Steam, otra versión)? Los `.bat` no lo van a encontrar. Edita la línea `set G=...` de cada `.bat` con la ruta a tu ejecutable, o usa los comandos de la sección 3. Se recomienda la misma versión 4.7.2: con otra puede funcionar, pero no está probado.

**3. Primera apertura (importación)**

La primera vez, Godot crea la carpeta `.godot/` (caché de importación, ignorada por git). Toma unos segundos; las siguientes aperturas son inmediatas.

## 3. Cómo ejecutarlo

### Con doble clic (lo más simple)

| Archivo | Qué hace |
|---|---|
| `JUGAR.bat` | Abre el juego en el menú principal. |
| `PROBAR.bat` | Corre todas las pruebas automáticas sin ventana (cada `pruebas/probar_*.gd`; demora unos minutos). |
| `JUGAR_RED.bat` | Prueba del juego en red: abre dos ventanas, el anfitrión y un invitado conectado a él. Con `JUGAR_RED.bat anfitrion` abre solo el anfitrión; con `JUGAR_RED.bat 100.64.1.2` se une a esa dirección. |
| `VER_BOTS.bat` | Parte de inmediato una partida de 4 bots (2 insectos c/u, mapa al azar, el agua sube pronto). Para mirar y escuchar. |
| `VER_MAPA.bat` | Visor del mapa más grande (8 jugadores × 4 insectos). Herramienta de diseño, no es parte del juego. |

### Desde una terminal

Desde la carpeta del repositorio, en PowerShell:

```powershell
$G = "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64.exe"
```

```powershell
& $G --path .
```

Opciones propias del juego (van después de `--`, separadas de las de Godot):

| Opción | Efecto |
|---|---|
| *(ninguna)* | Menú principal. |
| `-- --espectar` | Partida de puros bots (lo mismo que `VER_BOTS.bat`). |
| `-- --ver-mapa` | Visor del mapa grande (lo mismo que `VER_MAPA.bat`). |
| `-- --captura=carpeta` | Juega solo con teclas y clics simulados y guarda capturas en `carpeta` (ver `scripts/recorrido.gd`). |
| `-- --captura-menu=carpeta` | Recorre el menú con clics simulados, arma una partida y guarda capturas. |
| `-- --anfitrion` | Juego en red: espera a un invitado (puerto 24680) y parte una partida de prueba con él y un bot. |
| `-- --unirse=dirección` | Juego en red: se une al anfitrión de esa dirección. |

Ejemplo: `& $G --path . -- --espectar`

### Desde el editor de Godot

Abre Godot, elige **Importar**, selecciona `project.godot` y presiona **F5**. La escena principal es `principal.tscn`.

## 4. Pruebas automáticas

Las pruebas están en `pruebas/` y corren las reglas del juego sin ventana (`--headless`). Cada archivo extiende `SceneTree`, ejecuta sus casos, imprime `RESULTADO: TODO BIEN` o `RESULTADO: N FALLAS` y termina con código de salida `0` (bien) o `1` (fallas).

| Archivo | Qué revisa |
|---|---|
| `probar_mapa.gd` | Generación de la isla, explosiones, balas, rayos, dibujo por trozos y tamaños de mapa. |
| `probar_insectos.gd` | Movimiento, caídas y habilidades de cada insecto. |
| `probar_armas.gd` | Daño, alcance y empuje de las armas básicas. |
| `probar_arsenal.gd` | Armas nuevas (granada, escopeta, mina, lanzallamas continuo, ataque aéreo con rumbo), usos por partida y ventana de armas. |
| `probar_partida.gd` | Turnos, tiempo, retirada y quién gana. |
| `probar_bot.gd` | Que el bot elija blanco, se mueva y ataque. |
| `probar_terreno.gd` | Materiales, protección, tipos de mapa, agua. |
| `probar_tnt.gd` | TNT enterrada y explosiones en cadena. |
| `probar_registro.gd` | El historial: líneas con tipo, avisos con íconos, filtros, resumen y ayuda F1. |
| `probar_bitacora.gd` | El registro de errores en archivo y la revisión de las opciones de partida. |
| `probar_insectos_nuevos.gd` | Termita, Abeja, Araña y Luciérnaga: habilidades, ataques y avisos. |
| `probar_musica.gd` | La música hecha por código y su volumen. |
| `probar_sala.gd` | La Sala: elegir en paralelo, permisos, "¡Listo!" y votación de mapa. |
| `probar_principal.gd` | Del menú a la partida (reglas, colores, insectos alternados), opciones raras, horario del agua, volumen guardado, marcador e historial. |
| `probar_tutorial.gd` | El tutorial: partida de práctica, muñecos que pasan y pasos que se marcan solos. |
| `probar_red.gd` | Juego en red: dos partidas conectadas por ENet en el mismo programa calculan exactamente lo mismo. |

Correr todas: doble clic en `PROBAR.bat`. Correr una sola:

```powershell
& "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --script res://pruebas/probar_mapa.gd
```

## 5. Cómo se juega (resumen)

1. **Menú:** *Partida rápida* (repite lo último), *Nueva partida*, *Ajustes* (volumen) y *Salir*.
2. **Nueva partida** en tres pasos: jugadores (2 a 8, Persona o Bot con nivel fácil/normal/difícil, color, 1 a 4 insectos), reglas (armas activas, TNT enterrada, vida base, segundos por turno, mapa, agua que sube) y la Sala, donde todos eligen sus insectos a la vez y se ven los equipos en "¡A la batalla!".
3. **Turno** (30 s por defecto): moverte, usar tu habilidad (Q) y hacer **un** ataque. Tras disparar tienes 3 s para esconderte.
4. **Quedar fuera:** sin vida, al agua o por caídas. Gana el último jugador con insectos.
5. **Agua que sube:** desde el minuto 10 el mar sube un bloque por minuto (configurable o desactivable).

Controles principales: **WASD** caminar · **Espacio** saltar · **Mouse** apuntar · **Tab** ventana de armas · **1–8 / rueda** arma · **clic** disparar · **F** ataque sin arma · **Q** habilidad · **M** mapa · **H** historial · **F1** ayuda · **Enter** pasar turno · **Esc** pausa.

**Mapas:** Llanura, Colinas, Valles, Ruinas, Nevado, Pueblo y Al azar. El lado del mapa crece de 48 a 112 bloques según la cantidad de insectos.

Tablas completas de insectos, armas, materiales y fuego: [LEEME.md](LEEME.md).

## 6. Estructura del proyecto

```
insect-ops/
├── project.godot          Configuración de Godot (ventana 1280×720, escena principal)
├── principal.tscn         Única escena: un nodo con scripts/principal.gd
├── JUGAR.bat · PROBAR.bat · VER_BOTS.bat · VER_MAPA.bat
├── LEEME.md               Reglamento para jugadores
├── README.md              Este archivo
├── CHANGELOG.md           Qué cambió en cada versión
├── .github/workflows/     Release automático al subir una etiqueta
├── scripts/               Todo el código del juego (GDScript)
├── pruebas/               Pruebas automáticas (sin ventana)
├── vista_mapa/            Capturas que genera el visor de mapa (ignoradas por git)
└── openspec/              Especificaciones y propuestas de cambio
    ├── config.yaml
    ├── specs/             Reglas vigentes por tema
    └── changes/           Cambios propuestos o en curso (y archive/ con los cerrados)
```

No hay escenas armadas en el editor ni recursos importados: **todo se construye por código** al arrancar (nodos, mallas, materiales, texturas, sonidos e interfaz).

## 7. Arquitectura del código

### Idea central: reglas separadas del dibujo

El código está dividido en dos capas:

- **Reglas** (`extends RefCounted`): no dibujan nada, se pueden probar sin ventana. Son las que usan las pruebas.
- **Vistas** (`extends Node3D` / `Control`): solo muestran el estado de las reglas y leen teclado/mouse.

```
                        principal.gd  (cambia entre menú y juego, lee opciones de línea de comandos)
                        /           \
                  menu.gd          juego.gd  (pantalla de partida: cámara, entrada, HUD)
                                     │
        ┌──────────── REGLAS (sin dibujo) ────────────┐   ┌──────────── VISTAS ─────────────┐
        │ config.gd    todos los números              │   │ mapa_vista.gd     bloques       │
        │ mapa.gd      cubos, materiales, TNT, agua   │──▶│ agua_vista.gd     mar y orillas │
        │ insecto.gd   movimiento, caídas, habilidad  │──▶│ insecto_vista.gd  insectos      │
        │ armas.gd     disparos y explosiones         │   │ efectos.gd        escombros     │
        │ partida.gd   turnos, tiempo, ganador        │   │ radar.gd · marcador.gd          │
        │ bot.gd       decisiones del computador      │   │ registro_vista.gd · ajustes.gd  │
        │ registro.gd  historial                      │   │ escenario.gd      cielo y sol   │
        │ camara_seguimiento.gd                       │   │ texturas.gd · estilo.gd         │
        └─────────────────────────────────────────────┘   └─────────────────────────────────┘
```

Los scripts no usan `class_name` ni *autoloads*: cada uno carga lo que necesita con `const X = preload("res://scripts/x.gd")`.

### Qué hace cada archivo de `scripts/`

| Archivo | Líneas | Responsabilidad |
|---|---:|---|
| `principal.gd` | 258 | Punto de entrada. Muestra el menú, arranca la partida con las opciones elegidas (las copia a `Config`), y atiende `--espectar`, `--ver-mapa`, `--captura*`. |
| `menu.gd` | 655 | Menú de inicio, pantallas de jugadores, reglas, la Sala y "¡A la batalla!". De fondo muestra una isla del mapa elegido. Emite `comenzar(opciones)`. |
| `juego.gd` | 1841 | El archivo más grande. Arma la escena de la partida, mueve la cámara, traduce teclado y mouse a acciones, conecta bot, armas, partida, HUD, pausa y pantalla final. Emite `salir_al_menu`. |
| `config.gd` | 199 | Todos los valores ajustables: vidas, daños, alcances, tiempos, materiales, colores. Algunos son `static var` porque el menú los cambia por partida. |
| `mapa.gd` | 717 | Mapa de cubos en arreglos de bytes (`bloques`, `golpes`, `alturas`, `mojado`). Genera las islas por estilo, rompe bloques, maneja TNT, minas, fuego y la subida del agua (relleno por caminos conectados). |
| `insecto.gd` | 333 | Un insecto: vida, posición, velocidad, choques con bloques, caídas, hielo/goma, y habilidades (vuelo, gran salto, túnel, caparazón). |
| `armas.gd` | 499 | Trayectorias, rayos, explosiones, daño reducido por los bloques intermedios y empujes. Incluye el ataque sin arma de cada insecto. |
| `partida.gd` | 178 | Máquina de estados del turno (fases cambio → apuntar → retirada…), usos de armas por jugador, resultado. |
| `bot.gd` | 749 | Rival del computador en 3 niveles: elige blanco, busca ruta, prueba tiros (bazuca, granada, aéreo) y huye del agua. |
| `registro.gd` | 153 | Historial de lo que pasa: cada línea con tipo (daño, baja, explosión…), datos y texto con colores. También el resumen por jugador. |
| `bitacora.gd` | 124 | Registro de errores en `user://logs/insect-ops.log` (extiende `Logger`), con las últimas 10 partidas. |
| `camara_seguimiento.gd` | 44 | Ubica la cámara detrás del insecto sin atravesar bloques. |
| `mapa_vista.gd` | 128 | Dibuja el mapa en trozos y solo rehace los que cambiaron. |
| `agua_vista.gd` | 145 | Mar con olas (shader) y espuma en las orillas. |
| `insecto_vista.gd` | 212 | Modelo de cubos de cada insecto, animación de patas/alas y arma en mano. |
| `efectos.gd` | 123 | Escombros, destellos, llamas, humo, números de daño y estelas. |
| `texturas.gd` | 107 | Texturas pixeladas de cada material, dibujadas por código (sano, trizado, muy trizado). |
| `sonidos.gd` | 134 | Sonidos sintetizados por código y volumen general. |
| `radar.gd` · `marcador.gd` | 110 · 86 | Radar de proximidad y marcador de vida por jugador. |
| `registro_vista.gd` | 352 | Avisos cortos con íconos y ventana del historial (H) con filtros y resumen. |
| `selector_armas.gd` · `iconos.gd` | 254 · 138 | Ventana de armas (Tab) e íconos pixelados dibujados por código. |
| `ficha_turno.gd` | 160 | Tarjeta del insecto que juega: retrato 3D, vida y habilidad. |
| `ajustes.gd` · `estilo.gd` | | Ventana de ajustes y estilo "panel táctico" común: paneles, botones, pestañas, fichas y barras por tramos. |
| `escenario.gd` | 28 | Cielo y luz del sol. |
| `recorrido.gd` | 122 | Juega solo con entradas simuladas y saca capturas (para revisión visual). |
| `vista_mapa.gd` | 198 | Visor de diseño del mapa más grande. |

### Flujo de una partida

1. `principal.gd` crea `menu.gd`. Al terminar la configuración, el menú emite `comenzar(opciones)`.
2. `principal.jugar()` copia las opciones a `Config` (insectos por jugador, vida, tiempo, armas, colores, mapa, TNT, agua) y crea `juego.gd`.
3. `juego.gd` genera el `Mapa`, ubica los `Insecto` (alternando jugadores, a 7+ bloques del agua), crea sus vistas y una `Partida`.
4. En cada cuadro: la `Partida` avanza el reloj y la fase; si juega un bot, `bot.actualizar()` devuelve la acción; si juega una persona, `juego.gd` lee la entrada. `Armas` resuelve disparos y explosiones sobre `Mapa` e `Insecto`; `Registro` anota lo ocurrido; las vistas se redibujan.
5. Al cambiar de turno: arde el fuego, se arman minas y, si toca, sube el agua.
6. Cuando queda un jugador (o ninguno), aparece la pantalla final. **R** reinicia; **Esc → menú** vuelve a `principal.mostrar_menu()`.

## 8. Cambiar números y reglas

Casi todo el balance está en **`scripts/config.gd`**, con comentarios en español: vidas (`VIDA`), daño y alcance de cada arma, balas que aguanta cada material (`BALAS_*`), cuánto daño deja pasar (`DEJA_PASAR`), TNT, hielo, goma, fuego, tiempos de turno y del agua.

Para un cambio de comportamiento (no solo de números):

1. Ubica la regla en el archivo de reglas que corresponda (tabla de la sección 7).
2. Ajusta o agrega la prueba en `pruebas/`.
3. Corre `PROBAR.bat` y luego juega una partida (`JUGAR.bat` o `VER_BOTS.bat`).
4. Actualiza `LEEME.md` si cambia algo que ve el jugador.

## 9. Especificaciones con OpenSpec

El proyecto se diseña con [OpenSpec](https://github.com/Fission-AI/OpenSpec) (flujo *spec-driven*). Todo se escribe en español de Chile y en lenguaje simple (ver `openspec/config.yaml`).

- `openspec/specs/<tema>/spec.md`: reglas vigentes (armas, cámara y radar, insectos, mapa destructible, menú, turnos, bot).
- `openspec/changes/<cambio>/`: cada cambio tiene `proposal.md` (por qué y qué), `design.md` (cómo), `tasks.md` (lista de tareas) y `specs/` (lo que agrega o modifica).
- `openspec/changes/archive/`: cambios cerrados (por ahora, `2026-12-13-version-inicial`).

Cambios abiertos: `armas-nuevas`, `materiales-nuevos`, `muerte-subita`, `partidas-grandes`, `registro-de-partida`, `terreno-y-mapas`. Todos están implementados en el código; lo que les falta es la prueba del dueño (ver sección 11) para archivarlos y pasar sus reglas a `openspec/specs/`.

## 10. Problemas comunes

| Síntoma | Causa probable y solución |
|---|---|
| Doble clic en un `.bat` y no pasa nada | Godot no está en la ruta de winget. Instálalo con el comando de la sección 2 o corrige `set G=` en el `.bat`. |
| `winget` no se reconoce | Instala o actualiza "Instalador de aplicación" desde Microsoft Store. |
| Error de Vulkan / ventana negra | Actualiza los drivers de video. Como alternativa, ejecuta con `--rendering-driver opengl3` (puede verse distinto). |
| El mouse no mueve la cámara | Haz un clic dentro de la ventana para que la tome. **Esc** la suelta. |
| `PROBAR.bat` muestra `N FALLAS` | Revisa la salida de la prueba que falló: imprime qué caso no coincidió. |
| Advertencias al abrir con otra versión de Godot | El proyecto fija 4.7.2 (`config/features` en `project.godot`). Usa esa versión. |
| Lento en OneDrive | La carpeta `.godot/` se sincroniza. Puedes excluirla de OneDrive o clonar fuera de la carpeta sincronizada. |
| El juego se cerró o hizo algo raro | Revisa el registro de errores (ver abajo) y envía el archivo. |

### Registro de errores

Cada vez que juegas, Insect Ops escribe lo que pasa en un archivo de texto:

```
%APPDATA%\Godot\app_userdata\Insect Ops\logs\insect-ops.log
```

- La forma más fácil de llegar: **Ajustes → Abrir carpeta de registros** (en el menú o en la pausa).
- Guarda las **últimas 10 partidas**: el archivo de la anterior queda como `insect-ops-<fecha>.log`.
- Cada línea tiene la hora. Arriba van la versión, el sistema y la tarjeta de video.
- Anota el historial de la partida, los avisos y los **errores**. Cada error dice qué estaba pasando: turno, insecto, fase y arma.
- Si algo falla, envía el `insect-ops.log` (o el de la fecha de esa partida) junto con lo que estabas haciendo.

Godot además deja su propio registro (`godot.log`) en la misma carpeta.

## 11. Estado y pendientes

Juego jugable con 4 insectos, 8 armas, 8 materiales, 6 tipos de mapa, bots en 3 niveles, sonido, historial y agua que sube.

**Por validar (en `openspec/changes/*/tasks.md`):** que el dueño pruebe armas, materiales, agua que sube, alcances, sonidos, historial y terreno; actualizar `LEEME.md` y jugar una partida completa del cambio `partidas-grandes`.

**Para otra versión:** cuatro insectos más (Termita, Abeja, Araña, Luciérnaga), velocidad del mouse configurable, viento, juego en línea, y arte y sonidos definitivos.

## 12. Versiones

Se usa **versionado semántico** (`MAYOR.MENOR.PARCHE`, ver [semver.org](https://semver.org/lang/es/)), adaptado a un juego:

| Parte | Cuándo sube | Ejemplos en Insect Ops |
|---|---|---|
| **MAYOR** (`1.0.0`) | Cambio grande que rompe lo anterior: partidas guardadas o juego en línea incompatibles, rehacer las reglas. `1.0.0` es la primera versión "terminada". | Lanzamiento público; juego en línea. |
| **MENOR** (`0.2.0`) | Algo nuevo que se nota al jugar. Normalmente, un cambio de `openspec/changes/` terminado. | Un insecto nuevo, un arma, un tipo de mapa, viento. |
| **PARCHE** (`0.1.1`) | Arreglos y ajustes de balance, sin contenido nuevo. | Corregir un choque con bloques; bajar el daño de la bazuca. |

Mientras la versión empiece con **0.**, el juego está en desarrollo temprano y las reglas pueden cambiar de una versión a otra. La **1.0.0** será el primer lanzamiento estable.

Para versiones de prueba antes de una entrega se puede agregar un sufijo: `0.2.0-alfa.1`, `0.2.0-beta.1`, `0.2.0-rc.1` (rc = candidata final).

### Cómo publicar una versión

1. Mientras trabajas, anota cada cambio en `CHANGELOG.md`, bajo **[Sin publicar]**.
2. Al cerrar la versión, cambia **[Sin publicar]** por el número y la fecha (deja un **[Sin publicar]** vacío arriba) y actualiza los enlaces del final.
3. Cambia `config/version` en `project.godot`. Es el único lugar del código donde está el número; el menú lo lee de ahí.
4. Corre `PROBAR.bat` y juega una partida.
5. Haz commit y marca la versión con una etiqueta de git:

```powershell
git commit -am "Versión 0.2.0"
```

```powershell
git tag -a v0.2.0 -m "Versión 0.2.0"
```

```powershell
git push origin main --follow-tags
```

Al subir la etiqueta, GitHub crea solo el **Release** de esa versión, con las notas de su sección del `CHANGELOG.md` (ver `.github/workflows/release.yml`). Quedan todos en **Releases**, en la página del repositorio.

El Release revisa dos cosas y, si alguna falla, no se crea (el error se ve en la pestaña **Actions**):

- Que `config/version` en `project.godot` sea el mismo número de la etiqueta.
- Que `CHANGELOG.md` tenga una sección `## [X.Y.Z]` con contenido.

Una etiqueta con sufijo (`v0.2.0-beta.1`) se marca como versión de prueba (*pre-release*).

**Para una etiqueta que ya existe** o para rehacer las notas después de corregir el CHANGELOG: en GitHub, **Actions → Release → Run workflow**, escribe la etiqueta (por ejemplo `v0.1.0`) y presiona **Run workflow**. Si el Release ya existe, actualiza sus notas.

### El juego para Windows (`.exe`)

Con cada Release, GitHub arma también el juego para Windows (ver `.github/workflows/exportar.yml`): un `.exe` que abre sin tener Godot instalado y se ve igual que desde Godot (modo de dibujo Forward+). Queda adjunto al Release como `InsectOps-X.Y.Z-windows.zip`.

Para probar sin sacar versión: **Actions → Exportar → Run workflow**. Al terminar, el `.exe` se descarga desde la sección **Artifacts** de esa ejecución.

Para armarlo en tu PC, Godot necesita sus "plantillas de exportación" (Editor → Manage Export Templates → Download). Después: `Proyecto → Exportar → Windows Desktop`.

### Pruebas privadas en itch.io

itch.io sirve para que tus amigos descarguen la versión de prueba, con clave, y la app de itch.io se las actualiza sola. Se configura una vez:

1. Crea tu cuenta en [itch.io](https://itch.io) y un proyecto nuevo (**Upload new project**):
   - **Kind of project:** Downloadable.
   - **Visibility & access:** Restricted, con clave. Nadie lo ve sin la clave.
   - No subas archivos a mano: los sube GitHub.
2. Fíjate en la dirección del proyecto, por ejemplo `https://tu-usuario.itch.io/insect-ops`. El nombre para GitHub es `tu-usuario/insect-ops`.
3. Crea una llave para subir: en itch.io, **Settings → API keys → Generate new API key**. Cópiala.
4. En GitHub, en el repositorio: **Settings → Secrets and variables → Actions**:
   - pestaña **Secrets** → **New repository secret**: nombre `BUTLER_API_KEY`, valor la llave del paso 3;
   - pestaña **Variables** → **New repository variable**: nombre `ITCH_JUEGO`, valor `tu-usuario/insect-ops`.
5. Desde la siguiente versión, cada Release se sube solo a itch.io (canal `windows`). Mientras falte alguno de los dos datos, ese paso se salta sin error.

La llave es como una contraseña: no la escribas en ningún archivo del repositorio ni la compartas.
