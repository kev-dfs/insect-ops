## ADDED Requirements

### Requirement: La cámara muestra el efecto de tu ataque

Después de la retirada de un turno humano, la cámara MUST seguir los disparos que siguen en curso y mostrar dónde terminaron.

#### Scenario: Hormiga kamikaze en tu turno
- **WHEN** tiras la hormiga kamikaze y termina la retirada
- **THEN** la cámara la sigue y después muestra dónde explotó o cayó al agua

### Requirement: El lanzallamas muestra el daño mientras quema

El lanzallamas MUST quemar en pulsos donde el daño, el empujón, el sonido y el número de daño ocurren a la vez, y MUST mostrar el total al terminar.

#### Scenario: Quemar a un rival
- **WHEN** el chorro alcanza a un rival
- **THEN** en cada pulso suena, empuja y aparece un número chico con ese daño, y al final un número grande con el total
