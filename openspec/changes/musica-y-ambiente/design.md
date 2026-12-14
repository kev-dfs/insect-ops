## Decisions

- **Síntesis propia, como los efectos.** Cada tema se escribe como datos: tempo, un acorde por compás y 8 corcheas de melodía por compás. Se arma sumando notas en un buffer:
  - melodía: pulso al 25 %, con un vibrato suave;
  - bajo: triángulo;
  - acordes: seno suave;
  - batería: bombo de seno que baja, caja de ruido y platillo de ruido agudo.
  Al final se normaliza al pico.
- **En otro hilo.** Cada tema tarda cerca de 1 segundo en armarse. `WorkerThreadPool` los arma al partir y los entrega con `call_deferred`. Si se pide un tema que aún no está listo, suena apenas llega.
- **Dos reproductores** para pasar de un tema a otro: el nuevo parte en -40 dB y sube, y el viejo baja hasta apagarse. La música va 9 dB bajo los efectos.
- **Volumen aparte.** `volumen_musica` se guarda en `ajustes.cfg` junto al volumen general. El general sigue mandando sobre todo.

## Risks / Trade-offs

- [Música repetitiva en partidas largas] → por eso el tema de la partida es más calmado y el de tensión cambia el ánimo cuando sube el agua.
