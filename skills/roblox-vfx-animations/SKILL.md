---
name: roblox-vfx-animations
description: "Crea animación corporal original de Roblox R6 a partir de arte clave, contactos, transferencia de peso, curvas y secuencias combinadas. Úsala para poses, marcadores, clips editables y entrega verificada en Eclipse Animator."
---

# Animación corporal R6 · 3.0

Lee y aplica [los ocho pasos en orden](../_shared/workflow.md) antes de producir. Escribe la ficha primero, genera y abre el arte clave antes de diseñar la ejecución. Empieza desde cero, sin ejemplos, plantillas, composiciones recicladas ni valores visuales heredados. Mantén [el registro de evidencias](../_shared/verification.md) y el [reloj universal](../_shared/sync.md).

Dirige poses, contactos y marcadores. Para animación independiente conserva el alcance corporal. En un encargo mixto entrega a las demás pistas instantes absolutos, contactos y referencias articulares del mismo reloj.

- Estudia la línea de acción y el apoyo de cada pose en las imágenes. Mide inclinación, desplazamiento del centro de masa, extremos y profundidad. Valida la jerarquía R6 real y sus transformaciones de reposo. No inventes articulaciones ni conviertas el rig. En el paso 5 comprueba las referencias, vínculos y clips autorizados. Si hay VFX, coordina su selección con la pista apropiada.
- Diseña curvas temporales y pesos por articulación. Usa [las operaciones R6](../_shared/runtime/Rig.luau) descritas en [sincronización](../_shared/sync.md). Durante cada apoyo fija la planta en su marco de contacto, transfiere peso y corrige después de mezclar. Mide el error en studs y la desviación angular. Ajusta las poses si una corrección separa la pierna de la cadera. Trabaja en el marco de la superficie para apoyos móviles.
- Combina secuencias con solapamientos, mapas de tiempo y pesos propios. Revisa continuidad de velocidad, cambios de apoyo, contactos entre actores y marcadores simultáneos. Hornea las curvas con muestras suficientes para reproducir el gesto y conservar hitos precisos.
- Comprueba pie fijo, deslizamiento, identidad de pose y prioridad frente al movimiento real. Verifica el [proyecto editable desde el plugin](../_shared/project.md) cuando se entregue. Una secuencia o una carpeta intermedia por sí sola dejan esa verificación pendiente.
