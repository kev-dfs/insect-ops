## Why

La mina se armaba al cambiar de turno: si se dejaba junto a un rival, explotaba cuando la cámara ya mostraba el turno siguiente y no se veía qué pasó. Además, el abejorro sonaba a máquina.

## What Changes

- La mina se arma `MINA_ARMADO` (2 s) después de dejarla; la cámara la mira con una cuenta. Si salta, se ve; la retirada parte cuando todo terminó. Quien la dejó no la activa hasta alejarse.
- Zumbido sintetizado para el abejorro y para cada abeja kamikaze.

## Impact

- `scripts/juego.gd`, `armas.gd`, `config.gd`, `sonidos.gd`; pruebas de arsenal y TNT; LEEME y CHANGELOG.
