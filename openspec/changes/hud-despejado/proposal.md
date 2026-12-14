## Why

Con cada versión la pantalla de juego sumó un recuadro: ayuda de teclas, marcador, radar, tarjeta del insecto, arma elegida, avisos del historial y ahora el objetivo de las misiones. Cada uno sirve, pero juntos tapan cerca de un quinto de la pantalla y la isla se ve cada vez menos. El dueño pidió que el juego se vea más **sin perder la información**.

La idea de fondo: **cada dato aparece cuando sirve y se achica cuando no**. Nada se borra; solo cambia cuándo y cuánto se ve.

## What Changes

### Hoy (en una pantalla de 1280 × 720)

| Parte | Dónde | Tamaño aprox. | Cuándo se ve |
|---|---|---|---|
| Ayuda de teclas | Arriba a la izquierda | 380 × 150 (6 líneas) | Los 2 primeros turnos, o con F1 |
| Avisos del historial | Arriba a la izquierda, bajo la ayuda | hasta 4 líneas | 6 segundos cada uno |
| Turno y reloj | Arriba al centro | texto | Siempre |
| Objetivo de la misión | Arriba al centro, bajo el reloj | 1 línea (+3 un momento) | En la historia (ya achicado) |
| Marcador | Arriba a la derecha | 290 × 100 | Siempre |
| Tarjeta del insecto | Abajo a la izquierda | 270 × 105 | Siempre |
| Arma elegida | Abajo al centro | 250 × 55 | En tu turno |
| Radar | Abajo a la derecha | 210 × 210 | Siempre |

Suman unos 170.000 píxeles: **casi el 19 % de la pantalla**, sin contar el texto.

### Propuesta

1. **Cada parte tiene su lugar fijo** (regla para lo que venga):
   - Arriba al centro: lo del turno (quién juega, reloj, objetivo).
   - Arriba a la izquierda: avisos que pasan solos.
   - Arriba a la derecha: el marcador.
   - Abajo: lo del insecto que juega (tarjeta, arma, radar).
   - Algo nuevo entra en una de esas zonas o reemplaza algo; no se agregan recuadros sueltos.

2. **Ayuda de teclas más corta.**
   - Completa solo en el **primer turno de la primera partida** del día, y siempre que se mantenga **F1** apretada.
   - El resto del tiempo, una línea: "F1: controles".
   - En la historia y el tutorial parte en una línea, porque los diálogos y la lista ya enseñan.
   - El ataque aéreo sigue mostrando su ayuda propia mientras se apunta (es corta y hace falta).

3. **Radar más chico y transparente.**
   - De 210 a 150 píxeles y al 75 % de opacidad. Al apuntar se ve entero (es cuando más sirve).
   - El mapa completo sigue con M.

4. **Tarjeta del insecto compacta.**
   - Una fila: retrato chico, nombre y barra de vida.
   - La habilidad (Q) aparece como un ícono a la derecha, que se apaga al usarla. El texto largo de la habilidad sale solo en los 2 primeros turnos de cada insecto.

5. **Marcador más bajo.**
   - Tiempo de partida y agua en una sola línea arriba de los equipos.
   - Se oculta durante la celebración y con el panel final (ahí ya está el resultado).

6. **Se aparta cuando estorba.**
   - Si el insecto que juega o el punto donde se apunta queda debajo de un recuadro, ese recuadro baja a 30 % de opacidad hasta que deja de taparlo.

7. **Ajuste "Pantalla: completa / limpia"** en Ajustes.
   - **Completa:** como queda con los puntos 2 a 6.
   - **Limpia:** solo turno, reloj, arma elegida y avisos. El marcador, la tarjeta y el radar aparecen un momento al cambiar de turno y cuando pasa algo (daño, bajas, agua). Para jugadores con experiencia o para grabar.
   - **F2** oculta todo un momento, para sacar fotos o mirar la isla.

Con 2 a 6, lo tapado baja a cerca del **8 %** de la pantalla; en "limpia", a menos del 3 % casi todo el tiempo.

### Fuera de esta propuesta

- El objetivo de las misiones ya se achicó (modo historia, parte 1).
- Tamaño del texto: se mantiene (mínimo 12 px, que además pide Steam Deck; ver `funciones-steam`).

## Capabilities

### New Capabilities

- `pantalla-de-juego`: qué se ve en la pantalla durante la partida, dónde va cada parte y cuándo se achica o se oculta.

### Modified Capabilities

Ninguna en sus reglas de juego. Cambian solo cómo se ven la ayuda, el radar, la tarjeta y el marcador.

## Impact

- `scripts/juego.gd` (ayuda de teclas, F1 y F2, quién tapa a quién), `radar.gd`, `ficha_turno.gd`, `marcador.gd`, `ajustes.gd` (nuevo ajuste, guardado en `user://ajustes.cfg`).
- Las pruebas de recorrido de pantalla (`recorrido.gd`, `--captura-menu`) sacan fotos nuevas para comparar antes y después.
- **Coordinar con la sesión que está programando `juego.gd`**: conviene hacerlo cuando no haya otro cambio abierto en ese archivo.
