## ADDED Requirements

### Requirement: Los golpes se sienten

Cada explosión y cada daño MUST hacer temblar la cámara según su fuerza, salvo que el temblor esté apagado en Ajustes. Un daño de 10 o más MUST congelar la partida un instante y una baja MUST tener su sonido y un momento de cámara lenta, ambos solo cuando la partida no es en línea. Nada de esto MUST cambiar el resultado de la simulación.

#### Scenario: En línea no se congela

- **WHEN** en una partida en línea un insecto recibe 50 de daño
- **THEN** la cámara tiembla pero la partida no se detiene

#### Scenario: La cámara lenta termina

- **WHEN** un insecto queda fuera en una partida local
- **THEN** el juego va más lento un momento y después vuelve solo a su velocidad de antes

#### Scenario: Temblor apagado

- **WHEN** en Ajustes el temblor de cámara está en "no"
- **THEN** la cámara no tiembla con las explosiones
