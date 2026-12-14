## ADDED Requirements

### Requirement: Pruebas de todo lo que llega de afuera
Las opciones de la partida que llegan del menú guardado o de la red DEBEN (MUST) revisarse antes de usarse, y cada revisión DEBE (MUST) tener una prueba automática.

#### Scenario: Un insecto que no existe
- **WHEN** las opciones traen un equipo con un insecto número 9 (hay 8)
- **THEN** la partida arma los equipos al azar y lo anota en la bitácora, sin caerse

### Requirement: Correr todas las pruebas
`PROBAR.bat` DEBE (MUST) correr todas las pruebas de `pruebas/`, también las nuevas, sin tener que agregarlas a mano.

#### Scenario: Prueba nueva
- **WHEN** se agrega `pruebas/probar_algo.gd`
- **THEN** `PROBAR.bat` la corre la próxima vez
