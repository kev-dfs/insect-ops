## ADDED Requirements

### Requirement: Insectos nuevos
El juego DEBE (MUST) ofrecer, además de los 4 actuales, la termita (vida 90), la abeja (vida 70), la araña (vida 100) y la luciérnaga (vida 70). La vida está en porcentaje de la vida base, como en los demás.

#### Scenario: Elegir equipo
- **WHEN** una persona elige sus insectos
- **THEN** ve los 8 tipos en dos filas de 4 y puede elegir cualquiera

### Requirement: Roer de la termita
La termita DEBE (MUST) poder comerse hasta 6 bloques blandos (pasto, tierra, arena o madera) al frente, sin moverse, y recuperar 3 de vida por cada bloque de madera, con un máximo de 15 por turno.

#### Scenario: Pared de madera
- **WHEN** roe frente a 4 bloques de madera seguidos
- **THEN** los 4 desaparecen y recupera 12 de vida

#### Scenario: Piedra
- **WHEN** el primer bloque al frente es piedra, concreto o metal
- **THEN** no roe nada y la habilidad no se gasta

### Requirement: Vuelo rasante de la abeja
La abeja DEBE (MUST) poder avanzar en línea recta hasta 8 bloques hacia donde mira, sin bajar, aunque abajo haya agua. Si choca con un bloque, se detiene ahí.

#### Scenario: Cruzar agua
- **WHEN** usa el vuelo rasante sobre 6 bloques de agua hacia tierra
- **THEN** llega a la otra orilla sin caer al agua

### Requirement: Tela de la araña
La araña DEBE (MUST) poder lanzar un hilo hasta 10 bloques hacia donde apunta, engancharse al primer bloque que toque y tirarse hasta quedar al lado, sin daño por caída al llegar.

#### Scenario: Subir un muro
- **WHEN** apunta a lo alto de un muro de 5 bloques y usa la tela
- **THEN** queda arriba del muro

#### Scenario: Nada a la vista
- **WHEN** no hay ningún bloque a menos de 10 bloques en la mira
- **THEN** la habilidad no se activa y no se gasta

### Requirement: Destello de la luciérnaga
La luciérnaga DEBE (MUST) poder encandilar a los rivales que estén a menos de 8 bloques y la vean. El próximo turno de un rival encandilado dura 10 segundos menos, pero nunca menos de 5.

#### Scenario: Detrás de un muro
- **WHEN** un rival está a 5 bloques pero detrás de un muro
- **THEN** no queda encandilado

### Requirement: Luciérnaga que ilumina
Mientras la luciérnaga siga en juego, las minas y la TNT escondida que estén a menos de 10 bloques de ella DEBEN (MUST) verse marcadas.

#### Scenario: TNT enterrada cerca
- **WHEN** hay TNT enterrada a 6 bloques de la luciérnaga
- **THEN** se ve un marcador sobre ese bloque

### Requirement: Efectos de varios turnos
Un insecto DEBE (MUST) poder quedar envenenado (pierde 5 al empezar cada uno de sus próximos 3 turnos), pegado (en su próximo turno no camina ni salta) o encandilado (su próximo turno es más corto). Cada efecto DEBE (MUST) verse sobre el insecto y en la tarjeta del turno, y quedar en el historial.

#### Scenario: Veneno que se renueva
- **WHEN** un insecto envenenado con 1 turno restante recibe otro aguijón
- **THEN** vuelve a tener 3 turnos de veneno, no 4

#### Scenario: Pegado
- **WHEN** empieza el turno de un insecto pegado
- **THEN** puede apuntar, disparar y usar su habilidad, pero no caminar ni saltar, y al terminar ese turno se despega
