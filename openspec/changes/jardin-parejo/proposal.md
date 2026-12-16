## Why

La revisión experta mostró dos estilos mezclados: el terreno del jardín es suave, pero los íconos, el retrato, la bandera, los papelitos, la TNT y el mapa chico seguían pixelados o de cubos. El cielo era un fondo beige plano y el mar no tenía vida. Además había armas que se pisaban.

## What Changes

- Íconos dibujados como SVG suaves (iconos.gd), en partida y menús.
- Cielo con degradé, sol y nubes que se mueven (cielo.gdshader).
- Vida en el mar: pez, hoja, zapatero, gotas y pato (vida_mar.gd), solo dibujo.
- Jardín: TNT como racimo de bayas, bandera de tela con tallo y pétalos, radar suave, retrato a mayor resolución.
- Escopeta, Espina y Dejar TNT dejan de elegirse (Config.RETIRADAS); la TNT sigue en el mapa. Historia ajustada.

## Impact

- scripts: iconos, cielo.gdshader, escenario, vida_mar, agua_vista, conquista, jardin_vista, radar, ficha_turno, reacciones, estadisticas_vista, menu, selector_armas, config, sala_red, misiones, sonidos, principal.
- Pruebas de arsenal, bot, tnt, turnos, tutorial, bitácora y jardín; LEEME y CHANGELOG.
