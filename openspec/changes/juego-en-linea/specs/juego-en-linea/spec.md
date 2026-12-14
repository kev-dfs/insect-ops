## ADDED Requirements

### Requirement: Salas para jugar en línea
El juego DEBE (MUST) permitir que un anfitrión cree una partida en línea y que otros se unan. Antes de Steam se une con la dirección del anfitrión; en Steam, con una invitación o desde la sala (lobby) de Steam.

#### Scenario: Prueba con un amigo
- **WHEN** el anfitrión crea la partida y su amigo escribe su dirección en "Unirse"
- **THEN** los dos aparecen en la misma Sala

#### Scenario: Invitación en Steam
- **WHEN** el anfitrión invita a un amigo desde Steam
- **THEN** el amigo acepta y entra directo a la Sala

### Requirement: Versión para PC sin perder calidad
El juego DEBE (MUST) exportarse como programa de Windows con el mismo modo de dibujo que hoy (Forward+). No DEBE (MUST) rebajarse para correr en el navegador.

#### Scenario: Descargar desde itch.io
- **WHEN** un amigo descarga la versión de prueba desde la página privada de itch.io
- **THEN** el juego abre sin tener Godot instalado y se ve igual que al jugarlo desde Godot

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
