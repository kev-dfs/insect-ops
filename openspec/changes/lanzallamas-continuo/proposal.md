## Why

Al probarlo, el dueño vio que el lanzallamas "parece un escopetazo": hoy es un solo golpe instantáneo de 35 de daño con una nube de partículas de medio segundo. Pidió que se sienta como un lanzallamas: que ataque durante algunos segundos y empuje levemente a los insectos.

## What Changes

- **Chorro continuo de 3 segundos** con un clic. Durante el chorro se puede seguir apuntando con el mouse (como la metralleta), pero no caminar.
- **Daño repartido en el tiempo**: hasta 35 en total a cada insecto que se quede todo el chorro dentro de la llama. Quien sale de la llama deja de quemarse.
- **Empuje leve y constante** hacia afuera de la llama, sin levantar al insecto. Alcanza para correrlo uno o dos bloques, no para lanzarlo.
- **Se ve como fuego**: una llama que sale de la boca del arma, con cubos que crecen y se apagan, colores de amarillo a rojo y humo al final. La llama choca con los bloques en vez de atravesarlos.
- **Prende la madera y enciende la TNT y las minas** a lo largo del chorro, como hoy.
- **Sonido continuo** mientras dura el chorro.
- **Historial**: una sola línea por víctima con el total, al terminar.

## Capabilities

### Modified Capabilities
- `armas`: el lanzallamas pasa de golpe único a chorro continuo. Reemplaza el requisito "Lanzallamas" del cambio `armas-nuevas`.

## Impact

- `scripts/armas.gd` (lanzallamas por tramos), `scripts/juego.gd` (chorro como la ráfaga de metralleta), `scripts/efectos.gd` (llama), `scripts/sonidos.gd`, `scripts/bot.gd` (apunta durante el chorro), `scripts/config.gd`.
- `pruebas/probar_arsenal.gd`, `LEEME.md`.
