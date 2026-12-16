# Insect Ops

Juego 3D por turnos en el que **insectos de 2 a 8 jugadores** se enfrentan en una **isla de cubos destructible**. Cada jugador controla de 1 a 4 insectos (Libélula, Saltamontes, Hormiga, Escarabajo, Termita, Abeja, Araña y Luciérnaga), cada uno con su habilidad, y usa un arsenal de 13 armas (más el ataque propio de cada insecto) para sacar a los rivales del mapa o dejarlos sin vida. Gana el último jugador que conserve insectos.

- **Motor:** Godot 4.7.2 (GDScript, renderizador Forward+).
- **Plataforma:** Windows (los atajos `.bat` asumen Windows; el código en sí es multiplataforma).
- **Arte y sonido:** todo generado por código (texturas pixeladas, modelos de cubos, efectos de sonido y música). Las únicas imágenes son el ícono del juego (`icon.png` e `icon.ico`); no hay archivos de audio.
- **Nombre:** Insect Ops (hasta la 0.1.0 se llamó "Bichos", nombre provisorio del prototipo).
- **Versión actual:** 0.15.1 beta (se ve abajo en el menú principal). Historial en [CHANGELOG.md](CHANGELOG.md); lo que viene en la próxima está en su sección **[Sin publicar]**.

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
| `-- --anfitrion` | Juego en red: crea una partida (puerto 24680) y abre los pasos de Nueva partida en línea, donde cada uno elige sus insectos. |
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
| `probar_movimiento.gd` | Caminar, correr (Shift) con su aliento (siempre a la vista), saltar, el salto largo corriendo, el vuelo de la libélula y el gran salto. Imprime las medidas. |
| `probar_insectos_nuevos.gd` | Termita, Abeja, Araña y Luciérnaga: habilidades, ataques y avisos. |
| `probar_armas.gd` | Daño, alcance y empuje de las armas básicas. |
| `probar_arsenal.gd` | Granada, escopeta, mina, lanzallamas, ataque aéreo, Espina, Ramazo, Piña, Gota de rocío, Hormiga kamikaze, ataques sin arma, usos por partida, el selector de armas (teclas 1 a 5 por columna) y el bot con las armas. |
| `probar_partida.gd` | Turnos, tiempo, retirada y quién gana. |
| `probar_pantallas.gd` | Que todo quepa en 1280 × 720: el menú, los 3 pasos de "Nueva partida" con 2 y 8 jugadores (pestañas, Munición, Mapa y agua) y, en partida con 8 jugadores, la ayuda, el selector, el historial, las estadísticas y la pausa. |
| `probar_turnos.gd` | Lo que pasa entre turnos y al final: avisos de veneno, pegado y encandilado, caídas, jugar otra vez, cómo termina (agua o muerte súbita), las marcas de la luciérnaga, el temblor, la pausa de golpe y la cámara lenta (y que en línea no se congele) y que la pantalla se rearme solo si algo cambia. |
| `probar_bot.gd` | Que el bot elija blanco, se mueva y ataque. |
| `probar_terreno.gd` | Materiales, protección, tipos de mapa, agua. |
| `probar_tnt.gd` | TNT enterrada y explosiones en cadena. |
| `probar_registro.gd` | El historial: líneas con tipo, avisos con íconos, filtros, resumen y ayuda F1. |
| `probar_bitacora.gd` | El registro de errores en archivo y la revisión de las opciones de partida. |
| `probar_reacciones.gd` | Gritos al atacar, caras de enojo y de risa, la nube de pensar, el tic de los últimos segundos y las animaciones del cuerpo. |
| `probar_musica.gd` | La música hecha por código y su volumen. |
| `probar_sala.gd` | La Sala: elegir en paralelo, permisos, "¡Listo!" y votación de mapa. |
| `probar_principal.gd` | Del menú a la partida (reglas, colores, insectos alternados), opciones raras, horario del agua, volumen guardado, marcador e historial. |
| `probar_tutorial.gd` | El tutorial: partida de práctica, muñecos que pasan y pasos que se marcan solos. |
| `probar_jardin.gd` | El estilo jardín: lomas pegadas a los bloques, casas y rocas con su forma, cráteres que rehacen solo sus trozos, insectos apoyados e inclinados en la loma sin cambiar las reglas, y el ajuste de estilo. |
| `probar_historia.gd` | El modo historia: progreso guardado, las 18 misiones y sus objetivos, eventos por turno, estrellas, mudas, diálogos y la pantalla del menú. |
| `probar_trofeos.gd` | Los trofeos: guardado, contadores, los que se ganan en la partida (los bots no ganan), los de la historia y la pantalla. |
| `probar_red.gd` | Juego en red: dos partidas conectadas por ENet en el mismo programa calculan exactamente lo mismo. |

Son 23 archivos. `PROBAR.bat` corta una prueba trabada a los 5 minutos (`--quit-after`).

Correr todas: doble clic en `PROBAR.bat`. Correr una sola:

```powershell
& "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --script res://pruebas/probar_mapa.gd
```

## 5. Cómo se juega (resumen)

1. **Menú:** *Partida rápida* (repite lo último), *Historia*, *Nueva partida*, *En línea*, *Tutorial*, *Trofeos*, *Ajustes* (volumen general y de la música, y cuánto se ve en pantalla) y *Salir*.
2. **Nueva partida** en tres pasos:
   - **¿Quiénes juegan?:** 2 a 8 jugadores, Persona o Bot (con nivel fácil, normal o difícil) y color.
   - **Reglas de la partida:** armas encendidas y su munición, insectos por jugador (1 a 4), vida base, segundos por turno, mapa, cómo termina la partida y TNT escondida.
   - **Elijan sus insectos:** todos eligen a la vez y después "¡A la batalla!" muestra los equipos.
3. **Turno** (30 s por defecto): moverte, usar tu habilidad (Q) y hacer **un** ataque. Tras disparar tienes 3 s para esconderte.
4. **Quedar fuera:** sin vida, al agua o por caídas. Gana el último jugador con insectos.
5. **Cómo termina:** por defecto, desde el minuto 10 el mar sube un bloque por minuto. También se puede elegir **Muerte súbita** (a la hora elegida todos quedan con 1 de vida) o **Nada**.
6. **Otros modos:** *Historia* ("La Gran Colonia", 18 misiones con estrellas), *Tutorial* y *En línea* (hasta 6 en total contando bots, con chat).

Controles principales: **WASD** caminar · **Shift** correr · **Espacio** saltar · **Mouse** apuntar · **Tab** ventana de armas · **1 a 5** columna de armas (otra vez: la siguiente) · **clic** disparar · **Q** habilidad · **M** mapa · **H** últimas jugadas · **J** historial completo · **F1** ayuda · **F2** solo la isla · **T** chat en línea · **Enter** pasar turno · **Esc** pausa · **R** jugar otra vez.

**Mapas:** Llanura, Colinas, Valles, Ruinas, Nevado, Pueblo y Al azar. El lado del mapa crece de 48 a 112 bloques según la cantidad de insectos.

Tablas completas de insectos, armas, materiales y fuego: [LEEME.md](LEEME.md).

## 6. Estructura del proyecto

```
insect-ops/
├── project.godot          Configuración de Godot (ventana 1280×720, escena principal)
├── principal.tscn         Única escena: un nodo con scripts/principal.gd
├── JUGAR.bat · JUGAR_RED.bat · PROBAR.bat · VER_BOTS.bat · VER_MAPA.bat
├── icon.png · icon.ico    Ícono del juego (ventana y .exe)
├── export_presets.cfg     Cómo se arma el .exe para Windows
├── LEEME.md               Reglamento para jugadores
├── README.md              Este archivo
├── CHANGELOG.md           Qué cambió en cada versión
├── .github/workflows/     release.yml (Release al subir una etiqueta) y exportar.yml (.exe e itch.io)
├── scripts/               Todo el código del juego (GDScript)
├── pruebas/               Pruebas automáticas (sin ventana)
├── vista_mapa/            Capturas que genera el visor de mapa (ignoradas por git)
└── openspec/              Especificaciones y propuestas de cambio
    ├── config.yaml
    ├── specs/             Reglas vigentes por tema
    └── changes/           Cambios propuestos o en curso (y archive/ con los cerrados)
```

No hay escenas armadas en el editor (aparte de `principal.tscn`) ni más recursos que el ícono: **todo se construye por código** al arrancar (nodos, mallas, materiales, texturas, sonidos, música e interfaz).

## 7. Arquitectura del código

### Idea central: reglas separadas del dibujo

El código está dividido en dos capas:

- **Reglas** (`extends RefCounted`): no dibujan nada, se pueden probar sin ventana. Son las que usan las pruebas.
- **Vistas** (`extends Node3D` / `Control`): solo muestran el estado de las reglas y leen teclado/mouse.

```
                        principal.gd  (cambia entre menú, juego e historia; lee opciones de línea de comandos)
                        /           \
                  menu.gd          juego.gd  (pantalla de partida: cámara, entrada, HUD)
                                     │
        ┌──────────── REGLAS (sin dibujo) ────────────┐   ┌──────────── VISTAS ─────────────┐
        │ config.gd    todos los números              │   │ mapa_vista.gd     bloques       │
        │ mapa.gd      cubos, materiales, TNT, agua   │──▶│ agua_vista.gd     mar y orillas │
        │ insecto.gd   movimiento, caídas, habilidad  │──▶│ insecto_vista.gd  insectos      │
        │ habilidades_nuevas.gd  4 insectos nuevos    │   │ efectos.gd        escombros     │
        │ armas.gd     disparos y explosiones         │   │ radar.gd · marcador.gd          │
        │ dano_junto.gd  daño de muchos golpes        │   │ selector_armas.gd · iconos.gd   │
        │ partida.gd   turnos, tiempo, ganador        │   │ registro_vista.gd · ajustes.gd  │
        │ bot.gd       decisiones del computador      │   │ escenario.gd      cielo y sol   │
        │ registro.gd  historial                      │   │ texturas.gd · estilo.gd         │
        │ sala.gd · sala_red.gd  elegir equipos       │   │ reacciones.gd · conquista.gd    │
        │ historia.gd · misiones.gd · trofeos.gd      │   │ mision.gd · tutorial.gd         │
        │ camara_seguimiento.gd                       │   │ sonidos.gd (+ musica.gd)        │
        └─────────────────────────────────────────────┘   └─────────────────────────────────┘
        En red: red.gd (conexión) y partida_red.gd (todos simulan lo mismo, paso a paso)
```

Los scripts no usan `class_name` ni *autoloads*: cada uno carga lo que necesita con `const X = preload("res://scripts/x.gd")`.

### Qué hace cada archivo de `scripts/`

| Archivo | Responsabilidad |
|---|---|
| **Entrada y menú** | |
| `principal.gd` | Punto de entrada. Muestra el menú, arranca la partida con las opciones elegidas (las copia a `Config`) y atiende `--espectar`, `--ver-mapa`, `--captura*`, `--anfitrion` y `--unirse`. |
| `menu.gd` | Menú de inicio, los tres pasos de una partida nueva, la ventana de Munición, la Sala local y "¡A la batalla!". De fondo muestra una isla del mapa elegido. Emite `comenzar(opciones)`. |
| `ajustes.gd` | Ventana de ajustes (volumen general, de la música y cuánto se ve en pantalla), en el menú y en la pausa. |
| `estilo.gd` | Estilo "panel táctico" común: paneles, botones, pestañas, fichas y barras por tramos. |
| `retrato.gd` | Escena chica con un insecto girando (menú y tarjeta del turno). |
| **Reglas** (sin dibujo) | |
| `config.gd` | Todos los valores ajustables: vidas, daños, alcances, usos, tiempos, materiales, colores. Algunos son `static var` porque el menú los cambia por partida. |
| `mapa.gd` | Mapa de cubos en arreglos de bytes. Genera las islas por estilo, rompe bloques, maneja TNT, minas, fuego y la subida del agua (relleno por caminos conectados). |
| `insecto.gd` | Un insecto: vida, posición, velocidad, choques con bloques, caídas, hielo/goma, y las habilidades de Libélula, Saltamontes, Hormiga y Escarabajo. |
| `habilidades_nuevas.gd` | Habilidades, ataques y efectos de Termita, Abeja, Araña y Luciérnaga (roer, veneno, tela, destello, marcas de la luz). |
| `armas.gd` | Las 13 armas: trayectorias, rayos, explosiones, daño reducido por los bloques intermedios, empujes, semillas de la piña y la hormiga kamikaze. Incluye el ataque sin arma de cada insecto. |
| `dano_junto.gd` | Junta el daño de un ataque que pega muchas veces (ráfaga, chorro, bombardeo) en un solo número por insecto. |
| `partida.gd` | Máquina de estados del turno (cambio → apuntar → retirada…), usos de armas por jugador, resultado. |
| `bot.gd` | Rival del computador en 3 niveles: elige blanco, busca ruta, prueba tiros con sus armas (todas menos la Gota de rocío) y huye del agua. |
| `registro.gd` | Historial de lo que pasa: cada línea con tipo (daño, baja, explosión…), datos y texto con colores. También el resumen por jugador. |
| `camara_seguimiento.gd` | Ubica la cámara detrás del insecto sin atravesar bloques. |
| `sala.gd` | La Sala local: quién juega, qué insectos eligió cada uno y si está listo. |
| **Partida en pantalla** | |
| `juego.gd` | El archivo más grande. Arma la escena de la partida, mueve la cámara, traduce teclado y mouse a acciones, conecta bot, armas, partida, HUD, pausa y pantalla final. Emite `salir_al_menu`. |
| `jardin_vista.gd` | Estilo jardín: lomas suaves por trozos, lo que no es tierra bloque a bloque redondeado, pasto que se agacha con los insectos y cosas del jardín. |
| `mapa_vista.gd` · `agua_vista.gd` | Dibuja el mapa en trozos (solo rehace los que cambiaron) y el mar con olas y espuma. |
| `insecto_vista.gd` | Modelo de cada insecto (cubos, o redondeado con contorno en el jardín), animaciones del cuerpo, patas y alas, y el arma en la mano. |
| `efectos.gd` | Escombros, destellos, llamas, humo, polvo, números de daño y estelas. |
| `escenario.gd` · `texturas.gd` | Cielo y sol (tarde suave en el jardín); texturas pixeladas de cada material (sano, trizado, muy trizado). |
| `selector_armas.gd` · `iconos.gd` | Arma elegida y ventana de armas (Tab) en 5 columnas por tipo; íconos pixelados dibujados por código. |
| `ficha_turno.gd` | Tarjeta del insecto que juega: retrato, vida y habilidad. |
| `radar.gd` · `marcador.gd` | Radar de proximidad y marcador de vida por jugador. |
| `registro_vista.gd` · `estadisticas_vista.gd` | Avisos cortos con íconos, las últimas jugadas (H), la ventana del historial (J) y su pestaña Estadísticas con gráficos. |
| `presentacion.gd` | El panel con los equipos mientras la cámara pasa sobre la isla al empezar. |
| `reacciones.gd` | Globos sobre los insectos (caras, gritos al atacar) y sus sonidos. |
| `avisos_nuevos.gd` · `luz_luciernaga.gd` | Lo que se muestra de los insectos nuevos (veneno, pegado, encandilado) y las marcas de la luciérnaga, que ve solo su dueño. |
| `conquista.gd` | La bandera que se iza al ganar. |
| `sonidos.gd` · `musica.gd` | Efectos de sonido y música hechos por código (con temas distintos según la isla) y su volumen. |
| `bitacora.gd` | Registro de errores en `user://logs/insect-ops.log` (extiende `Logger`), en un solo archivo con las últimas 10 sesiones. |
| **Modos** | |
| `tutorial.gd` | Partida de práctica contra muñecos, con pasos que se marcan solos. |
| `historia.gd` · `historia_vista.gd` | Progreso del modo historia (en `user://guardado/historia.json`) y su pantalla en el menú. |
| `misiones.gd` · `mision.gd` · `dialogo.gd` | Datos de las 18 misiones, la misión en curso (objetivos, eventos, estrellas) y los diálogos. |
| `trofeos.gd` · `trofeos_partida.gd` · `trofeos_vista.gd` · `trofeo_aviso.gd` | Los 32 trofeos: lista y guardado, quién los gana en la partida, la pantalla y el aviso. |
| **En línea** | |
| `red.gd` | Conexión ENet (puerto 24680): crear o unirse a una partida. |
| `sala_red.gd` | La partida en línea mientras se arma (la dibuja `menu.gd`, con las mismas pantallas de Nueva partida): jugadores, reglas del anfitrión, voto de mapa, insectos de cada persona y listos. |
| `partida_red.gd` | La partida en red paso a paso: todos los computadores simulan lo mismo con los mismos mandos. |
| `chat.gd` | El chat (tecla T) en la Sala y en la partida. |
| **Herramientas** | |
| `recorrido.gd` | Juega solo con entradas simuladas y saca capturas (para revisión visual). |
| `vista_mapa.gd` | Visor de diseño del mapa más grande. |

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
- `openspec/changes/<cambio>/`: cada cambio tiene `proposal.md` (por qué y qué), `tasks.md` (lista de tareas) y `specs/` (lo que agrega o modifica). Los más grandes tienen además `design.md` (cómo).
- `openspec/changes/archive/`: cambios cerrados (por ahora, `2026-12-13-version-inicial`).

Hay unos 50 cambios en `openspec/changes/`. La mayoría ya está en el código; falta archivarlos y pasar sus reglas a `openspec/specs/`. Los que tienen tareas sin marcar (`- [ ]` en su `tasks.md`) son trabajo pendiente o cosas que el dueño debe probar; por ejemplo `funciones-steam`, `juego-en-linea` y `modo-historia`.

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
- Es **un solo archivo**: cada vez que se abre el juego se agrega una sesión al final (con su fecha y hora) y quedan las **últimas 10**.
- Cada línea tiene la hora. Arriba van la versión, el sistema y la tarjeta de video.
- Anota el historial de la partida, los avisos y los **errores**. Cada error dice qué estaba pasando: turno, insecto, fase y arma.
- Si algo falla, envía el `insect-ops.log` junto con lo que estabas haciendo (aunque hayas abierto el juego de nuevo, la partida anterior sigue ahí).

Godot además deja su propio registro (`godot.log`) en la misma carpeta.

## 11. Estado y pendientes

Juego jugable con 8 insectos, 13 armas más el ataque de cada insecto, 8 materiales de construcción (más TNT y agua), 6 tipos de mapa, bots en 3 niveles, sonido y música, historial con estadísticas, modo historia, tutorial, trofeos y juego en línea (en prueba) con chat.

**Pendiente:** las tareas sin marcar en `openspec/changes/*/tasks.md`. Entre las grandes: salas en línea con nombre o clave (hace falta un servicio en internet), funciones de Steam, velocidad del mouse configurable, viento y arte y sonidos definitivos.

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
