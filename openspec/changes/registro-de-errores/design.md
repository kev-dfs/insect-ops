## Context

- GDScript **no tiene try/catch**. Un error de script no detiene el juego: Godot lo informa y sigue con la siguiente línea. Las caídas de verdad son del motor (C++) y no se pueden atrapar desde GDScript.
- Godot ya guarda un registro en `%APPDATA%\Godot\app_userdata\Insect Ops\logs\godot.log` (5 sesiones). No es fácil de encontrar y no dice qué estaba pasando en la partida.
- Desde Godot 4.5 existe la clase `Logger` y `OS.add_logger()`: permite recibir **todos** los errores y advertencias del motor y de los scripts. Confirmado disponible en 4.7.2.

## Decisions

- **Se usa `Logger` en vez de try/catch.** Es la forma de Godot de enterarse de todos los errores en un solo lugar. Cada error se anota en la bitácora con el contexto del juego.
- **Dos archivos**: el `godot.log` de siempre (técnico, completo) y `insect-ops.log` (corto, del juego). Ambos en la misma carpeta, con rotación de 10 sesiones.
- **Escritura inmediata**: la bitácora vacía el archivo después de cada línea (`flush`), y en `project.godot` se activa `application/run/flush_stdout_on_print`. Si el juego se cae, la última línea queda guardada.
- **Contexto** en un objeto global liviano (`Bitacora`), que `principal.gd` crea al inicio y que `juego.gd` actualiza: pantalla, turno, insecto, fase y arma.
- **Nada sale del equipo**: los registros quedan en el disco; el jugador decide si los manda.
- **Sin datos personales**: no se guarda el nombre de usuario de Windows ni rutas personales en la bitácora.
- **Validaciones en los puntos delicados** (cargar ajustes, armar el mapa, opciones del menú): si algo viene mal, se anota y se usa un valor por defecto en vez de seguir con un dato roto.

## Risks / Trade-offs

- Escribir en cada turno y cada error tiene un costo → Son pocas líneas por turno; si un error se repite cada cuadro, se anota una vez por segundo con un contador.
- Archivos que crecen → Rotación de 10 sesiones y tope de 2 MB por archivo.
