## Context

Cada insecto es un `Config.Tipo` con su vida (`Config.VIDA`, en porcentaje de la vida base), su habilidad en `Insecto.usar_habilidad()` y su ataque sin arma en `Armas` (tablas `ATAQUE_DANO`, `ATAQUE_EMPUJE`, `ATAQUE_ELEVACION`). El bot elige habilidades en `Bot.planear_habilidad()`. Hoy no hay ningún efecto que dure más de un turno, salvo el caparazón del escarabajo, que se apaga al empezar su próximo turno.

## Goals / Non-Goals

**Goals:**
- Que cada insecto nuevo cambie cómo se juega, no solo sus números.
- Que los efectos de varios turnos se entiendan sin leer el manual.
- Que el bot los use razonablemente bien.

**Non-Goals:**
- Equilibrio fino de números: se ajusta después de jugar.
- Insectos que vuelen como la libélula: ya existe.

## Decisions

- **Orden del enum.** Los nuevos van al final (`TERMITA, ABEJA, ARANA, LUCIERNAGA`) para no cambiar los números de los 4 que ya existen.
- **Efectos en `Insecto`.** Tres contadores nuevos: `veneno` (turnos que quedan), `pegado` (bool para el próximo turno) y `encandilado` (bool). `Partida`, al empezar el turno del insecto:
  - aplica el veneno y lo descuenta;
  - si está encandilado, quita 10 s al reloj (nunca menos de 5 s);
  - si está pegado, no deja caminar ni saltar;
  - al terminar ese turno, se apagan "pegado" y "encandilado".
- **Roer y Tela usan `Mapa.rayo()`.** Roer recorre los bloques al frente igual que el túnel de la hormiga, pero solo borra materiales blandos y no mueve al insecto. Tela busca el primer bloque en la mira (hasta 10) y tira al insecto con `empujar()` hasta quedar al lado. No hace daño de caída al llegar.
- **Vuelo rasante** reutiliza el movimiento de vuelo de la libélula con dirección fija y sin control de altura.
- **Destello** usa la misma visibilidad que el radar (línea de vista con `Mapa.rayo()`).
- **Luciérnaga ve minas y TNT** como un marcador sobre el bloque, solo para su jugador. Contra bots no cambia nada; en partidas con varias personas lo ven todos, porque comparten pantalla.
- **Menú.** `_seleccion()` pasa la fila de 4 tarjetas a un `GridContainer` de 4 columnas, con retratos más bajos (150 → 120 px) para que entren dos filas.
- **Bot:**
  - **Termita:** roe si hay madera o tierra entre él y su blanco.
  - **Abeja:** usa el vuelo rasante para acercarse cruzando agua y pica si queda al lado.
  - **Araña:** usa la tela para subir si su blanco está más alto.
  - **Luciérnaga:** usa el destello si hay 2 o más rivales cerca.

## Risks / Trade-offs

- [Veneno y encandilado alargan la lectura de cada turno] → un ícono sobre el insecto y en la tarjeta del turno, más una línea en el historial.
- [Tela puede dejar al insecto en lugares imposibles] → solo se engancha a bloques con aire al lado; si no hay dónde pararse, no se activa.
- [Roer en mapas de madera puede volver a la termita difícil de matar] → tope de 15 de vida por turno.
- [8 retratos 3D en la elección pesan más] → siguen siendo pocos y solo en el menú.

## Open Questions (respondidas por el dueño, 2026-12-14)

- ¿Se puede elegir el mismo insecto nuevo varias veces en un equipo, como hoy? **Sí**, igual que los demás.
- ¿El veneno puede dejar a un insecto fuera de juego, o lo deja con 1 de vida? **Puede dejarlo fuera.**
