## ADDED Requirements

### Requirement: Marca del ataque aéreo
Al apuntar el ataque aéreo, cada bomba DEBE (MUST) mostrar sobre el terreno su zona de daño real (un círculo del tamaño de su alcance) y el punto donde cae. El sentido de la pasada DEBE (MUST) verse con flechitas chicas que avanzan por la línea de las bombas.

#### Scenario: Apuntar
- **WHEN** se elige el ataque aéreo
- **THEN** se ven 5 círculos rojos transparentes en línea y flechitas blancas que avanzan hacia donde va el avión

### Requirement: Número de daño completo
El número de daño y el historial DEBEN (MUST) mostrar el daño completo del golpe, aunque la vida del insecto no baje de 0. A un insecto que ya quedó fuera no se le DEBE (MUST) sumar más daño.

#### Scenario: Golpe grande a un insecto débil
- **WHEN** una bomba de 35 le pega a un insecto con 1 de vida
- **THEN** aparece "-35" y su vida queda en 0

### Requirement: Explosión al terminar el ataque
Un insecto que queda fuera DEBE (MUST) esperar en pie hasta que termine el ataque en curso, y recién ahí explotar.

#### Scenario: Ráfaga de metralleta
- **WHEN** la ráfaga deja a un insecto en 0 a mitad de camino
- **THEN** la ráfaga sigue hasta el final y después el insecto explota
