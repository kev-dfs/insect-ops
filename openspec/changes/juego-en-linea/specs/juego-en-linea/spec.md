## ADDED Requirements

### Requirement: Salas con código y clave
El juego DEBE (MUST) permitir crear una sala en línea con nombre, que entrega un código corto, y una clave opcional. Otros jugadores DEBEN (MUST) poder entrar con el código y la clave. La clave nunca DEBE (MUST) guardarse en texto plano.

#### Scenario: Invitar a un amigo
- **WHEN** el anfitrión crea la sala "Isla de Kevin" con clave
- **THEN** recibe un código como `HORMIGA-4821` y su amigo entra escribiendo ese código y la clave

#### Scenario: Clave equivocada
- **WHEN** alguien escribe mal la clave
- **THEN** no entra y se le avisa

### Requirement: El anfitrión manda
En una partida en línea, el anfitrión DEBE (MUST) fijar las reglas base y calcular la partida. Los invitados DEBEN (MUST) mandar solo sus acciones de turno y ver el mismo resultado que todos.

#### Scenario: Un invitado dispara
- **WHEN** un invitado dispara la bazuca en su turno
- **THEN** el anfitrión calcula la explosión y todos ven el mismo cráter y el mismo daño

### Requirement: Desconexión
Si un jugador se desconecta, un bot DEBE (MUST) tomar sus insectos hasta que vuelva.

#### Scenario: Se corta internet
- **WHEN** Azul se desconecta a mitad de la partida
- **THEN** aparece "Azul se desconectó: juega un bot" y la partida sigue
