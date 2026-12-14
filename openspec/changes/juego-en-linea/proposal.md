## Why

Hoy Insect Ops se juega solo en un computador. El dueño quiere que se pueda jugar en línea con amigos: armar una sala, invitar gente con un código y una clave, y jugar cada uno desde su casa. Este documento junta lo pendiente para eso. **Es un borrador:** antes de programar hay decisiones del dueño (ver "Preguntas para el dueño" en el diseño).

## What Changes

Pendiente, en tres partes:

1. **Configuración del juego en línea**
   - Quién manda: el **anfitrión** crea la partida y fija las reglas base (armas, vida, segundos, agua). Los invitados las ven y no las cambian.
   - El mapa se puede votar. La Sala (cambio `a-la-batalla`) ya deja preparados el dueño de cada jugador, el "¡Listo!" y la votación.
   - Durante la partida, cada uno juega solo su turno. Los demás ven lo mismo en su pantalla.
   - Qué pasa si alguien se desconecta: lo reemplaza un bot y puede volver a entrar.

2. **Portabilidad: dónde puede correr el juego**
   - Hoy corre en Windows abriendo Godot (`JUGAR.bat`). Para repartirlo hay que **exportarlo** a un programa propio (`.exe`) que no necesite Godot instalado.
   - Otros sistemas: Godot puede exportar a Mac, Linux, Android, iPhone y navegador. Cada uno pide algo:
     - **Mac:** firmar la app para que abra sin avisos (cuenta de desarrollador de Apple, pagada).
     - **Navegador:** cambiar el modo de dibujo a "Compatibilidad" (hoy usa "Forward+", que no corre en la web) y revisar que se vea bien.
     - **Celular:** controles táctiles nuevos (hoy es mouse y teclado) y el modo de dibujo "Mobile".

3. **Salas en línea con nombre o código y clave**
   - Crear una sala con nombre, que entrega un código corto (por ejemplo `HORMIGA-4821`) y una clave opcional.
   - Entrar escribiendo el código y la clave, o eligiendo la sala de una lista de salas abiertas.
   - Ver quién está en la sala, echar a alguien (solo el anfitrión) y empezar cuando todos están listos.

## Capabilities

### New Capabilities

- `juego-en-linea`: salas con código y clave, roles de anfitrión e invitado, y partida sincronizada.

### Modified Capabilities

Ninguna por ahora: se definen al decidir el enfoque.

## Impact

Es el cambio más grande del juego:
- un servicio en internet para las salas;
- un módulo de red en el juego;
- separar "lo que decide el anfitrión" de "lo que dibuja cada pantalla";
- exportar el juego como programa.
