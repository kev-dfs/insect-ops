## ADDED Requirements

### Requirement: Nombres largos sin cortes
Los textos con el nombre de un jugador en línea NO DEBEN (MUST NOT) quedar cortados ni tapar otras partes de la pantalla, con nombres de hasta 12 letras y cualquier color.

#### Scenario: Final de la partida
- **WHEN** gana "Maximiliano1 (Turquesa)"
- **THEN** el título del panel final se lee completo, en dos líneas
