# Investigación: Steam, dominio público e insectos reales

Búsquedas hechas el 2026-12-14. Lo marcado "sin confirmar" no se encontró en una fuente oficial y hay que revisarlo antes de programar.

## 1. Funciones de Steam

| Tema | Lo que se confirmó | Fuente |
|---|---|---|
| Remote Play Together | Los juegos con multijugador local quedan incluidos solos (el desarrollador puede salirse). No necesita código de red. Solo el anfitrión compra el juego. Valve soporta oficialmente hasta 4 jugadores. Los invitados pueden entrar con un enlace, incluso sin cuenta de Steam. Hay una casilla en la página de la tienda | https://partner.steamgames.com/doc/features/remoteplay · https://www.pcgamer.com/steams-remote-play-together-will-introduce-online-support-for-all-local-multiplayer-games · https://pcgamer.com/steam-remote-play-together-now-works-with-people-who-dont-have-steam |
| Remote Play: mouse y teclado de los invitados | **Sin confirmar** el detalle para mouse; hay que probarlo | — |
| Logros | Se crean en el sitio de Steamworks. Pueden ser ocultos (no se ven en el perfil hasta ganarlos). Steam muestra el % global de jugadores que tiene cada uno | https://partner.steamgames.com/doc/features/achievements · https://partner.steamgames.com/doc/features/achievements/ach_guide · https://partner.steamgames.com/doc/api/ISteamUserStats |
| Tablas de puntaje | Tablas globales y de amigos, en el juego y en la página de la comunidad. Pedidos "global", "alrededor del jugador" y "amigos" | https://partner.steamgames.com/doc/features/leaderboards · https://partner.steamgames.com/doc/api/ISteamUserStats · https://wiki.facepunch.com/steamworks/Data.Leaderboard.GetScoresFromFriendsAsync |
| Steam Cloud | Auto-Cloud no necesita cambios en el código: se indica qué carpetas copiar. Primero hay que fijar cuota de bytes y número de archivos por usuario, o no sincroniza | https://partner.steamgames.com/doc/features/cloud · https://www.gamedeveloper.com/game-platforms/quick-guide-to-steam-cloud-saves |
| Rich Presence | El texto visible sale de un archivo de traducciones subido a Steamworks; el juego elige la frase con la clave `steam_display` y rellena los datos. Sin ese archivo no se ve nada | https://partner.steamgames.com/doc/features/enhancedrichpresence |
| Steam Playtest | Gratis. Es una app "hija" separada: no suma horas al juego principal y no tiene reseñas. Se pide entrar desde la página del juego, que se puede seguir agregando a deseados. Para pruebas secretas de un juego sin anunciar, Steam recomienda claves del juego principal | https://partner.steamgames.com/doc/features/playtest · https://www.engadget.com/steam-playtest-beta-043428799.html |
| Timeline / Grabación | La grabación funciona sin hacer nada; con unas llamadas (`ISteamTimeline`) el juego agrega marcas e íconos. Hay una casilla "Steam Timeline" en la página de la tienda | https://partner.steamgames.com/doc/features/timeline · https://partner.steamgames.com/doc/api/ISteamTimeline |
| Steam Deck | Para "Verificado": todo se maneja con los controles físicos; los botones en pantalla deben ser los del Deck o de Xbox; no mostrar teclas de teclado si no se usa; teclado en pantalla para escribir; texto mínimo 9 px (se recomienda 12 px). Lo verificado en Deck queda verificado en Steam Machine | https://partner.steamgames.com/doc/steamdeck/compat · https://partner.steamgames.com/doc/steamdeck/recommendations |
| Workshop | Se usa la interfaz `ISteamUGC` (crear, subir, suscribirse, leer la carpeta instalada). Requiere configurar cuotas de Steam Cloud | https://partner.steamgames.com/doc/features/workshop · https://partner.steamgames.com/doc/features/workshop/implementation |
| GodotSteam | Existe versión GDExtension para Godot 4 con logros, estadísticas, tablas, Rich Presence y salas. Mucho ejemplo en internet es de Godot 3 (no sirve tal cual). **Sin confirmar** la versión exacta compatible con Godot 4.7.2 | https://github.com/GodotSteam/GodotSteam · https://store.godotengine.org/asset/godotsteam/godotsteam-gdextension/ |

## 2. Dominio público (para el modo historia)

En Chile y la Unión Europea, una obra pasa a dominio público 70 años después de la muerte del autor (en Chile, Ley 17.336; dato general, no buscado en esta sesión). Las **traducciones** tienen su propio plazo, según la muerte del traductor. Las **ideas, hechos y personajes genéricos** (una cigarra floja, una hormiga trabajadora) nunca tienen dueño: lo protegido es el texto.

| Obra | Autor y fecha | Estado | Fuente |
|---|---|---|---|
| *Ze života hmyzu* ("La vida de los insectos"), obra de teatro | Karel Čapek (m. 1938) y Josef Čapek (m. 1945), 1922 | Original checo: libre en EE. UU. (publicado antes de 1931) y en países de vida + 70 (Josef murió en 1945, así que libre desde 2016). La traducción inglesa de Paul Selver (m. 1970) sigue protegida fuera de EE. UU. Las traducciones al español pueden estar protegidas: traducir desde el checo o solo tomar la idea | https://en.wikipedia.org/wiki/Pictures_from_the_Insects%27_Life · https://gutenberg.org/ebooks/61420 · https://en.wikisource.org/wiki/Author:Karel_%C4%8Capek |
| *La Vie des abeilles* ("La vida de las abejas") | Maurice Maeterlinck (m. 1949), 1901 | Original francés libre en EE. UU. y en vida + 70 desde 2020. Traducción inglesa de Alfred Sutro en Gutenberg, libre en EE. UU. | https://gutenberg.org/ebooks/4511 · https://gutenberg.org/ebooks/38527 |
| *Souvenirs entomologiques* ("Recuerdos entomológicos") | Jean-Henri Fabre (m. 1915), 1879–1907 | Original francés libre en todas partes. Varias traducciones en Gutenberg | https://gutenberg.org/ebooks/79314 · https://www.gutenberg.org/ebooks/16825 · https://gutenberg.org/ebooks/68186 |
| "La cigarra y la hormiga" | Esopo; La Fontaine (1668); Samaniego (1781) | Libre: siglos de antigüedad | Conocimiento general |

Dato útil (confirmado): en la serie V de los *Souvenirs*, el capítulo "La fable de la Cigale et la Fourmi" dice que la fábula está al revés. La cigarra perfora la corteza y toma savia; las hormigas llegan a quitársela, tironeándola. Para Fabre, la que pide y roba es la hormiga y la que comparte es la cigarra. Fuentes: https://fr.wikisource.org/wiki/Souvenirs_entomologiques/S%C3%A9rie_5/Chapitre_21 · https://gutenberg.org/ebooks/66650 (*The Life of the Grasshopper*, traducción inglesa).

## 3. Hechos reales de insectos

| Hecho | Detalle | Fuente |
|---|---|---|
| Supercolonia de hormiga argentina en Europa | Nidos conectados por al menos 6.000 km de costa (Italia a Portugal). Dos supercolonias: la "principal" y la "catalana". Al enfrentarse, en 98 % de las pruebas (235 de 241) las obreras peleaban hasta morir; dentro de una misma supercolonia nunca hubo peleas | https://pmc.ncbi.nlm.nih.gov/articles/PMC122904/ · https://www.sciencenews.org/article/european-union-ants-supercolony-reigns-italy-portugal |
| Guerra en California | La "Very Large Colony" iba del norte de California a la frontera con México, y en la frontera estaba en guerra con otra supercolonia. Las supercolonias de Japón, Europa y California no se atacan entre sí: se comportan como una sola familia | https://www.scientificamerican.com/article/ant-supercolony-spans-tho · https://en.wikipedia.org/wiki/Argentine_ant |
| Langostas del desierto | Un enjambre de 1 km² puede tener hasta 80 millones de langostas. En 2020 hubo enjambres de hasta 60 km de ancho en el Cuerno de África. La FAO lo clasificó como "repunte", un nivel antes de "plaga" | https://www.fao.org/locusts/faqs/es · https://news.un.org/en/story/2021/01/1082512 |
| Saltamontes que se vuelven langosta | La langosta del desierto es un saltamontes que, cuando hay muchos juntos, cambia de color y conducta y forma enjambres (fase gregaria). Dato general, no buscado en esta sesión | — |
