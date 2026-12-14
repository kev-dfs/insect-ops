## Why

En la beta van a aparecer fallas que no se ven en las pruebas automáticas. Hoy, si algo falla, no queda claro qué estaba pasando en la partida. El dueño pidió guardar archivos de registro (logs) para poder revisarlos.

## What Changes

- **Registro técnico de Godot activado a propósito** en `project.godot`, guardando las últimas 10 sesiones y escribiendo cada línea al instante (si el juego se cae, no se pierde lo último).
- **Bitácora propia del juego** (`user://logs/insect-ops.log`), con líneas cortas y con hora:
  - Al abrir: versión, sistema operativo, tarjeta de video y resolución.
  - Al empezar una partida: jugadores, mapa, semilla, armas y reglas elegidas.
  - En cada turno: quién juega, arma usada y resultado (resumido).
  - **Todo error o advertencia de Godot** (de scripts, del motor o del video), junto con lo que estaba pasando: pantalla, turno, fase y arma.
- **Botón "Abrir carpeta de registros"** en Ajustes, para encontrarlos y mandarlos sin buscar en el disco.
- **README**: dónde están los registros y qué mandar cuando algo falla.

## Capabilities

### New Capabilities
- `diagnostico`: registros para entender fallas.

## Impact

- `project.godot`, nuevo `scripts/bitacora.gd`, `scripts/principal.gd`, `scripts/juego.gd` (puntos de anotación), `scripts/ajustes.gd`, `README.md`.
- Pruebas: `pruebas/probar_bitacora.gd`, y agregarla a `PROBAR.bat`.
