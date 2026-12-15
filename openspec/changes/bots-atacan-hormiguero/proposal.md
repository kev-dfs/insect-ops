## Why

En las misiones de proteger (el hormiguero, el refugio), los bots solo le apuntaban a tus insectos. El hormiguero se rompía de rebote, nunca a propósito, y la misión quedaba fácil y sin tensión.

## What Changes

- El bot sabe qué estructura defiende la persona (los bloques marcados de la misión).
- Cada tiro que prueba (bazuca, granada, ataque aéreo) se valora así:
  - suma el daño a tus insectos y los bloques de la estructura que rompe;
  - con un extra si con ese tiro la estructura queda en el suelo.
- El bot se queda con el tiro que más rinde. Decide entre el hormiguero y tus insectos según qué conviene:
  - un insecto débil a tiro gana;
  - si no hay nadie a tiro, va por el hormiguero.
- Para apuntarle, la estructura es un blanco más: el bot puede caminar hacia ella.
- Sin estructura (fuera de la historia), el bot juega igual que antes.

## Capabilities

### New Capabilities

### Modified Capabilities

- `rival-bot`: los bots de la historia también atacan la estructura que defiendes.

## Impact

- `scripts/bot.gd`: `estructura`, `valor_estructura`, `senuelo_estructura`.
- `scripts/mision.gd`: le pasa los bloques del hormiguero al bot.
- Pruebas en `probar_bot` y `probar_historia`.
