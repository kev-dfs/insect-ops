## ADDED Requirements

### Requirement: Fuerza de hormiga

La habilidad de la Hormiga MUST hacer que todo el daño de ese turno pegue el doble, y MUST terminar al cambiar de turno.

#### Scenario: Ataque con fuerza
- **WHEN** la Hormiga usa Q y luego golpea por 10
- **THEN** el rival pierde 20

### Requirement: Reglas en línea

En la Sala en línea el anfitrión MUST poder elegir armas, munición, vida, segundos por turno, cómo termina y la TNT escondida; los invitados MUST NOT poder cambiarlas.

#### Scenario: Invitado intenta cambiar
- **WHEN** un invitado pide otras reglas
- **THEN** la sala queda igual

### Requirement: Mapas sin rocas sueltas

Los mapas Llanura, Colinas, Valles y Nevado MUST generarse sin rocas sueltas.

#### Scenario: Colinas
- **WHEN** se genera un mapa Colinas
- **THEN** no hay columnas de piedra sobre el pasto
