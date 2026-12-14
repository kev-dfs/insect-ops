## Why

El dueño pidió revisar lo construido: funciones duplicadas, procesos que se pisan y código enredado. Una revisión completa de `scripts/` (2026-12-14) encontró un error real, varias copias del mismo cálculo y partes de `juego.gd` que mezclan reglas con dibujo. Ordenarlo ahora hace más fácil el juego en red, el tutorial y el modo historia, y evita errores al cambiar una copia y olvidar la otra.

## What Changes

**Arreglado al tiro (2026-12-14):**
- Error: el selector de armas fallaba al describir el ataque sin arma de los 4 insectos nuevos. Ahora el texto sale de los datos de cada insecto (daño de `Config.ATAQUE_DANO`). Tiene prueba.
- `PROBAR.bat` no corría 3 de las pruebas; ahora corre todas solo.
- La mira se calcula una vez por paso (antes, una vez por bala) y viaja en el mando (ver `juego-en-linea`).
- Hacia dónde mira cada insecto se calcula en un solo lugar (`Insecto.mirada`), no en la vista y en el juego por separado.

**Rápido (este cambio):**
- Código que nadie usa: `menu._retrato`, `registro.con_hora`, `estadisticas_vista._fuente`, el camino duplicado de la habilidad en `insecto.gd`.
- Un solo "color legible" y un solo gris (`Estilo.legible`, `Estilo.GRIS`), hoy copiados en 4 archivos.
- Un solo `giro_hacia` y `boca` para el juego y el bot.
- Números repetidos a `config.gd` (la entrada del avión, `35.0`, está en dos archivos: si se cambia uno, el avión y las bombas no calzan).
- La ayuda dice "1-7" con 8 armas.
- La barra de armas y la ficha se rearman en cada cuadro (18 cajas nuevas por cuadro): solo cuando cambia algo.

**Por etapas (más grande, cada una con su commit y sus pruebas):**
1. Un solo "hay un ataque en curso" (hoy hay 4 versiones distintas en `juego.gd`).
2. La persona y el bot disparan por el mismo camino: el bot ya arma una "orden"; la persona también, y un solo `_ejecutar(orden)` la hace.
3. El estado de cada arma en su propio objeto, con un acumulador de daño común (hoy el patrón está copiado 3 veces).
4. Reglas que devuelven "eventos" (explosión, daño, baja) y una sola función que los muestra (sonido, efectos, cámara).
5. Las reglas de la partida en un objeto que se pasa al mapa y a la partida, en vez de variables globales en `Config`.
6. Partir las funciones más largas (`_crear_proyectil` 117 líneas, `_unhandled_input` 96, `_physics_process`, `_jugar_bot`).

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `partida-turnos`: un solo criterio para saber si hay un ataque en curso.

## Impact

Sobre todo `juego.gd`, `bot.gd`, `menu.gd`, `estilo.gd`, `selector_armas.gd`, `config.gd`. Sin cambios para el jugador, salvo el error arreglado. Las pruebas existentes deben seguir pasando en cada etapa.
