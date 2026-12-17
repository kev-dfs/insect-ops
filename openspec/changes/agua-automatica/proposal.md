## Por qué

El agua empezaba a subir a los 10 minutos por defecto, pero un 1 contra 1 dura menos de 5: la subida casi nunca se veía. Medido con 24 partidas enteras de bots (3 insectos de 100): 2 jugadores ≈ 4,3 min (25 turnos), 3 ≈ 4,9, 4 ≈ 8,1 (44 turnos) y 6 ≈ 13,5 (74 turnos); se quitan ~30 de vida por turno.

## Qué cambia

- Nueva opción **Automático** (la de por defecto) en "El agua sube a los": se calcula con los jugadores, los insectos y la vida, y el agua empieza a un 40 % de lo que suele durar una partida así (1 contra 1: 1:30; 4 jugadores: 3:00; 6: 5:00). En pantalla se ve en qué queda: "Automático (1:30)".
- Con muerte súbita, el automático la pone cerca del final (85 %: 3:30 en 1 contra 1).
- Igual en local y en línea. Los tiempos fijos (30 s a 15 min) siguen disponibles.

## Impacto

`scripts/config.gd`, `scripts/menu.gd`, `scripts/sala_red.gd`, `scripts/principal.gd`, `pruebas/probar_principal.gd`, `LEEME.md`.
