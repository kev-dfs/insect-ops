## ADDED Requirements

### Requirement: Música según el momento
El juego DEBE (MUST) tocar música hecha por código: un tema en el menú, otro en la partida y uno de tensión desde que el agua empieza a subir. Al cambiar de tema, el anterior DEBE (MUST) bajar de a poco mientras sube el nuevo.

#### Scenario: Del menú a la partida
- **WHEN** empieza una partida
- **THEN** el tema del menú se apaga de a poco y sube el de la partida

#### Scenario: Sube el agua
- **WHEN** el agua sube por primera vez
- **THEN** pasa al tema de tensión

### Requirement: Fanfarria al ganar
Al terminar la partida la música DEBE (MUST) callarse. Si hay ganador, DEBE (MUST) sonar una fanfarria.

#### Scenario: Conquista
- **WHEN** gana un jugador
- **THEN** se calla la música y suena la fanfarria

### Requirement: Volumen de la música
Ajustes DEBE (MUST) tener una barra de "Música" de 0 a 100, aparte del volumen general, que quede guardada. Con 0 no se oye música, pero sí los efectos.

#### Scenario: Música apagada
- **WHEN** la barra de Música está en 0
- **THEN** no suena música y los efectos se siguen oyendo

### Requirement: Ambiente
De fondo DEBE (MUST) oírse el mar, bajito y sin cortes.

#### Scenario: En la partida
- **WHEN** se juega
- **THEN** se oyen olas suaves de fondo
