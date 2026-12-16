## ADDED Requirements

### Requirement: Mismas pantallas en línea y en local

La partida en línea MUST armarse con las mismas pantallas de Nueva partida (jugadores, reglas, insectos y batalla), más un paso para votar el mapa.

#### Scenario: Persona que se conecta
- **WHEN** alguien se une a la partida
- **THEN** aparece como una tarjeta más en "¿Quiénes juegan?", con su nombre y un color libre

### Requirement: Cada uno toca solo lo suyo

El anfitrión MUST llevar los pasos, las reglas y los bots; cada persona MUST poder cambiar solo su color, su voto y su equipo.

#### Scenario: Invitado intenta cambiar reglas
- **WHEN** un invitado pide otra partida o cambiar de paso
- **THEN** la sala queda igual
