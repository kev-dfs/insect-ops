# Cambios

Todo lo que cambia entre versiones de Insect Ops. Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y numeración `MAYOR.MENOR.PARCHE` (ver la sección "Versiones" del [README](README.md#12-versiones)).

## [Sin publicar]

## [0.2.0] - 2026-12-14

Primera beta: el prototipo pasa a llamarse Insect Ops.

### Cambiado

- El juego deja de ser un prototipo y pasa a llamarse **Insect Ops** (antes "Bichos", nombre provisorio). Cambia en el menú, la ventana y los Releases.
- Los ajustes de sonido se guardan en una carpeta nueva: al abrir Insect Ops por primera vez, el volumen vuelve al valor inicial.

- El lanzallamas ahora lanza un chorro de fuego por 3 segundos. Quema poco a poco (35 en total si el blanco no sale de la llama) y empuja suave. Se puede ir apuntando mientras dispara y los bloques lo detienen.
- El historial ahora muestra avisos cortos con íconos, solo de lo importante (daño, bajas, estallidos, agua), de a lo más 4 y que se borran solos.
- La ventana del historial (H) agrupa por turno, trae un resumen por jugador y filtros (Todo, Daño, Bajas, por jugador).
- La ayuda de controles se ve sola los 2 primeros turnos; después se muestra u oculta con F1.

### Agregado

- Ventana de armas con **Tab**: íconos, usos que quedan y una descripción de cada arma. Abajo al centro se ve el arma elegida.
- Ataque aéreo con rumbo visible: una flecha en el suelo muestra hacia dónde pasa el avión y un avión chico muestra por dónde entra. La rueda gira la pasada de a 15°.
- Registro de errores en un archivo (`insect-ops.log`) con las últimas 10 partidas, y el botón **Ajustes → Abrir carpeta de registros**.
- Si las opciones de la partida vienen con valores fuera de rango, se usan los valores normales y queda un aviso en el registro.
- Release automático en GitHub con las notas del CHANGELOG al subir una etiqueta `vX.Y.Z`.

## [0.1.0] - 2026-12-13

Primera versión numerada del prototipo, todavía con el nombre provisorio "Bichos".

### Agregado

- Partidas de 2 a 8 jugadores, todos contra todos, con personas y bots (fácil, normal y difícil).
- Cuatro insectos con habilidad propia: Libélula (vuela), Saltamontes (gran salto), Hormiga (excava) y Escarabajo (caparazón).
- Ocho armas con usos por partida, y un ataque sin arma distinto para cada insecto.
- Ocho materiales con distinta dureza y protección; la madera se quema, el hielo resbala y la goma hace rebotar.
- Seis tipos de mapa (Llanura, Colinas, Valles, Ruinas, Nevado y Pueblo) más "Al azar"; el mapa crece con la cantidad de insectos.
- TNT enterrada con explosiones en cadena.
- Agua que sube para apurar el final de la partida.
- Radar, marcador, historial de la partida (H), sonido con volumen y pausa.
- Versión visible en el menú principal.

[Sin publicar]: https://github.com/kev-dfs/insect-ops/compare/v0.2.0...HEAD
[0.2.0]: https://github.com/kev-dfs/insect-ops/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/kev-dfs/insect-ops/releases/tag/v0.1.0
