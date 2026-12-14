## Context

`registro.gd` guarda `{segundos, texto}` con BBCode ya armado, así que la vista no puede filtrar ni dibujar íconos. `juego.gd` llama a `registro.anotar` en unos 30 lugares con frases libres. `registro_vista.gd` muestra las últimas 5 líneas en un `RichTextLabel` y la lista completa en otro.

## Decisions

- **Cada línea tiene un tipo**: `dano`, `baja`, `explosion` (TNT, mina, cadena), `agua`, `turno`, `habilidad`, `fallo` (no hirió, cayó al agua), `otro`. Se guardan también `autor`, `victima`, `cuanto` y `causa` cuando corresponda. El texto de hoy se mantiene para la ventana completa.
- **Los avisos muestran** `dano`, `baja`, `explosion` y `agua`. El resto solo en la ventana H.
- **Daño agrupado**: si en un mismo disparo un insecto le hace daño a varios, sale una fila por víctima (como hoy), pero si la misma víctima recibe varios golpes del mismo disparo se suman.
- **Íconos** de `iconos.gd` (mismos que el selector de armas), más: calavera, gota, fuego, caída, TNT y ola.
- **Nombres cortos en los avisos**: el insecto con el color de su jugador (por ejemplo "Hormiga" en rojo), sin "(Rojo)". En la ventana completa se mantiene el nombre largo.
- **La ventana H se dibuja con contenedores** (`VBoxContainer` de filas con `TextureRect` + `Label`), no con un solo texto, para poder filtrar y alinear los números.
- **Filtros sin pausar de más**: la partida ya se detiene con H abierta; los filtros no cambian eso.
- **Ayuda de controles**: visible en los 2 primeros turnos de cada persona; después, F1 la muestra u oculta.

## Risks / Trade-offs

- Cambiar las 30 llamadas a `anotar` puede romper el historial → `probar_registro.gd` revisa cada tipo.
- Ocultar avisos menores puede hacer que alguien no entienda por qué terminó su turno → El encabezado de turno y el reloj ya lo indican; la ventana H lo tiene todo.
