## Context

`juego.gd` guarda el rumbo en `_rumbo_aereo` (parte igual a la cámara) y lo gira de a 45° con el clic derecho. `_dibujar_marcas()` pone 5 cubos en los puntos de caída. Mientras se apunta, la rueda cambia de arma.

## Decisions

- **Flecha hecha de cubos planos** sobre el terreno (siguiendo la altura de cada columna), del color del jugador, con punta en el sentido de la pasada y que parpadea suave. Así combina con el estilo de cubos del juego.
- **Silueta del avión** (el mismo modelo del ataque, a escala chica y transparente) unos bloques antes de la primera marca, mirando hacia la flecha.
- **La rueda gira el rumbo de a 15° mientras se apunta el aéreo** y no cambia de arma. Para cambiar de arma en ese momento están las teclas 1 a 8, F y el selector (Tab).
- **Cámara alta**: al apuntar el aéreo, la cámara pasa suave a una vista inclinada desde arriba, centrada en la marca, y vuelve a la normal al disparar o cambiar de arma.
- **Ayuda en pantalla** solo mientras se apunta el aéreo.

## Risks / Trade-offs

- Quitarle a la rueda el cambio de arma en ese momento → Solo mientras se apunta el aéreo, y el aviso lo explica.
