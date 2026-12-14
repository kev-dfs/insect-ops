## Context

Todo se dibuja por código, sin escenas ni temas de Godot. Ya existen `estilo.gd` (botones), `iconos.gd` (íconos pixelados) y la ventana de armas, que ya usa paneles oscuros con borde amarillo.

## Goals / Non-Goals

**Goals:** un estilo común, menos botones a la vista y una ficha de turno que se lea de un vistazo.

**Non-Goals:** cambiar opciones o reglas, usar un archivo de tema `.tres`, o sumar fuentes nuevas.

## Decisions

- **Piezas en `estilo.gd`.** Agrega `panel()`, `encabezado()`, `pestana()`, `ficha()` y `tramos()`. Así el menú, la pausa y los ajustes se ven iguales sin copiar código.
- **Colores.** Fondo `#101722` al 94 %, borde `#2c3a4c`, amarillo `#FFCC26` para lo activo y gris `#9aa4b8` para lo apagado. Esquinas de 4 px.
- **Pestañas sin recrear la pantalla.** Las tres pestañas se arman de una vez y solo se muestra una; así el recorrido automático y los nombres de los botones siguen igual. La pestaña abierta se recuerda mientras el juego siga abierto.
- **Barra por tramos.** Cada tramo vale lo mismo (el paso de la opción) y la barra cuenta desde cero, para que el largo lleno sea proporcional al valor. Los tramos bajo el mínimo se ven fijos y apagados. El tiempo del agua no avanza parejo, así que va solo con flechas. Las flechas chicas mantienen los nombres `_menos` y `_mas`.
- **Retrato en vivo.** La ficha usa un `SubViewport` con el mismo modelo del insecto que se ve en la elección. Se vuelve a armar solo cuando cambia el insecto activo.

## Risks / Trade-offs

- [Un `SubViewport` más por cuadro] → es chico (120 × 120) y solo uno.
- [Pestañas que esconden opciones] → la pestaña muestra un resumen (por ejemplo "6 de 8 armas"), para que se vea lo elegido sin abrirla.
