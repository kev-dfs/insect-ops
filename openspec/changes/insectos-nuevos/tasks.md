## 0. Decisión del dueño

- [x] 0.1 El dueño revisa los 4 insectos y elige cambios (nombres, habilidades, números): quedan como están

## 1. Reglas

- [x] 1.1 `config.gd`: 4 tipos nuevos al final, vida, nombres, habilidades, ataques y números
- [x] 1.2 `insecto.gd`: Roer, Vuelo rasante, Tela y Destello
- [x] 1.3 Efectos de varios turnos: veneno, pegado y encandilado (en `insecto.gd` y `partida.gd`)
- [x] 1.4 `armas.gd`: Mordisco, Aguijón, Atrapar y Chispazo
- [x] 1.5 Luciérnaga: minas y TNT a la vista a menos de 10 bloques

## 2. Vista

- [x] 2.1 `insecto_vista.gd`: modelos de cubos de los 4 insectos
- [x] 2.2 Íconos de ataques y efectos en `iconos.gd`; líneas en el historial
- [x] 2.3 Efectos sobre el insecto y en la tarjeta del turno
- [x] 2.4 Elección de insectos en dos filas de 4

## 3. Bot

- [x] 3.1 Habilidades nuevas en `planear_habilidad()`
- [x] 3.2 Cuándo usar Aguijón, Atrapar y Chispazo (usa la misma regla que los otros ataques sin arma: rival pegado a él)

## 4. Pruebas y documentos

- [x] 4.1 `probar_insectos.gd`: cada habilidad nueva (en `probar_insectos_nuevos.gd`)
- [x] 4.2 `probar_armas.gd`: cada ataque nuevo y los efectos de varios turnos (en `probar_insectos_nuevos.gd`)
- [x] 4.3 `probar_bot.gd`: el bot usa cada habilidad nueva (en `probar_insectos_nuevos.gd`)
- [x] 4.4 LEEME, README y CHANGELOG; capturas de los 8 en la elección (LEEME y capturas listos; README y CHANGELOG los cierra la sesión principal)
- [ ] 4.5 El dueño lo prueba
