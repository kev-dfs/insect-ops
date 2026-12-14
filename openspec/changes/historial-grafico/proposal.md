## Why

El historial de la izquierda y la ventana de la tecla H son frases largas, todas del mismo tamaño y color ("Escarabajo (Amarillo) usó: cerrar caparazón", "La metralleta de… no hirió a nadie"). Lo importante (quién le pegó a quién y quién quedó fuera) se pierde entre avisos menores. El dueño pidió filtrar y hacerlo más gráfico, con íconos.

## What Changes

- **Avisos durante la partida (arriba a la izquierda)**, al estilo de un "kill feed":
  - Solo muestran lo importante: **daño, bajas (sin vida, ahogado o fuera), TNT y minas que estallan, y el agua que sube**.
  - Cada aviso es una fila corta con íconos: `[Hormiga Rojo] [ícono bazuca] [Escarabajo Amarillo]  −50`.
  - Las bajas resaltan con calavera (sin vida) o gota (ahogado) y un fondo más fuerte.
  - Máximo 4 filas; cada una se desvanece a los 6 segundos.
  - Ya no se muestran los cambios de turno, "usó su habilidad", "no hirió a nadie" ni "se le acabó el tiempo" (siguen en la ventana completa).
- **Ventana completa (H)**:
  - **Agrupada por turno**: un encabezado con el color del jugador y el insecto que jugó, y debajo lo que pasó en ese turno, con íconos.
  - **Filtros** arriba: *Todo*, *Daño*, *Bajas*, y uno por jugador.
  - **Resumen por jugador** arriba: daño hecho, daño recibido y bajas causadas.
  - Los números de daño en color y alineados a la derecha, para leerlos de un vistazo.
- **La ayuda de controles** (arriba a la izquierda, hoy siempre visible) se muestra solo los primeros turnos de cada persona y después con F1, para dejarles espacio a los avisos.

## Capabilities

### New Capabilities
- `historial-visual`: cómo se muestran los avisos y la ventana del historial.

## Impact

- `scripts/registro.gd`: cada línea guarda además su **tipo** y los datos (autor, víctima, cuánto, causa), no solo el texto.
- `scripts/registro_vista.gd`: se rehace. Usa `scripts/iconos.gd` (del cambio `selector-de-armas`).
- `scripts/juego.gd`: cada `registro.anotar` pasa su tipo; la ayuda de controles con F1.
- `pruebas/probar_registro.gd`, `LEEME.md`.
