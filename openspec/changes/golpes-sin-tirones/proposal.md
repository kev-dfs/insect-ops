## Por qué

Jugando y lanzando todas las armas y habilidades (medido en una partida de verdad, RTX 3060 Ti, estilo jardín), casi todo golpe que quitaba vida daba un cuadro de ~40 ms, contra ~7 ms de uno normal: bazuca, mina, lanzallamas, metralleta, ataque aéreo, kamikaze, ramazo y golpe con el cuerpo.

## Qué cambia

- **El rojo del golpe sin rearmar materiales:** al insecto herido se le prendía y apagaba la emisión de todos sus materiales; cada cambio obligaba a rearmarlos (~35 ms al pegar y otra vez al apagarse). Ahora la emisión queda siempre prendida y solo cambia su fuerza (de 0 al rojo).
- **Números de daño preparados al empezar:** el primero obligaba a dibujar las letras (~9 ms); se dibujan un instante, invisibles, al empezar, junto con el abejorro.

Resultado: con las 11 armas y las habilidades, ningún cuadro pasa de 25 ms (antes 40 a 60 ms en cada golpe). Solo es dibujo: no cambia reglas ni azar.

## Impacto

`scripts/insecto_vista.gd`, `scripts/juego.gd`.
