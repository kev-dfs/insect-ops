## ADDED Requirements

### Requirement: Zonas fijas de la pantalla
Cada parte de la pantalla de juego DEBE (MUST) ir en su zona: arriba al centro lo del turno (quién juega, reloj, objetivo), arriba a la izquierda los avisos, arriba a la derecha el marcador y abajo lo del insecto que juega (tarjeta, arma, radar). Dos partes NO DEBEN (MUST NOT) quedar una encima de otra.

#### Scenario: Misión con avisos
- **WHEN** en una misión aparecen avisos del historial mientras se ve el objetivo
- **THEN** los avisos salen arriba a la izquierda y el objetivo arriba al centro, sin taparse

### Requirement: Ayuda de teclas corta
La ayuda de teclas completa DEBE (MUST) verse sola en el primer turno de una persona desde que se abrió el juego (no en la historia ni el tutorial), y cuando se fija con F1. El resto del tiempo DEBE (MUST) ser una sola línea: "F1: controles".

#### Scenario: Segunda partida
- **WHEN** el jugador empieza su segunda partida del día
- **THEN** arriba a la izquierda solo se lee "F1: controles"

#### Scenario: Fijar la ayuda con F1
- **WHEN** el jugador aprieta F1
- **THEN** se ve la ayuda completa, y al apretarla otra vez vuelve a una línea

### Requirement: Radar discreto
El radar DEBE (MUST) medir 150 píxeles y verse al 75 % de opacidad, salvo al apuntar, cuando DEBE (MUST) verse entero.

#### Scenario: Apuntar la bazuca
- **WHEN** el jugador mantiene el clic para cargar la bazuca
- **THEN** el radar se ve sin transparencia

### Requirement: Se aparta cuando estorba
Si el insecto que juega o el punto de mira quedan debajo de un recuadro, ese recuadro DEBE (MUST) bajar a 30 % de opacidad hasta que deje de taparlos.

#### Scenario: Insecto bajo el marcador
- **WHEN** la cámara deja al insecto que juega detrás del marcador
- **THEN** el marcador se vuelve casi transparente y el insecto se ve

### Requirement: Pantalla limpia
El juego DEBE (MUST) tener el ajuste "Pantalla: completa / limpia". En "limpia", el marcador, la tarjeta y el radar DEBEN (MUST) ocultarse, y aparecer unos segundos al cambiar de turno (que es cuando sube el agua) y cuando hay daño o bajas. El juego DEBE (MUST) venir en "completa".

#### Scenario: Daño en pantalla limpia
- **WHEN** con "Pantalla: limpia" una bazuca le quita vida a un rival
- **THEN** el marcador aparece unos segundos con la vida nueva y vuelve a ocultarse

### Requirement: Ocultar todo un momento
Mientras se mantiene F2 apretada, la pantalla de juego NO DEBE (MUST NOT) mostrar ningún recuadro ni texto, solo la isla.

#### Scenario: Sacar una foto
- **WHEN** el jugador mantiene F2 apretada
- **THEN** se ve solo la isla; al soltarla vuelve todo
