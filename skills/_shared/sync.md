# Integración sin diseño visual

Estos módulos contienen operaciones neutras. Instala un solo conjunto de ModuleScripts por proyecto y pasa las mismas instancias a todas las pistas. Las firmas siguientes son contratos, no decisiones de movimiento. Deriva todos los parámetros creativos de los pasos 1 a 4. El cliente ejecuta la presentación. La lógica de juego es independiente.

## Tiempo y propiedad

- [Clock](runtime/Clock.luau) se crea una vez por presentación compartida con `Clock.new(scale, holds)`. Proporciona explícitamente la escala y una lista en orden estricto de pares de campos `at` y `duration`. Los tiempos son segundos. La posición se detiene en `at` mientras se consume la duración escalada del hitstop. El tiempo restante del mismo paso se conserva. Un hold de pose puede mantener una curva fija mientras avanza el resto. Para hitstop detén todas las pistas.
- El único propietario invoca `clock:advance(deltaSeconds)` una vez por ciclo con el delta externo sin escalar. Si el proyecto entrega segundos absolutos, resta la muestra anterior y actualiza esa referencia incluso en pausa. No vuelvas a aplicar una escala ya incluida en la fuente. Para animación integrada avanza antes del muestreo de Animator en [PreAnimation](https://create.roblox.com/docs/reference/engine/classes/RunService#PreAnimation), aplica correcciones Motor6D en PreSimulation y presenta la cámara antes del render. Los adaptadores de fase consumen la última muestra publicada sin avanzar tiempo ni volver a leer pivotes congelados. Conecta una sola vez y desconecta al salir.
- `clock:bind(sample, release)` toma una muestra inmediata y devuelve una cancelación idempotente. Cada callback recibe `t, delta, rate`. Respeta el orden de registro. El estado visible depende de `t`, jamás del número de callbacks. Solo dispara un evento cuando `t-delta < cue <= t` y `delta > 0`. Gestiona explícitamente el instante inicial una sola vez. Descarta decoraciones que ya vencieron. Al recibir delta cero por cambio de escala solo actualiza tasas. Conserva las posiciones y las demás propiedades congeladas.
- `clock:setScale(value)` opera fuera de callbacks, de cero (pausa total, incluso durante hitstop) a uno (tiempo normal). Para reanudar recupera la escala acordada. No uses relojes particulares, callbacks aplazados, TweenService, tiempo de pared ni bucles autónomos. Cámara, FOV, ruido, exposiciones, emisión, geometría, poses, disipación y LOD visible deben poder permanecer idénticos. Muestrea los pivotes externos cuando avance el reloj. Si el avatar real sigue moviéndose, congela el resultado visual en coordenadas mundiales durante la pausa.
- Usa `clock:track(track, position)` con una pista cosmética dedicada, cargada y reproduciéndose. La mantiene a velocidad cero y escribe [TimePosition](https://create.roblox.com/docs/reference/engine/classes/AnimationTrack#TimePosition) desde la función de segundos del clip. Cancela su vínculo antes de descargarla. Al detener una pista de forma externa, cancela su vínculo de inmediato. Calcula marcadores sobre el tiempo común, sin depender de eventos nativos al saltar de muestra.
- `clock:emitter(emitter)` gobierna [TimeScale](https://create.roblox.com/docs/reference/engine/classes/ParticleEmitter#TimeScale), también para partículas ya vivas. Vincula antes de emitir. Muestrea emisiones discretas por cruce temporal y evita emisiones mientras está en pausa. `clock:beam(beam, phase)` detiene la velocidad propia y muestrea el desplazamiento de textura. Para historial de movimiento almacena posiciones con su tiempo y reconstruye segmentos visibles por edad. Un Trail nativo continúa envejeciendo al desactivarlo. Los efectos que requieran reproducción exacta, fotograma a fotograma o saltos hacia atrás, necesitan muestreo determinista del estado. Recompón el estado desde el origen al buscar hacia atrás. Valida la simulación nativa con una captura.
- [Scope](runtime/Scope.luau) agrupa liberaciones con `Scope.new()`, `scope:defer(fn)` y `scope:close()` en orden inverso. Cada ejecución posee su scope. Cancela primero señales y vínculos, después devuelve objetos. Aísla cada actor y ejecución para que una cola vieja no destruya otra. Termina la transición de cámara y la última cola antes de `clock:close()`. El cierre forzoso libera incluso en pausa o si falla una muestra.

Si un paso largo cruza el hitstop, el reloj presenta primero el instante exacto del impacto. Conserva el excedente para el siguiente avance. Esto permite ver el cuadro crítico a baja frecuencia sin crear relojes independientes.

**Omisión combinada.** Define si se omite solo la cámara o toda la secuencia. Mantén scopes separados para la parte finita, el estado persistente y la cámara. Asigna `owner` a cada congelación que se pueda omitir. Para omitir la secuencia usa una única operación idempotente del propietario fuera de la notificación del reloj. Invalida señales futuras y cierra el scope finito, llama a `clock:omitHolds(owner)`, transfiere el estado persistente autorizado una sola vez y llama a `skip` en la cámara. No reproduzcas hitos omitidos ni cierres un reloj aún compartido. Mantén la pausa manual hasta que el propietario la levante. Respeta la decisión de estado real del juego.

## Presupuesto compartido

Usa un [Pool](runtime/Pool.luau) por tipo compatible. `Pool.new(capacity, create, reset)` exige capacidad positiva, constructor de una instancia nueva sin parent y limpieza de todas sus propiedades mutables y referencias externas. `pool:acquire()` devuelve objeto y liberación exclusiva o nil si está lleno. La devolución desactiva emisores, luces y Beams, limpia residuos y separa del mundo el árbol entero. `pool:close()` destruye también lo retenido.

Crea un único [LOD](runtime/LOD.luau) por pantalla mediante `LOD.new(screen, actor)`. Ambas tablas contienen las mismas dimensiones de coste, con límites finitos medidos para el dispositivo. Incluye como mínimo número de piezas activas, Beams y ocupación máxima de partículas, además de un coste de solapamiento si procede. Estima por tasa y vida máxima más emisiones simultáneas. No confundas contadores con tiempo de GPU.

En una sola llamada `lod:apply(list, t)` entrega la lista completa de capas candidatas de todos los actores antes de actualizar la escena. Cada entrada contiene los siguientes campos.

| Campos | Contrato |
| --- | --- |
| `key`, `actor`, `pool` | Identidad de ejecución y capa única, propietario y pool compatible |
| `visible`, `distance`, `enter`, `exit` | Visibilidad efectiva, distancia real y límites de entrada y salida. Salida mayor o igual para evitar oscilación |
| `priority`, `cost` | Mayor prioridad conserva lo esencial. Costes finitos en todas las dimensiones |
| `mount(root,t)` | Configura, vincula y muestra. Devuelve una liberación de señales y reloj si corresponde |
| `sample(root,t)` | Reconstruye a la fase actual cada capa concedida |

Registra `reserved`, `actors` y `misses`. Una reserva que no encuentra objeto incrementa los fallos. Ajusta capacidad, coste o distribución. Las capas lejanas, omitidas o invisibles salen del mundo antes de las altas. Divide la resolución en capas de detalle medibles. Cierra el árbitro antes de los pools.

## Cámara

[Framing](runtime/Framing.luau) no trae planos. Toma control temporal de la cámara local con arbitraje del proyecto. Conserva la propiedad legítima de foco, sujeto, modo de FOV, entrada e interfaz. La cámara dirigida utiliza FOV vertical en grados. `Framing.follow(curves,pivot,points,u)` transforma una Bézier cúbica de cuatro controles con el pivote vigente. Evalúa `eye` y `focus` en el marco necesario para cada muestra.

`Framing.attach(clock, options)` devuelve `skip` y cancelación de emergencia. Aporta todos los campos.

- `camera`, `owns()` y `release()`. Comprueba el token vigente, la cámara y el controlador. La liberación restituye el control al dueño actual sin escribir sobre un sucesor. Libera señales externas en el scope aunque se pierda la propiedad.
- `direct(t)` devuelve `eye, focus, up, fov, half, depth` en una tabla. `half` es Vector2 de semiextensiones protegidas en studs con margen y `depth` la profundidad del lado próximo. `viewport()` devuelve Vector2 de tamaño efectivo. El ajuste usa el ancho y alto disponibles. Compensa márgenes asimétricos al componer.
- `sweep(focus,offset)` calcula recorrido libre. Usa `Framing.sweep(world,params,radius,clearance)` con [Spherecast](https://create.roblox.com/docs/reference/engine/classes/WorldRoot#Spherecast), parámetros que excluyan sujeto y efectos, radio adecuado al plano cercano y separación. Comprueba previamente solapamientos en el origen. Si no cabe el sujeto, `reframe(t,view,returning)` propone una solución alternativa segura o nil para soltar el control.
- `finish` es el instante de inicio del retorno, `duration` su duración positiva y `ease(u)` una curva continua con extremos cero y uno. `gameView()` consulta en cada muestra la solución viva del controlador para el personaje y orientación actuales, nunca la propia cámara intervenida. Devuelve una tabla con `frame` CFrame, `focus` Vector3, `fov` vertical y `minimum` de separación. Si falta el personaje devuelve nil y libera. La omisión usa la misma transición que el final. Para muerte o cámara sustituida libera de inmediato sin restaurar una instantánea.

## Poses y curvas

[Curves](runtime/Curves.luau) expone `bezier(a,b,c,d,u)`, `ease(x1,y1,x2,y2)` con inversión del eje temporal, `noise(t,frequency,offset,channel)` y `sample(keys,t,blend)` sobre claves de `time, value, ease`. Cada salida de tramo define su interpolación.

[Rig](runtime/Rig.luau) obtiene articulaciones reales por `Rig.inspect(model)`. Verifica la jerarquía y los ejes R6. `Rig.mix(curves,clips,t,base)` mezcla por parte las secuencias activas con `start, finish, mapTime, weight, channels`. Mapea segundos locales y peso continuo por pista. `base` contiene las transformaciones actuales de locomoción o reposo por articulación. Recupera la parte de peso no ocupada y conserva canales sin claves. Proporciona Torso y canales de apoyo antes de corregir. Usa `Rig.world` y `Rig.localPose` para convertir entre transformaciones locales y mundiales.

`Rig.correct(root,joints,authored,support,balance,maxShift,contacts)` recibe la raíz mundial CFrame y un punto de equilibrio con `target` y `normal`. Calcula ese punto desde la distribución de peso y las bases de apoyo. Cada pierna en contacto aporta `sole` local, `target` mundial, `weight` y `limit` en studs. Revisa la distancia residual que devuelve. No estires la extremidad para ocultar un error. Corrige la pose o el apoyo y vuelve a evaluar. Aplica transformaciones en [PreSimulation](https://create.roblox.com/docs/reference/engine/classes/Motor6D#Transform) solo a articulaciones propias.

`Rig.sequence(name,looping,priority,keys)` convierte datos propios ya muestreados en KeyframeSequence. Aporta `time, name, root, poses, markers` por clave y pares `name, value` por marcador. La interpolación lineal entre muestras horneadas conserva las curvas con la resolución que determines tras medir el error. Comprueba poses y contactos también al reproducir el clip guardado.
