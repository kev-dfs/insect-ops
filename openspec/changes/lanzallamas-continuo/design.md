## Context

`Armas.lanzallamas()` calcula todo de una vez y `juego._lanzar_llamas()` termina el disparo en el mismo cuadro. La metralleta ya tiene un disparo que dura (`Armas.Rafaga`) durante el cual se puede corregir la puntería; el lanzallamas puede seguir ese mismo camino.

## Decisions

- **Tramos de 0,1 s durante 3 s** (30 tramos). En cada tramo se revisa quién está en la llama, se le suma su parte de daño y se le da un empujón chico. Valores en `config.gd`: `LLAMA_DURACION = 3.0`, `LLAMA_DANO = 35` (total por insecto), `LLAMA_EMPUJE = 1.2` (velocidad horizontal por tramo, con tope).
- **El daño se acumula en decimales y se aplica en enteros**, para que el total sea exactamente 35 al que aguanta todo el chorro.
- **Empuje horizontal, sin subirlo**: el insecto se corre hacia afuera; si hay agua detrás, puede caer (es parte del juego).
- **Se puede apuntar durante el chorro** con el mouse; no se puede caminar ni cambiar de arma.
- **La llama visual** son cubos que nacen en la boca del arma, avanzan con la dirección de ese momento, crecen y cambian de amarillo a naranjo a rojo y se apagan. Se cortan donde la llama choca con un bloque (mismo rayo que el daño), para no mostrar fuego atravesando paredes.
- **El escarabajo con el caparazón cerrado** recibe la mitad, igual que con las otras armas.
- **El turno espera a que termine el chorro**, como espera a la ráfaga.

## Risks / Trade-offs

- Repartir el daño puede hacerlo más débil si el rival se escapa → Es lo esperado: el lanzallamas premia acercarse y acorralar.
- Más partículas por cuadro → Tope de cubos vivos de la llama (unos 150).
