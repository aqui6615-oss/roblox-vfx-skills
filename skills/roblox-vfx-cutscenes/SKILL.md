---
name: roblox-vfx-cutscenes
description: "Dirige cinemáticas originales de Roblox R6 desde arte clave, trayectoria y encuadre hasta reproducción sincronizada, colisiones, seguimiento, omisión y transición de vuelta al personaje actual en PC y móvil."
---

# Cinemáticas R6 · 3.0

Lee y aplica [los ocho pasos en orden](../_shared/workflow.md) antes de producir. Escribe la ficha primero, genera y abre el arte clave antes de diseñar la ejecución. Empieza desde cero, sin ejemplos, plantillas, composiciones recicladas ni valores visuales heredados. Mantén [el registro de evidencias](../_shared/verification.md) y el [reloj universal](../_shared/sync.md).

Dirige composición, continuidad espacial y cámara local. Para una petición de cámara conserva la actuación existente. En un encargo mixto acuerda los marcadores con la animación y centraliza todos los cambios de FOV, exposición y vibración en un único controlador.

- Deriva del arte el sujeto, la dirección en pantalla, la mirada, los márgenes, la profundidad y la intención de cada cambio de plano. Construye la trayectoria con puntos propios en marcos móviles. En el paso 5 inspecciona el escenario, obstáculos y rig. Delega la selección de recursos VFX a la pista correspondiente cuando estén pedidos.
- Usa [las operaciones de encuadre](../_shared/runtime/Framing.luau) y [el contrato de cámara](../_shared/sync.md). Calcula posición y objetivo Bézier sobre el pivote actual. Ajusta en cada muestra el rectángulo seguro al aspecto real, en especial en vertical. Resuelve colisiones después de componer vibración y FOV. Si el espacio útil desaparece, recompón o devuelve control.
- Termina y omite con transición suave a la solución actual del controlador del personaje, recalculada hasta la última muestra. Nunca uses la posición guardada al comenzar. La omisión respeta el reloj, incluso detenido. Coordina con el propietario para reanudar si se solicita salir durante una pausa.
- Prueba final natural y omisión en distintas fases con desplazamiento, oclusión, giro del móvil, pausa, reaparición y sustitución de cámara. Confirma que cámara, foco, FOV, interfaz y entrada regresan al propietario vigente.
