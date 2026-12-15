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
- [ ] 3.3 Estado de cada arma en su objeto y acumulador de daño común
- [ ] 3.4 Reglas que devuelven eventos; una función que los muestra
- [ ] 3.5 Reglas de la partida en un objeto, no en variables globales
- [ ] 3.6 Partir las funciones más largas
