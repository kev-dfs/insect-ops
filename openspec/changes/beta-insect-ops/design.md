## Context

La versión vive solo en `config/version` de `project.godot`. El menú la lee de ahí y el Release automático revisa que coincida con la etiqueta. Una etiqueta con guion (`-beta.1`) se publica como *pre-release*.

## Decisions

- **El nombre se escribe "Insect Ops"** (en el menú, en mayúsculas: "INSECT OPS").
- **El historial archivado de OpenSpec no se cambia**: cuenta lo que pasó cuando se llamaba Bichos.
- **Número de la beta: `0.2.0`** (elegido por el dueño). Sigue la numeración del prototipo; la palabra "beta" va en el texto (menú y Release), no en el número. Se descartó `1.0.0-beta.1`.
- **El menú muestra** `v0.2.0 · beta`.

## Risks / Trade-offs

- Se pierde el volumen guardado → Se avisa en el CHANGELOG. Es un ajuste solo.
