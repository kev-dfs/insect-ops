## 0. Decisiones del dueño

- [x] 0.1 Aprobar la lista de trofeos (nombres, reglas y cuáles son ocultos): aprobada el 2026-12-15
- [x] 0.2 Varias personas en el mismo PC: los trofeos son del perfil del PC; con Steam, de la cuenta de Steam

## 1. Base

- [x] 1.1 `trofeos.gd`: lista de trofeos con identificador, nombre, descripción, ícono, si es oculto y meta
- [x] 1.2 Guardar por perfil en `user://guardado/perfiles/pc/trofeos.json` (ganados, fecha y contadores); `servicios` para avisar a Steam
- [x] 1.3 Lo que faltaba en el historial: la línea nueva se avisa (`anotada`), daño con distancia y si estaba en el aire, TNT en cadena con autor
- [x] 1.4 No dar trofeos por jugadas de bots ni de otro computador en línea

## 2. Pantallas

- [x] 2.1 Aviso al ganar un trofeo (4 segundos, sin pausar, sobre el radar)
- [x] 2.2 Botón "Trofeos N/32" en el menú y pantalla con ganados, faltantes, ocultos y avance
- [x] 2.3 Íconos: los del historial más un trofeo y un candado

## 3. Trofeos

- [x] 3.1 Multijugador (1 a 24), en `trofeos_partida.gd`
- [x] 3.2 Historia (25 a 32), en `historia.gd`
- [x] 3.3 Pruebas en `probar_trofeos` (guardado, contadores, partida, bots, historia y pantalla)
- [ ] 3.4 Probarlo el dueño

## 4. Steam

- [ ] 4.1 Crear los logros y estadísticas en Steamworks con los mismos identificadores
- [ ] 4.2 Desbloquear en Steam al ganar uno (sumar a `Trofeos.servicios`) y subir los ganados antes sin Steam
