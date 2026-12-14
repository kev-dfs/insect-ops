## Why

Insect Ops tiene 4 insectos: Libélula, Saltamontes, Hormiga y Escarabajo. Desde el prototipo quedaron pendientes otros 4 (Termita, Abeja, Araña y Luciérnaga), pero nunca se escribió cómo serían. Con 8 hay más formas de armar el equipo y más jugadas distintas en la isla de cubos.

## What Changes

Cuatro insectos nuevos, cada uno con su vida, su habilidad (Q, una vez por turno, antes de atacar) y su ataque sin arma (F):

| Insecto | Vida | Habilidad (Q) | Ataque sin arma (F) | Lo que lo hace distinto |
|---|---|---|---|---|
| **Termita** | 90 | **Roer:** se come hasta 6 bloques blandos (pasto, tierra, arena, madera) al frente, sin moverse. Por cada bloque de madera recupera 3 de vida (máximo 15 por turno). | **Mordisco** (20): además triza los bloques que tiene el rival alrededor. | Abre refugios y casas de madera desde lejos, y se cura en el mapa Pueblo. |
| **Abeja** | 70 | **Vuelo rasante:** avanza en línea recta hasta 8 bloques hacia donde mira, a la altura que está, aunque abajo haya agua. | **Aguijón** (10 + **veneno**): el rival pierde 5 al empezar cada uno de sus próximos 3 turnos (25 en total). El veneno no se suma: si ya tiene, se renueva. | Daño que sigue después del turno; cruza agua. |
| **Araña** | 100 | **Tela:** lanza un hilo de hasta 10 bloques a un bloque y se tira hasta ahí, también hacia arriba (para trepar muros). | **Atrapar** (15): el rival queda **pegado** en su próximo turno: puede apuntar, disparar y usar su habilidad, pero no caminar ni saltar. | Sube a lugares altos sin volar, y deja quieto a un rival. |
| **Luciérnaga** | 70 | **Destello:** los rivales a menos de 8 bloques que la ven quedan **encandilados**: su próximo turno dura 10 segundos menos. | **Chispazo** (20): prende fuego a la madera que esté a 2 bloques del rival. | Muestra siempre las minas y la TNT escondida que tiene a menos de 10 bloques. |

Además:
- Los efectos que duran más de un turno (veneno, pegado, encandilado) se ven sobre el insecto y en su tarjeta del turno.
- La elección de insectos muestra los 8 en **dos filas de 4**.
- El bot sabe usar cada habilidad y ataque nuevo.
- Cada ataque y efecto tiene su ícono en el historial.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `insectos`: cuatro tipos nuevos con su vida y su habilidad, y efectos que duran varios turnos.
- `armas`: cuatro ataques sin arma nuevos.

## Impact

`config.gd` (tipos, vida, nombres, números), `insecto.gd` (habilidades y efectos), `armas.gd` (ataques sin arma), `insecto_vista.gd` (4 modelos de cubos nuevos), `bot.gd`, `juego.gd` (turno más corto, veneno, pegado), `menu.gd` (dos filas), `iconos.gd`, `ficha_turno.gd`, `registro.gd`, pruebas y LEEME.

Las partidas guardadas no existen, así que no hay nada que migrar. Los números son una primera propuesta: se ajustan al probar.
