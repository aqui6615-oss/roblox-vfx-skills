---
name: roblox-vfx-auras
description: "Diseña auras anime originales de Roblox R6 con arte clave, activación, movimiento persistente, bucles, cambios de estado y salida. Úsala para efectos continuos ligados al personaje y su coste con varios actores."
---

# Auras R6 · 3.0

Lee y aplica [los ocho pasos en orden](../_shared/workflow.md) antes de producir. Escribe la ficha primero, genera y abre el arte clave antes de diseñar la ejecución. Empieza desde cero, sin ejemplos, plantillas, composiciones recicladas ni valores visuales heredados. Mantén [el registro de evidencias](../_shared/verification.md) y el [reloj universal](../_shared/sync.md).

Dirige la identidad visual persistente. Distingue activación, estado continuo y salida en la ficha. Si se pide también una habilidad finita, acuerda el instante de transferencia con esa pista. Conserva la silueta corporal y el espacio de lectura del rostro.

- Extrae del arte la profundidad y la dirección relativa al personaje y al entorno. Identifica las capas que siguen cada referencia y las que conservan su posición mundial. Deriva periodo, desfases y evolución de la firma visual.
- Diseña continuidad de posición y velocidad al cerrar el ciclo. Usa fase calculada con el tiempo común. El cambio de estado retoma la intensidad y fase actuales, incluso durante la salida. Una reactivación conserva una sola instancia lógica por actor. Evita todo impacto repetido en reposo.
- En el paso 5 abre [la guía visual](../_vfx/selection.md). Comprueba la apariencia en movimiento. Al construir define capas de coste medible que se puedan devolver por separado al pool. Ocultar por transparencia deja trabajo activo. Al quedar lejos o fuera de vista desactiva Beams, detén la emisión, separa geometría y libera actualizaciones. Al volver muestrea la fase vigente.
- Comprueba vueltas completas, costura, movimiento lateral, salto, giro, teletransporte, inversión de la salida, muerte y reaparición. Mide varias auras simultáneas con un presupuesto global por pantalla además del individual.
