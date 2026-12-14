## 0. Decisiones del dueño

- [ ] 0.1 Elegir la base narrativa (recomendada: "La Gran Colonia", historia original con hechos reales)
- [ ] 0.2 Aprobar capítulos, orden de insectos y armas
- [ ] 0.3 ¿Mudas sí o no? (solo valen en historia)
- [ ] 0.4 ¿Textos también en inglés desde el principio?

## 1. Parte 1: base y capítulo 1

- [x] 1.1 Formato de misión en `scripts/misiones.gd`: mapa y semilla, equipos, armas permitidas, nivel y vida de los rivales, objetivo, dos desafíos de estrella, diálogos
- [x] 1.2 La partida acepta una misión (`mision.gd`, como el tutorial) sin cambiar las partidas sueltas
- [x] 1.3 Objetivos del capítulo 1: eliminar, botar al agua y proteger
- [x] 1.3b Objetivos que piden los capítulos siguientes: llegar, destruir, sobrevivir, rescatar (también rescatar rompiendo una jaula de hielo)
- [x] 1.4 Bloques marcados: el hormiguero (puntos para "llegar" van con 1.3b)
- [x] 1.5 Diálogos con retrato antes, durante (por turno) y después de la misión; Esc los salta
- [x] 1.6 Guardar progreso en `user://guardado/historia.json` (se queda con el mejor resultado)
- [x] 1.7 Capítulo 1 (Llanura) con sus 3 misiones y textos
- [x] 1.8 Pantalla "Historia" en el menú (lista simple; la isla dibujada va en 2.2) y panel de resultado con estrellas
- [x] 1.9 Pruebas automáticas: `pruebas/probar_historia.gd`
- [ ] 1.10 Los bots atacan el hormiguero a propósito (hoy solo lo rompen de pasada)

## 2. Parte 2: capítulos 2 a 4

- [x] 2.1 Estrellas y pantalla de resultado de misión (adelantado en la parte 1)
- [ ] 2.2 Pantalla de campaña con la isla dibujada (hoy es una lista con candados y estrellas, que ya funciona)
- [x] 2.3 Capítulos 2 (Colinas), 3 (Valles) y 4 (Ruinas)
- [x] 2.4 Eventos por turno: agua temprana, refuerzos, minas al partir e incendio

## 3. Parte 3: capítulos 5 y 6

- [x] 3.1 Jefes: la Langosta y la Reina de la Gran Colonia (vida, tamaño, refuerzos; la Reina se queda quieta en su casa de metal). El bot no tiene una conducta propia de jefe
- [x] 3.2 Capítulos 5 (Nevado) y 6 (Pueblo)
- [x] 3.3 Mudas: ventana para elegir y efecto solo en historia (por ahora cada muda da +10 de vida; las que mejoran habilidades quedan pendientes)
- [ ] 3.4 Trofeos de historia (25 a 32 de `logros`)
- [ ] 3.5 Prueba automática: un bot gana cada misión
