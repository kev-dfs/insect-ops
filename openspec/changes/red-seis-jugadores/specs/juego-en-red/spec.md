## ADDED Requirements

### Requirement: Máximo de 6 jugadores en línea

Una partida en línea MUST admitir como máximo 6 jugadores en total, contando al anfitrión, las personas invitadas y los bots.

#### Scenario: Entra un séptimo
- **WHEN** ya hay 6 personas en la partida y otra intenta unirse
- **THEN** no entra y ve un aviso de que la partida puede estar llena

#### Scenario: Bots con sala casi llena
- **WHEN** hay 4 personas y el anfitrión pide 3 bots
- **THEN** juegan solo 2 bots
