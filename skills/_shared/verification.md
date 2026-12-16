# Registro de producción y criterios de cierre

Gestiona tú el registro. Escribe los informes en el idioma del usuario. En un directorio de trabajo privado del proyecto, guarda una carpeta por habilidad con sus archivos y `production.json`. Conserva las revisiones anteriores aparte. Mantén todas las habilidades hermanas bajo el mismo directorio. No incluyas recursos de terceros en lo que distribuyas.

Actualiza una lista JSON `steps` con un objeto por paso en orden, cada uno con el entero `step` y los campos siguientes. Las rutas son relativas a la carpeta de la habilidad. Ejecuta `python scripts/review.py RUTA_DE_LA_HABILIDAD --through N` desde este directorio después de cada paso. Python 3.10+ y Pillow 9.1+ permiten comprobar el registro y las imágenes. Si el entorno no permite el script, contrasta los mismos criterios y conserva el registro. La revisión humana y visual sigue siendo obligatoria.

| Paso | Campos requeridos |
| --- | --- |
| 1 | `name, fantasy, theme, emotion, silhouette, core, body, edge, signature, structure` en texto. Usa valores de color distintos. `tracks` es una lista de especialidades entre `abilities`, `auras`, `animations` y `cutscenes`. `editable` y `hasImpact` son booleanos explícitos. Para toda habilidad activa `hasImpact`. `editable` señala que se entrega proyecto editable en Eclipse |
| 2 | `art` apunta a la imagen abierta. Añade `sheet` y `frames` de 4 a 6, o explica impedimento real en `sheetUnavailable` |
| 3 | `layers` apunta a la descomposición medida |
| 4 | `timeline` apunta a los tiempos. Incluye `anticipation, impact` en segundos, `fps` y `impactFrames`. Solo para una pista independiente sin impacto, documenta `noImpactReason` |
| 5 | `choices` apunta al informe de elecciones y descartes. Describe en `visualReview` qué miniaturas o referencias inspeccionaste realmente. Habilidades y auras requieren `boards` con la cobertura concreta de láminas o miniaturas inspeccionadas |
| 6 | `code` apunta al archivo Luau original y `clock` explica integración y propiedad del reloj |
| 7 | `capture` apunta a una captura real, `comparison` al informe. Documenta `differences, corrections` en texto. `matched` solo es verdadero tras verificar el parecido |
| 8 | `performance, mobileEvidence` apuntan al informe y al registro móvil. `mobileDevice, clockTest, budgetCheck, historyReview` detallan dispositivo, pruebas y cobertura. `mobilePassed, clockPassed, unique, finalMatch` son booleanos basados en lo observado. `distinct` contiene exactamente tres frases distintas. Para Eclipse exige `pluginVersion`, archivo `pluginEvidence` y `pluginReopened` verdadero |

[review.py](scripts/review.py) detecta saltos, referencias de archivo ausentes y firmas o estructuras textuales repetidas normalizadas. No certifica una imagen ni un dispositivo. Compara visualmente junto a cada trabajo previo, incluso fuera del registro. Evalúa el contorno sin color, la secuencia de cambios y la concentración de luz. Si coinciden en estructura, vuelve al paso 1. Justifica en exactamente tres frases la diferencia de forma, movimiento e identidad. Cuando sea la primera habilidad declara qué historial revisaste y evita inventar comparaciones.

## Captura y comparación

En el lugar autorizado registra en Play una toma repetible en la vista de autoría, en juego y de lado. Guarda resolución, calidad, FPS, dispositivo, señales temporales y último cuadro limpio. Registra el intervalo exacto de la referencia y el ancla de sincronización. Usa vídeo para juzgar movimiento y capturas sin compresión para color. No incluyas otras ventanas. Respeta obras y permisos. Restaura cámara, sesión y simulación al terminar.

Usa [compare.py](scripts/compare.py) con dos imágenes, una imagen y vídeo, o dos vídeos. FFmpeg solo se necesita con vídeo. Ejecuta desde este directorio con caminos reales y una salida distinta para cada revisión.

- `python scripts/compare.py ARTE.png CAPTURA.png --out CARPETA_NUEVA`
- `python scripts/compare.py REFERENCIA TOMA --beat NOMBRE=SEG_REF,SEG_TOMA --interval SEGUNDOS --out CARPETA_NUEVA`

Repite `--beat` para cubrir hitos y cuadros tranquilos. El tiempo de una imagen fija es irrelevante. `--ref-crop` y `--take-crop` aceptan izquierda, arriba, ancho y alto normalizados y separados por comas. Compara áreas equivalentes preservando proporciones. Usa `--ffmpeg RUTA` si es preciso. Abre `comparison.png` y `metrics.json`. Con referencia de vídeo incluye luminosidad, saturación y movimiento. Verifica en los originales cada corte rápido y duración exacta por marcas de presentación.

| Métrica | Interpretación |
| --- | --- |
| luma | Media de Y′ ponderada en porcentaje, tras ajustar la imagen al panel |
| dark y white | Porcentajes con luminancia de 8 bits hasta 51 y con los tres canales desde 245, respectivamente |
| saturation | Media HSV en píxeles con valor desde 51 de 255 |
| change | Diferencia media absoluta de luminancia entre muestras del mismo vídeo. Movimiento de cámara y cortes influyen. Sin historial queda nula |
| offset_ms y delta_pp | Diferencia entre instantes solicitados de vídeos y diferencias en puntos porcentuales. Los tiempos solicitados no prueban el instante real del fotograma |

Presenta la referencia y el resultado al mismo tamaño. Compara dirección, huecos, profundidad, número y distribución de puntos brillantes, capas visibles, superficie ocupada y tiempos. Evita reducir el parecido a una puntuación. Conserva evidencia de la versión anterior a cada corrección y repite la toma modificando una causa identificada. Si la optimización altera la lectura vuelve a comparar.

## Rendimiento

Determina límites de tiempo por cuadro, coste por actor y pantalla desde los objetivos reales del juego. Mide una base sin efecto y series comparables en PC y un móvil representativo. Anota hardware, captura, duración, calidad, orientación, resolución, concurrencia, tiempo por cuadro mediano y p95, CPU/GPU si están disponibles, recuentos máximos, memoria retenida y liberaciones tras la cola. Documenta ausencias y no inventes mediciones. Distingue la simulación del dispositivo real. La emulación valida encuadre y controles, por sí sola deja pendiente el rendimiento en teléfono.

Contrasta primer uso y reutilización, ráfagas simultáneas, entrada y salida por distancia, varios personajes, oclusión, cambio de orientación, pausa, velocidades reducidas, hitstop, omisión y reaparición. Inspecciona propiedades antes y después de congelar en el mismo instante. Registra desviaciones, consola, vínculos y recursos activos tras cierre. Un resultado provisional debe indicar qué falta para poder aprobarlo.
