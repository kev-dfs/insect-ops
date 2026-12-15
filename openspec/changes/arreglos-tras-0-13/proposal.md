## Why

Al probar la 0.13.0 salieron detalles:
- con 13 armas, el paso 2 empujó los botones "Atrás" y "Elegir insectos" fuera de la pantalla;
- con 8 equipos, el paso 3 tampoco cabe;
- el encabezado "Paso 2 de 3 · Reglas de la partida" repite lo mismo que el título "La partida";
- en la ventana de cantidades, los − y + de "Hormiga kamikaze" quedan corridos, y el nombre "Cantidad de cada arma" suena raro;
- el selector dice solo "Kamikaze", que parece la muerte del propio insecto;
- el rombo amarillo de la Luciérnaga (marca la TNT escondida y las minas cercanas) parece un cursor perdido, y lo ve también el rival.

## What Changes

- **Encabezado de los pasos:** dice solo "Paso N de 3"; el título es el nombre ("¿Quiénes juegan?", "Reglas de la partida", "Elijan sus insectos").
- **Paso 2:** las armas van en 5 columnas (3 filas).
- **Paneles de los pasos:** si lo de adentro no cabe bajo la isla, el panel sube lo justo, para que los botones de abajo siempre se vean.
- **Paso 3 con más de 4 equipos:** fichas de insectos y tarjetas más bajas.
- **"Munición":** así se llaman ahora la ventana y el botón. Los nombres tienen ancho fijo, así los − y + quedan en columna.
- **Selector:** dice "Hormiga kamikaze".
- **Luciérnaga:** sobre el rombo amarillo aparece un letrero "TNT" o "MINA". Lo ve solo su dueño:
  - en red, el equipo de ese computador;
  - con una sola persona en el PC, su equipo;
  - con varias personas en el mismo PC, el equipo del turno (en el turno de un bot, nadie).

## Capabilities

### Modified Capabilities

- `menu-inicio`: los pasos siempre caben en pantalla y el encabezado no se repite.
- `insectos`: la marca de la luciérnaga dice qué marca.

## Impact

- `menu.gd`, `selector_armas.gd`, `luz_luciernaga.gd` y `LEEME.md`.
