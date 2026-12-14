## 0. Decisiones del dueño

- [x] 0.1 Plataforma: PC (Windows), destino Steam; itch.io para pruebas
- [x] 0.2 Sin servidor propio: Steam pone salas e invitaciones
- [ ] 0.3 Personas y bots mezclados; máximo de jugadores en línea

## 1. Versión 0.4: exportar

- [x] 1.1 `export_presets.cfg` para Windows (Forward+, ícono, versión)
- [x] 1.2 CI: armar el `.exe` en cada etiqueta y adjuntarlo al Release
- [x] 1.3 CI: subir a itch.io con `butler` si existe `BUTLER_API_KEY`
- [x] 1.4 Guía para crear la cuenta y la página de itch.io

## 2. Versión 0.5: base de red

- [x] 2.1 `red.gd`: crear y unirse a una partida con ENet; cambiar de tubería sin tocar el juego
- [ ] 2.2 La Sala en línea: acciones como mensajes validados por el anfitrión
- [x] 2.3 Separar la simulación (`paso` con su mando) de lo que lee teclado y cámara (`mando_local`); partida "a la par" con `partida_red.gd` y huella
- [x] 2.4 Partida entre dos ventanas en el mismo PC (`JUGAR_RED.bat`; prueba automática `probar_red.gd`)

## 3. Versión 0.6: pruebas con amigos

- [x] 3.1 Pantalla "Jugar en línea": crear o unirse con dirección y puerto (botón "En línea" del inicio; acepta "nombre:puerto", como el de playit.gg)
- [ ] 3.2 Reglas de solo lectura para invitados y votación de mapa en pantalla
- [ ] 3.3 Guía de red local virtual (Tailscale o ZeroTier)
- [x] 3.4 Entre casas sin tocar el router: el anfitrión usa un túnel UDP (playit.gg); guía en el LEEME
- [ ] 3.5 Probarlo el dueño con un amigo en otra casa

## 4. Versión 0.7: Steam

- [ ] 4.1 Registrar el juego (Steam Direct) y App ID propio
- [ ] 4.2 GodotSteam y `SteamMultiplayerPeer`
- [ ] 4.3 Salas e invitaciones de Steam
- [ ] 4.4 Desconexión: lo reemplaza un bot y puede volver
