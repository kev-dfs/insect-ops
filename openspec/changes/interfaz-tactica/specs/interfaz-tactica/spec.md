## ADDED Requirements

### Requirement: Estilo común de paneles
Los menús, la pausa, la pantalla final y los ajustes DEBEN (MUST) usar el mismo panel: fondo oscuro, esquinas rectas, una franja amarilla arriba, un solo botón principal amarillo por pantalla y los demás botones con borde.

#### Scenario: Paso a paso
- **WHEN** se arma una partida nueva
- **THEN** cada pantalla dice en qué paso va ("PASO 1 DE 3", "PASO 2 DE 3", "PASO 3 DE 3")

### Requirement: Partida en pestañas
La pantalla "La partida" DEBE (MUST) separar sus opciones en las pestañas Armas, Reglas y Mapa y agua. Cada pestaña DEBE (MUST) mostrar un resumen de lo elegido.

#### Scenario: Cambiar de pestaña
- **WHEN** se toca la pestaña "Reglas"
- **THEN** se ven insectos por jugador, vida y segundos, y lo elegido en las otras pestañas se mantiene

### Requirement: Armas como fichas
Cada arma DEBE (MUST) verse como una ficha con su ícono y su nombre, encendida (amarilla) o apagada (gris), y se cambia con un clic.

#### Scenario: Apagar un arma
- **WHEN** se toca la ficha de la granada
- **THEN** queda gris y en la partida nadie puede usarla

### Requirement: Números con barra por tramos
Los valores que avanzan de a un paso fijo (insectos, vida y segundos) DEBEN (MUST) elegirse con una barra donde cada tramo vale lo mismo y se cuenta desde cero, que se puede tocar directo, con flechas a los lados. Los tramos hasta el mínimo, incluido, DEBEN (MUST) verse fijos, en amarillo oscuro, y no se pueden tocar. Los valores que no avanzan parejo (cuándo sube el agua) DEBEN (MUST) elegirse solo con flechas.

#### Scenario: Tocar un tramo
- **WHEN** se toca el sexto tramo de "Vida base" (de a 25)
- **THEN** la vida base queda en 150

#### Scenario: Bajo el mínimo
- **WHEN** se mira la barra de "Vida base", que no baja de 50
- **THEN** los dos primeros tramos (25 y 50) se ven siempre llenos en amarillo oscuro, y no responden al tocarlos

### Requirement: Ficha del turno con retrato
Durante la partida, abajo a la izquierda, DEBE (MUST) verse una tarjeta con una imagen fija del insecto que juega, su nombre con el color del jugador, una barra de vida con el número y su habilidad con la tecla Q y si ya se usó. En el turno de un bot DEBE (MUST) decir que juega el computador.

#### Scenario: Cambio de turno
- **WHEN** pasa el turno a otro insecto
- **THEN** la tarjeta muestra el nuevo retrato, nombre, vida y habilidad
