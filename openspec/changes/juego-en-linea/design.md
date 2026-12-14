## Context

El juego es por turnos, lo que ayuda mucho: en cada momento solo juega una persona y se mandan pocos datos. Pero hoy todo pasa en un solo programa (`juego.gd` decide y dibuja a la vez), sin red.

## Lo que se necesita (en simple)

### 1. Alguien que "manda" la partida
Lo más seguro y simple es que **el anfitrión simule la partida completa**:
- los invitados le mandan solo lo que hacen en su turno (moverse, apuntar, disparar);
- el anfitrión calcula todo (explosiones, daño, agua) y les manda el resultado.

Así nadie puede hacer trampa cambiando su copia del juego, y todos ven lo mismo. La otra opción, que cada uno calcule y solo se manden los controles, pide que los cálculos den exactamente igual en todos los computadores: es frágil y por ahora no conviene.

### 2. Cómo se conectan los computadores
Conectarse directo de una casa a otra casi nunca funciona sin abrir puertos en el router, y eso no se le puede pedir a los jugadores. Se necesita un **servicio en internet** que haga de punto de encuentro (y a veces de puente). Opciones:

| Opción | Costo | Salas con código | Comentario |
|---|---|---|---|
| Steam (GodotSteam) | 100 USD una vez por publicar en Steam | Sí (lobbies) | Lo más simple si el juego va a Steam; solo para quienes tienen Steam |
| Epic Online Services | Gratis | Sí | Sirve sin Epic Store; integración menos directa con Godot |
| Servidor propio con Nakama | Servidor mensual (unos 5 a 10 USD) | Sí | Control total, más trabajo de mantener |
| Servidor propio simple (Godot sin ventana o WebSocket) | Servidor mensual | Hay que programarlas | Lo más hecho a mano |
| W4 Cloud (hecho para Godot) | Tiene plan gratis | Sí | Pensado para Godot; depende de una empresa chica |

### 3. Salas con código y clave
- El servicio guarda por sala: nombre, código, anfitrión, jugadores y la clave **cifrada**, nunca en texto plano.
- El código se genera al crear la sala: corto, fácil de dictar y sin letras que se confundan (O y 0).
- La lista de salas abiertas muestra solo las sin clave, o marca con candado las que tienen.

### 4. Cambios en el juego
- Separar en `juego.gd` lo que **decide** (lo que solo corre en el anfitrión) de lo que **dibuja** (que corre en todos).
- La Sala (`a-la-batalla`) ya trae dueños y permisos: en línea, sus acciones pasan a ser mensajes.
- Pantallas nuevas: "Jugar en línea" (crear o entrar a una sala) y avisos de conexión ("esperando a Rojo…", "se desconectó Azul, lo reemplaza un bot").

### 5. Exportar
- Configurar la exportación (`export_presets.cfg`) para Windows primero.
- Para la web, probar el modo "Compatibilidad".
- El CI de GitHub ya arma versiones con cada etiqueta: se le suma subir el `.exe`.

## Preguntas para el dueño

1. ¿En qué se va a jugar: solo PC (Windows), también Mac, navegador o celular?
2. ¿Se va a publicar en Steam o en itch.io? Eso decide el servicio de salas.
3. ¿Hay presupuesto para un servidor mensual, o mejor un servicio gratis?
4. ¿Las partidas en línea pueden mezclar personas y bots?
5. ¿Cuántos jugadores en línea como máximo? Hoy el máximo es 8.

## Orden sugerido

1. Exportar a `.exe` para Windows (sirve aunque no haya juego en línea).
2. La Sala local (`a-la-batalla`).
3. Separar "decide" de "dibuja" en `juego.gd` y probarlo con dos ventanas en el mismo computador.
4. Elegir el servicio y hacer las salas con código y clave.
5. Desconexiones, reconexión y pruebas con gente real.
