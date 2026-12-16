## ADDED Requirements

### Requirement: La página de mapa y agua no cambia de tamaño

Cambiar "Cómo termina" MUST cambiar solo las filas que dependen de esa opción, sin mover ni agrandar el resto.

#### Scenario: Pasar de agua a nada
- **WHEN** el jugador cambia "Cómo termina" de "Sube el agua" a "Muerte súbita" y a "Nada"
- **THEN** la página, el mapa de ejemplo y las filas de arriba quedan del mismo tamaño y en el mismo lugar
