## 1. Arreglado al tiro

- [x] 1.1 Selector de armas: descripción del ataque sin arma para los 8 insectos, con prueba
- [x] 1.2 `PROBAR.bat` corre todas las pruebas
- [x] 1.3 La mira se calcula una vez por paso
- [x] 1.4 `Insecto.mirada` como fuente única de hacia dónde mira

## 2. Rápido

- [x] 2.1 Quitar código que nadie usa
- [x] 2.2 `Estilo.legible` y `Estilo.GRIS` en todos lados
- [x] 2.3 Un solo `giro_hacia` y `boca` para juego y bot
- [x] 2.4 Números repetidos a `config.gd`; ayuda "1-8"
- [x] 2.5 Barra de armas, ficha y marcador: rearmar solo cuando cambia algo (con prueba en `probar_turnos`)

## 3. Por etapas

- [x] 3.1 Un solo "hay un ataque en curso": `_ocupado` → `_atacando` → `_algo_pasa`, cada uno sobre el anterior
- [x] 3.2 Persona y bot disparan por el mismo camino: `_ejecutar(arma, a, b)`; el bot traduce su orden con `_uso_del_bot`
  - [x] 3.2a Atacar y gastar el uso en una sola función, `Partida.atacar_con(arma)`, para persona y bot (antes cada arma lo hacía a mano y la bazuca y la metralleta no gastaban)
- [x] 3.3 Acumulador de daño común: `DanoJunto` para la ráfaga, el chorro y el bombardeo (antes, 3 copias del mismo patrón). Cada arma nueva (piña, gota, hormiga) ya trae su estado en su objeto de `armas.gd`
- [x] 3.4 Reglas que devuelven eventos: las armas de `armas.gd` ya devuelven `{heridos, borrados, escombros, tnt}` y `_mostrar_explosion` los muestra; las tres armas nuevas siguen ese camino. Lo que falta (que también la caída, el veneno y el agua pasen por ahí) queda para cuando se toquen
- [ ] 3.5 Reglas de la partida en un objeto, no en variables globales — se deja para después: toca casi todos los archivos y el juego en red, y hoy no hay un error que lo pida
- [x] 3.6 Partir las funciones más largas: `_crear_proyectil` (142 líneas) en 4 partes; las teclas de arma en una sola tabla `TECLAS_ARMA` (antes, copiadas en la entrada y en el selector); el clic del mouse en `_entrada_mouse`
