## ADDED Requirements

### Requirement: Un solo estilo en el jardín

En el estilo jardín, los íconos, la bandera del ganador, la TNT y el mapa chico MUST dibujarse suaves, sin pixeles ni cubos, y el cielo MUST tener nubes y sol.

#### Scenario: Ver el selector de armas
- **WHEN** se abre el selector de armas
- **THEN** cada arma muestra un ícono suave con borde oscuro

### Requirement: El mar tiene vida

En el jardín, de vez en cuando MUST aparecer algo en el agua de afuera (pez, hoja, zapatero, gotas o pato), sin cambiar nada del juego.

#### Scenario: Esperar mirando el mar
- **WHEN** pasan unos segundos de partida
- **THEN** aparece algo en el agua y luego se va solo

### Requirement: Diez armas para elegir

La Escopeta, la Espina y Dejar TNT MUST NOT poder elegirse; la TNT MUST seguir pudiendo estar escondida en el mapa.

#### Scenario: Abrir el selector
- **WHEN** el jugador abre el selector o aprieta 1 a 5
- **THEN** solo aparecen las 10 armas y el ataque sin arma
