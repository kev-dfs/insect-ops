# Spec Delta

## Purpose

Define cómo se apura el final de una partida larga. Por ahora solo está decidido cómo se comporta el agua si se incluye.

## ADDED Requirements

### Requirement: El agua sube siguiendo el terreno
Si la partida usa agua que sube, el agua DEBE (MUST) avanzar desde el mar y entrar a una zona baja solo cuando haya un camino por donde llegar, no por el solo hecho de que la zona esté más abajo.

#### Scenario: Valle rodeado de cerros
- **WHEN** el nivel del mar sube sobre el fondo de un valle, pero sigue bajo el punto más bajo de los cerros que lo rodean
- **THEN** el valle sigue seco

#### Scenario: Rebalse
- **WHEN** el nivel del mar supera el punto más bajo del borde del valle
- **THEN** el agua entra por ahí e inunda el valle

#### Scenario: Muro roto
- **WHEN** una explosión o un túnel abre el borde bajo el nivel del mar
- **THEN** el agua entra al valle por la abertura

### Requirement: Cuándo sube
La partida DEBE (MUST) permitir elegir en segundos cuándo empieza a subir el agua (o nunca) y cada cuánto vuelve a subir, por defecto 600 y 60, y aplicar la subida al cambiar de turno.

#### Scenario: Prueba rápida
- **WHEN** se elige que suba a los 30 segundos, cada 10
- **THEN** el agua sube en el primer cambio de turno después de los 30 segundos

#### Scenario: Aviso
- **WHEN** falta un minuto, o la mitad si el plazo es menor a dos minutos
- **THEN** la pantalla avisa y muestra la cuenta regresiva

### Requirement: El agua elimina
Un insecto al que alcanza el agua DEBE (MUST) quedar eliminado, y los bots DEBEN (MUST) buscar altura cuando viene.

#### Scenario: Bot en la orilla
- **WHEN** la próxima subida lo va a alcanzar
- **THEN** camina hacia un lugar más alto antes de atacar

### Requirement: Aspecto del agua
El agua DEBE (MUST) verse con olas, colores según la cercanía a tierra y espuma en la orilla.

#### Scenario: Orilla
- **WHEN** el agua toca tierra
- **THEN** se ve más clara y con espuma que se mueve
