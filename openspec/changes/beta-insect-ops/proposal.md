## Why

El juego deja de ser un prototipo y pasa a **beta**. El dueño eligió el nombre definitivo, **Insect Ops**, el mismo del repositorio. "Bichos" era un nombre provisorio.

## What Changes

- El juego se llama Insect Ops en el menú, el título de la ventana, los Releases de GitHub y la documentación.
- Se quita la palabra "prototipo" de lo que ve el jugador.
- La versión pasa a ser la **0.2.0**, primera beta (todavía no la 1.0.0). El menú la muestra como "v0.2.0 · beta".
- **Efecto secundario:** Godot guarda los ajustes en una carpeta con el nombre del juego. Al abrir Insect Ops por primera vez, el volumen vuelve a su valor inicial.

## Capabilities

### New Capabilities
- `identidad-juego`: nombre y versión que se muestran.

## Impact

- `project.godot`, `scripts/menu.gd`, `.github/workflows/release.yml`, `JUGAR.bat`, `README.md`, `LEEME.md`, `CHANGELOG.md`.
