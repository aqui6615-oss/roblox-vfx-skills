---
name: roblox-vfx-abilities
description: "Crea habilidades visuales anime originales de Roblox R6, desde la ficha y el arte clave hasta el impacto sincronizado, la disipación y la validación móvil. Úsala para acciones VFX de duración finita y transformaciones con impacto."
---

# Habilidades visuales R6 · 3.0

Lee y aplica [los ocho pasos en orden](../_shared/workflow.md) antes de producir. Escribe la ficha primero, genera y abre el arte clave antes de diseñar la ejecución. Empieza desde cero, sin ejemplos, plantillas, composiciones recicladas ni valores visuales heredados. Mantén [el registro de evidencias](../_shared/verification.md) y el [reloj universal](../_shared/sync.md).

Dirige la acción finita. En un encargo mixto coordina las otras pistas desde el mismo registro. El movimiento corporal pertenece a animaciones, la puesta de cámara a cinemáticas y cualquier estado persistente a auras. Mantén fuera el daño, la detección de impactos y la lógica de combate.

- En el concepto distingue qué se siente antes, durante y después de la acción. Obtén el contorno, espacio negativo, anclajes y dirección de la imagen generada. Fija la escala a partir del rig y el mundo visible.
- Cronometra el cambio de estado desde el reloj común. Distingue el instante de contacto de la duración del destello y el hitstop. Si la entrada se puede mantener, define qué parte permanece activa, cómo se libera desde la fase actual y cómo se cancela sin activar el contacto. Registra precisamente qué cambia de referencia local a mundial.
- En el paso 5 lee [la selección visual](../_vfx/selection.md). Cada elección se justifica por su contribución observable a la referencia. Empieza el Luau desde cero después de elegir.
- Comprueba desde el jugador y un lateral las capas ocluidas, el instante anterior al contacto, el máximo y el primer cuadro vacío. Prueba pérdida de fotogramas, liberación en movimiento y solapamiento con la cola anterior.
