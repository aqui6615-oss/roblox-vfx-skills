# Dirección anime R6 · 3.0

Para cualquier creación sigue los ocho pasos en este orden. En una solicitud combinada produce una ficha, una referencia, una línea de tiempo y una entrega. Las cuatro especialidades comparten estas decisiones. Habla en el idioma del usuario. Distingue el alcance visual del gameplay. Respeta las autorizaciones del proyecto y conserva contenido ajeno. Para revisar un fallo técnico existente, comprueba el fallo sin inventar una producción nueva.

Lleva el [registro de producción](verification.md) fuera de las skills. Al cerrar cada paso verifica sus evidencias antes de continuar. No rellenes el registro a posteriori. Si falta una herramienta indispensable, conserva el progreso como parcial y precisa qué evidencia falta. Una limitación del entorno nunca convierte un paso pendiente en aprobado.

## 1. Concepto

La primera salida creativa es una ficha escrita. Antes, inspecciona el encargo, los registros y las capturas de habilidades anteriores del proyecto únicamente para descartar repeticiones. En vídeo, observa los instantes pedidos, distingue observación de interpretación y confirma tiempos dudosos en fotogramas consecutivos. Si hay varias acciones ambiguas resuelve el intervalo. Comprueba R6, destino y restricciones. Pregunta solo por decisiones decisivas que sigan abiertas.

Define nombre, fantasía que siente el jugador, tema o elemento, emoción, silueta primaria, paleta de tres niveles y una firma visual única. Elige desde cero los colores del núcleo casi blanco, el cuerpo muy saturado y el borde oscuro o complementario. Describe en términos físicos qué cambia, dónde se concentra la luz, qué espacio queda vacío y cómo se reconoce el gesto en miniatura. Registra la estructura espacial y el movimiento dominante sin adjetivos de color.

Descarta cualquier estructura ya usada, incluso con otro color, material, nombre, orientación o velocidad. Revisa el historial disponible del proyecto completo, también el anterior al registro. Si falta acceso, declara la cobertura pendiente. Ninguna plantilla, receta, ejemplo, recurso del catálogo ni guion anterior decide la forma. Las magnitudes, cantidades, tamaños y duraciones nacen del encargo y su imagen.

Cuando el usuario pida aprobar la ficha, espera su aprobación explícita antes de generar imágenes o intervenir en Studio. La revisión previa se limita a material accesible dentro de ese permiso.

## 2. Arte clave obligatorio

Usa el generador de imágenes disponible para producir arte clave anime original a partir de la ficha. Muestra el rig R6, el espacio útil de juego, profundidad, oclusiones, capas con límites claros, dirección del movimiento y un solo máximo de luz dominante. Mantén saturación extrema, blanco localizado y bloom intenso con separación tonal. Incluye el encuadre y el contraste que se comprobarán en Studio. Guarda y abre la imagen real. Un prompt o una descripción nunca sustituyen este paso.

Siempre que sea posible genera también una hoja temporal coherente de 4 a 6 imágenes con el mismo sujeto, escala y dirección. Cubre anticipación, carga, impacto, expansión máxima y disipación, uniendo fases contiguas si hace falta. Para una pista independiente representa los hitos equivalentes de la acción solicitada. Inspecciona la continuidad entre imágenes y regenera los errores. Si la hoja es inviable registra la razón. El arte es referencia de diseño, queda fuera de los assets de ejecución.

## 3. Lectura medible de la imagen

Abre el arte y la hoja. Separa núcleo, resplandor, ondas, geometría principal, partículas grandes, chispas, residuo o humo, estelas, distorsión, destellos y fotogramas de impacto. Marca ausencias. Esta lista sirve para observar, nunca para añadir capas. Para cada capa observada mide contorno, huecos, proporción del fotograma y de la altura R6, centro normalizado, profundidad, color muestreado, luminancia, grosor, densidad, trayectoria, dirección, aparición y salida relativas. Distingue medidas, estimaciones e inferencias. Revisa miniatura, escala de grises y zonas recortadas por exceso de luz.

Usa la perspectiva, el encuadre y la escala del rig para pasar de píxeles a studs. Anota la incertidumbre de la profundidad. Define criterios de aceptación medibles para esa imagen antes de programar. Contrasta tamaños, dureza de bordes y ritmos. Cada capa tiene una silueta reconocible y una función comprobable.

## 4. Dirección temporal

Escribe los tiempos en segundos, los FPS de autoría y la duración de cada ventana a partir del diseño. Para una habilidad, la anticipación visible dura entre 3 y 4 veces el intervalo de impacto seco. Separa carga, contacto, pose sostenida, expansión máxima y salida rápida. Sitúa el fotograma gráfico durante 1 a 3 fotogramas de autoría dentro del impacto. Escoge el tratamiento según la imagen entre inversión, trazos de velocidad, destello blanco o color plano. Nunca repitas el destello en un bucle.

Indica cuándo y por qué intervienen hitstop, vibración, FOV y bloom. Distingue pose sostenida con reloj en marcha de congelación global. Una congelación detiene también el destello. Calcula su duración visible y ajusta la puesta en escena. Compón una opción de destello y movimiento reducidos que preserve el gesto sin sacudidas ni inversión. Para una pista sin impacto registra su ausencia. No añadas efectos no pedidos.

Lee el [contrato del reloj y los módulos neutros](sync.md). Un único tiempo externo gobierna todas las pistas, transiciones, cancelaciones suaves y colas. Define disparadores, anclajes, propiedad de cámara, instantes de limpieza y reacción a interrupciones.

## 5. Selección visual

Para todo trabajo con recursos VFX, usa la guía de selección enlazada desde habilidades o auras. Abre las láminas de la biblioteca y las miniaturas originales. Decide mirando forma, alfa, nitidez, dirección y aportación a la capa medida. Documenta candidatos descartados y motivos. Comprueba después tipo, permisos, carga y apariencia animada. Si ningún candidato sirve, justifica la construcción original con geometría, Beams o malla propia. Si faltan miniaturas, obtén vistas reales antes de elegir. Nunca deduzcas una forma de una etiqueta o ID.

En una pista que únicamente requiere pose o cámara, documenta aquí la inspección del rig, encuadre o recursos propios y por qué la lista VFX está vacía. Una petición mixta comparte la selección entre todas las pistas.

## 6. Construcción original

Empieza un archivo Luau vacío de esta habilidad. Diseña la topología, funciones de movimiento y lógica de capas a partir de la lectura de la imagen. Queda prohibido recolorear, copiar o adaptar una estructura anterior. Reutiliza únicamente infraestructura neutra. Inspecciona el proyecto autorizado y confirma R6 completo, incluidas las seis partes, Humanoid y raíz. Usa las API vigentes. Mantén el efecto cosmético, local y desmontable.

Usa LightEmission alta donde emite luz, gradientes de ColorSequence con núcleo casi blanco, cuerpo saturado, contorno contrastado y NumberSequence de tamaño con cambios enérgicos. Desplaza los picos entre capas. Busca bloom agresivo sin perder la forma y conserva un solo máximo luminoso por cuadro. Refuerza la separación en móvil sin depender del postprocesado. Prueba cada capa en silencio visual al ocultarla. Descarta las que no aportan. Construye curvas y geometría tridimensional genuina, sin deformar la ilustración sobre un plano.

Recorre todas las fases con el reloj externo. Prueba pausa, ralentización, congelación, interrupción, repetición y respawn. Elimina temporizadores independientes, instancias huérfanas y colas permanentes. Verifica [el proyecto editable en Eclipse Animator](project.md) cuando forme parte de la entrega.

## 7. Comparación y correcciones

Captura una reproducción autorizada y ponla junto al arte. Sigue [la verificación](verification.md). Compara silueta y espacio negativo, paleta, distribución de luz, densidad, perspectiva y momento del máximo. Enumera discrepancias concretas, cambia la causa, vuelve a capturar y repite con el mismo encuadre hasta satisfacer los criterios. Usa el comparador también con cada referencia de vídeo. Si la estructura se parece demasiado a una anterior, vuelve al paso 1 y rehace el resto. Si no puedes demostrar coincidencia, informa de trabajo parcial.

## 8. Rendimiento y entrega

Optimiza mediante distancia, visibilidad, reutilización y presupuestos simultáneos por personaje y pantalla. Mide la versión final en PC y móvil. Repite la comparación tras optimizar y corrige cualquier regresión. Confirma limpieza tras el último residuo y restaura el entorno. Cierra [la verificación](verification.md) con tres frases concretas que demuestren originalidad frente al proyecto.

Entrega en orden la ficha, las imágenes, la descomposición y cronología, la lista justificada de recursos, el código específico, el informe de comparación con cambios y el informe de rendimiento móvil y PC. Solo declara terminada una habilidad si el resultado se reconoce junto al arte, es distinto del resto, está sincronizado y cumple los objetivos móviles medidos.
