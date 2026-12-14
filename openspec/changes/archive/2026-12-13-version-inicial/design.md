# Diseño

## Context

Proyecto nuevo (ver proposal.md). Godot 4.7.2 ya está instalado y se usa en RIELES. El dueño prueba jugando; no lee código.

## Goals / Non-Goals

**Goals:**
- Que se pueda jugar una partida completa lo antes posible.
- Que vida, daño, tiempos y cantidad de insectos estén en un solo archivo, para agregar después el menú de configuración.

**Non-Goals:**
- Online, viento, animaciones detalladas y mapas enormes.

## Decisions

- **Mapa como cuadrícula en memoria.** Cada casilla guarda el tipo de bloque y su daño. Se dibuja por trozos, y al romper un bloque solo se redibuja el trozo afectado. Alternativa descartada: un objeto por bloque, demasiado lento.
- **Movimiento y choques propios contra la cuadrícula**, en vez del motor de física de Godot. Es simple, predecible y se puede probar sin abrir la ventana.
- **Reglas separadas de lo visual** (turnos, daño, mapa), para probarlas de forma automática.
- **Insectos armados con cubos por código**, con color de equipo. Después se pueden reemplazar por diseños del dueño.
- **Valores en `scripts/config.gd`**: vida, daño, tiempos, tamaño del mapa y del equipo.
- **Controles:** WASD moverse, mouse apuntar, espacio saltar, Q habilidad, 1 y 2 armas, clic disparar, M mapa, Esc menú.
- **Referencia de números:** Hedgewars (bazuca 50, metralleta 2 por bala). La metralleta baja de 70 a 30 balas para que no elimine de una ráfaga. No se copia su código ni su arte.

- **Niveles del bot:** error de puntería y uso de habilidades por nivel, en `config.gd`. Antes de moverse con una habilidad, el bot la ensaya en una copia del insecto para no caer al agua.

## Risks / Trade-offs

- [Apuntar en 3D cuesta más que en 2D] → mira al centro y guía corta del arco de la bazuca.
- [El tamaño del cráter de la bazuca] → con radio 3 el dueño lo encontró muy grande para el mapa; quedó en 2 (daño a insectos hasta 3), ajustable en `config.gd`.
- [El bot puede quedar atascado en hoyos] → si no logra avanzar, dispara desde donde está.
- [No puedo juzgar si se siente entretenido ni escuchar los sonidos] → El dueño prueba cada etapa.
