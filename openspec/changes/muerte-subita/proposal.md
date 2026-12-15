## Why

Las partidas de 4 jugadores se alargan: el agua que sube ayuda, pero a un bloque por minuto los insectos en lo alto siguen con mucha vida. Falta un momento de cierre que se note.

## What Changes

- Fila nueva "Cómo termina" en "Mapa y agua", con una sola de tres opciones: **Sube el agua** (por defecto, como antes), **Muerte súbita** o **Nada**. Juntar agua y muerte súbita quedaba raro: las dos cumplen el mismo papel.
- "A los X segundos" sirve para el agua o la muerte súbita; "cada" solo para el agua. Se quita "Nunca" de la lista (ahora es "Nada").
- Muerte súbita: a esa hora, al cambiar de turno, todos los insectos vivos quedan con 1 de vida: sirena, música de tensión, aviso y línea en el historial. El agua no sube.
- El marcador dice "Muerte súbita en m:ss" y después "¡Muerte súbita!"; con "Nada", "Sin límite de tiempo".
- Lo guardado antes con agua "nunca" pasa a "Nada". En la historia cada misión sigue con su agua.

## Impact

- `config.gd` (`MUERTE_SUBITA`, `SUBITA_VIDA`), `juego.gd` (`_muerte_subita`), `principal.gd` (opción y validación), `menu.gd` (botón), `historia.gd`.
- `pruebas/probar_turnos.gd` (`_muerte_subita`), LEEME.
