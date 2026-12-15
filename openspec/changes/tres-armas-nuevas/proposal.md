## Why

De las 5 armas propuestas en `mas-armas` quedaban 3: Piña, Gota de rocío y Hormiga kamikaze. Cada una suma una forma distinta de jugar: sacar a un grupo de su escondite, empujar sin dañar y atacar sin tener al rival a la vista.

## What Changes

- **Piña (tecla Z, 2 usos):** se lanza y rebota como la granada. A los 3 segundos estalla chico (20) y suelta 5 semillas en estrella que estallan solas, una tras otra (15 cada una).
- **Gota de rocío (tecla X, 2 usos):** vuela como el cohete. No daña ni rompe: empuja fuerte a los que moja y apaga el fuego que alcanza.
- **Hormiga kamikaze (tecla C, 2 usos):** camina sola, derecho hacia donde miras. Sube escalones de un bloque, cae por las orillas y explota (hasta 45) al tocar un insecto, al chocar con un muro de dos bloques o a los 7 segundos. En el agua se ahoga.
- Cada una con ícono, forma en la mano, forma en vuelo, descripción en el selector, frase al usarla y su línea en el historial.
- El selector pasa a 14 casillas en 5 columnas. Las teclas 1 a 0 ya estaban usadas: las nuevas van en Z, X y C.
- **Bots:** lanzan la piña en lugar de la granada a veces (o siempre, si se acabaron las granadas). Mandan la hormiga cuando, al simular la caminata, llega a un rival sin pasar por un compañero. La gota no la usan todavía.
- Lo guardado de antes (10 armas) se completa con las nuevas encendidas y con sus usos normales.

## Capabilities

### Modified Capabilities

- `armas`: tres armas nuevas.

## Impact

- `armas.gd` (Kamikaze, explotar_pina, salpicar), `config.gd`, `juego.gd`, `bot.gd`, `selector_armas.gd`, `iconos.gd`, `insecto_vista.gd`, `registro.gd`, `reacciones.gd`, `menu.gd`, `principal.gd`, `tutorial.gd`.
- Pruebas en `probar_arsenal` (las tres solas y en partida, y el bot con la hormiga).
