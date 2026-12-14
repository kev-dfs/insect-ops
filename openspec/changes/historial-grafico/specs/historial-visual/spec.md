# Spec Delta

## Purpose

Define cómo se muestra lo que pasa en la partida: los avisos breves durante el juego y la ventana completa del historial.

## ADDED Requirements

### Requirement: Avisos breves
Durante la partida, el juego DEBE (MUST) mostrar arriba a la izquierda solo el daño, las bajas, los estallidos de TNT o minas y las subidas del agua, como filas cortas con íconos, de a lo más 4, que desaparecen a los 6 segundos.

#### Scenario: Daño con un arma
- **WHEN** la hormiga roja le quita 50 al escarabajo amarillo con la bazuca
- **THEN** aparece una fila con "Hormiga" en rojo, el ícono de la bazuca, "Escarabajo" en amarillo y "−50"

#### Scenario: Baja
- **WHEN** un insecto se ahoga
- **THEN** aparece una fila resaltada con el ícono de la gota

#### Scenario: Aviso menor
- **WHEN** un insecto usa su habilidad o un disparo no hiere a nadie
- **THEN** no aparece en los avisos, pero sí en la ventana completa

### Requirement: Ventana del historial
Con la tecla H, el juego DEBE (MUST) mostrar todo lo ocurrido agrupado por turno, con íconos, un resumen por jugador (daño hecho, daño recibido, bajas causadas) y filtros Todo, Daño, Bajas y por jugador.

#### Scenario: Filtrar bajas
- **WHEN** se elige el filtro "Bajas"
- **THEN** solo se ven los insectos que quedaron fuera, con quién y cómo

#### Scenario: Resumen
- **WHEN** se abre la ventana
- **THEN** arriba se ve, por jugador, cuánto daño hizo, cuánto recibió y cuántas bajas causó

### Requirement: Ayuda de controles
El juego DEBE (MUST) mostrar la ayuda de controles en los 2 primeros turnos de cada persona y después solo al presionar F1.

#### Scenario: Tercer turno
- **WHEN** una persona juega su tercer turno
- **THEN** la ayuda no se muestra hasta que presione F1
