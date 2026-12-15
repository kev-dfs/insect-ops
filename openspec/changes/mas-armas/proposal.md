## Why

Se pidió:
- una propuesta de más armamento;
- una ventana para definir cuántas veces se puede usar cada arma en una partida personalizada (por ejemplo, solo ataque aéreo e infinito);
- revisar que el daño de cada arma tenga sentido con lo que es.

### Revisión de daños

| Arma | Daño | ¿Tiene sentido? |
|---|---|---|
| Bazuca | 50 con impacto directo, alcance 3 | Sí: el arma de base. |
| Metralleta | 2 × 30 balas (60 si entran todas) | Sí: con la dispersión rara vez entran todas. |
| TNT | **40** | **No:** se deja a mano, hay pocas y es arriesgada, pero pegaba menos que la bazuca, que es sin límite. **Sube a 55.** |
| Granada | 45 | Sí: algo menos que la bazuca a cambio de rebotar y pasar por arriba. |
| Escopeta | 2 × 25 | Sí: los dos tiros juntos valen una bazuca, pero de cerca. |
| Mina | 45 | Sí: menos que la TNT. |
| Lanzallamas | 35 en total, más el fuego | Sí. |
| Ataque aéreo | 35 por bomba, a lo más 60 a uno | Sí: hay uno solo. |
| Ataques sin arma | 10 a 35 | Sí: cada uno con su efecto. |

### Propuesta de armas (en orden de qué tan bien calzan con el juego)

1. **Espina** (hecha): un tiro recto y certero de 35 hasta 40 bloques.
   - No explota ni rompe: premia la puntería y la vista despejada.
   - Llena el hueco entre la escopeta (cerca) y la bazuca (con curva).
2. **Ramazo** (hecho): un palo al rival pegado. Quita 15, pero lo lanza lejos y alto.
   - La forma de botar al agua para cualquier insecto, no solo el saltamontes.
3. **Piña** (propuesta): una granada que al estallar suelta 5 semillas que explotan chico (15 cada una).
4. **Gota de rocío** (propuesta): una bomba de agua que no daña pero empuja fuerte y apaga el fuego.
5. **Hormiga kamikaze** (propuesta): una hormiguita que camina sola en línea recta y explota al chocar.

Las 3 últimas quedan para otra vez: necesitan proyectiles nuevos y que los bots aprendan a usarlas.

## What Changes

- **Espina (tecla 9)** y **Ramazo (tecla 0)**, con ícono, arma en la mano, descripción en el selector y frases en el historial.
- **Usos normales:** Espina 3, Ramazo 2.
- **TNT:** de 40 a 55 de daño.
- **Ventana "Cantidad de cada arma…"** en "La partida" → Armas:
  - − y + por arma: 1, 2, 3, 4, 5, 6, 8, 10 o ∞;
  - botones "Todo ∞", "Como siempre" y "Listo";
  - las fichas de arma muestran sus usos ("activa · 3", "activa · ∞").
- Las cantidades viajan en las opciones de la partida (también en línea) y se validan; una cantidad que no sirve vuelve a la normal.
- Lo guardado de versiones anteriores (8 armas) se completa con las nuevas encendidas.
- El selector de armas pasa a 11 casillas en 4 columnas; con más de 5 usos se ven en número ("7 de 10").

## Capabilities

### New Capabilities

### Modified Capabilities

- `armas`: Espina, Ramazo, cantidad de usos elegible y TNT más fuerte.

## Impact

- `armas.gd`, `config.gd`, `iconos.gd`, `insecto_vista.gd`, `selector_armas.gd`, `juego.gd`, `menu.gd`, `principal.gd`, `historia.gd`, `registro.gd`.
- Pruebas en `probar_arsenal` (nuevas armas y daños con sentido) y `probar_principal` (cantidades).
