## Why

Las partidas de 4 jugadores se alargan: el agua que sube ayuda, pero a un bloque por minuto los insectos en lo alto siguen con mucha vida. Falta un momento de cierre que se note.

## What Changes

- Opción nueva "Muerte súbita al subir el agua" (sí por defecto) en "Mapa y agua".
- Cuando el agua sube por primera vez, todos los insectos vivos quedan con 1 de vida: sirena, aviso en pantalla y línea en el historial.
- El marcador dice "Muerte súbita en m:ss" en vez de "El agua sube en", y el aviso de un minuto antes también.
- En la historia no hay muerte súbita. Partidas guardadas o de red sin la opción: no hay.

## Impact

- `config.gd` (`MUERTE_SUBITA`, `SUBITA_VIDA`), `juego.gd` (`_muerte_subita`), `principal.gd` (opción y validación), `menu.gd` (botón), `historia.gd`.
- `pruebas/probar_turnos.gd` (`_muerte_subita`), LEEME.
