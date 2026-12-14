# Spec Delta

## Purpose

Que al apuntar el ataque aéreo se vea y se elija desde dónde viene el avión.

## ADDED Requirements

### Requirement: Rumbo del ataque aéreo
Al apuntar el ataque aéreo, el juego DEBE (MUST) mostrar sobre el terreno una flecha con el sentido de la pasada y la silueta del avión en el lado por donde entra, mostrar la zona desde arriba, y permitir girar el rumbo de a 15° con la rueda del mouse y de a 45° con el clic derecho.

#### Scenario: Girar con la rueda
- **WHEN** la persona apunta el aéreo y mueve la rueda un paso
- **THEN** la flecha y las marcas giran 15° y el arma no cambia

#### Scenario: Rumbo elegido
- **WHEN** la persona confirma con la flecha apuntando al este
- **THEN** el avión entra por el oeste y suelta las bombas de oeste a este

#### Scenario: Ayuda
- **WHEN** la persona está apuntando el aéreo
- **THEN** la pantalla dice cómo mover, girar y bombardear
