# Roblox R6 VFX Skills v3.0

Cuatro skills para crear efectos, animaciones y cinemáticas de Roblox R6 con Codex y Claude Code. Cada producción parte de una idea original, genera su propio arte de referencia y se construye en Luau.

[Descargar v3.0 en ZIP](https://github.com/aqui6615-oss/roblox-vfx-skills/archive/refs/tags/v3.0.zip) · [Instalación](#instalación-y-actualización) · [Flujo de ocho pasos](skills/_shared/workflow.md) · [Pruebas](https://github.com/aqui6615-oss/roblox-vfx-skills/actions/workflows/tests.yml)

| Skill | Responsabilidad |
| --- | --- |
| [roblox-vfx-abilities](skills/roblox-vfx-abilities/SKILL.md) | Acción finita, impacto, evolución de las capas y limpieza |
| [roblox-vfx-auras](skills/roblox-vfx-auras/SKILL.md) | Identidad persistente, fase, transiciones y coste con varios actores |
| [roblox-vfx-animations](skills/roblox-vfx-animations/SKILL.md) | Actuación R6, transferencia de peso y contacto |
| [roblox-vfx-cutscenes](skills/roblox-vfx-cutscenes/SKILL.md) | Cámara, composición, obstáculos y regreso al juego |

## Cambios desde la versión 2.2

- **Dirección artística.** La ficha y el arte clave preceden al código. Cada entrega incluye la descomposición por capas, la cronología y las [evidencias de revisión](skills/_shared/verification.md).
- **Selección visual.** El comando `gallery` sustituye a `scout` y `find`. Las láminas permiten comparar siluetas y transparencia antes de consultar los metadatos de cada ID.
- **Sincronización.** Un [reloj externo](skills/_shared/sync.md) coordina las cuatro pistas. Los módulos compartidos gestionan la pausa, el hitstop, el encuadre, los contactos R6 y los presupuestos por personaje y pantalla.

**Migración.** La versión 3.0 retira las seis plantillas visuales. Si un proyecto dependía de archivos de la instalación anterior, conserva esos archivos dentro del proyecto antes de actualizar. El instalador solo actualiza las skills. Los scripts que ya copiaste a Roblox Studio permanecen intactos.

## Instalación y actualización

Descomprime el ZIP y abre una terminal en la carpeta que contiene `install.py`. Usa Python 3.10 o posterior. Elige `codex`, `claude` o `both`. Para instalar en un proyecto existente sustituye `--user` por `--project "RUTA"`. La primera orden muestra los destinos. La segunda instala o actualiza las skills.

```sh
python install.py both --user --upgrade --dry-run
python install.py both --user --upgrade
```

La opción `--upgrade` solo sustituye instalaciones intactas de la versión 2.2. El instalador comprueba el contenido antes de escribir y se detiene ante cambios locales. Si hay personalizaciones, consérvalas fuera de las rutas de descubrimiento y revisa las diferencias antes de instalar. Las copias actualizadas se omiten en ejecuciones posteriores. La instalación no descarga recursos ni cambia experiencias.

Abre una sesión nueva. Invoca `$roblox-vfx-abilities`, `$roblox-vfx-auras`, `$roblox-vfx-animations` o `$roblox-vfx-cutscenes` en Codex. En Claude Code usa `/` en lugar del signo de dólar. También puedes describir el encargo en lenguaje natural. Distribuye la raíz completa con `install.py` y `skills/`. El instalador copia los recursos comunes y ajusta los enlaces internos.

## Herramientas de producción

- Un generador de imágenes y un visor permiten crear y revisar el arte. La ficha y la dirección artística proceden de cada encargo. La imagen queda como referencia.
- La [biblioteca visual](skills/_vfx/selection.md) necesita miniaturas reales. Usa Python con Pillow 9.1+ para generar láminas de inspección. El [catálogo](skills/_vfx/catalog.csv) incluye 1.017 IDs de referencia. La carpeta privada `VFX-Library`, las imágenes y los recursos de terceros quedan fuera del paquete. El catálogo puede reconstruir los listados con `python tools/restore_library_ids.py`. Este comando conserva archivos existentes y no genera miniaturas. Aporta las vistas permitidas en `VFX-Library/Previews/png/<id>.png`.
- Con `python skills/_vfx/scripts/library.py --library "RUTA" gallery --out "CARPETA_NUEVA"` crea las láminas en un directorio privado. Los identificadores indican dónde localizar los originales. Las etiquetas son metadatos técnicos. No hay clasificación estética automática.
- [Comparación](skills/_shared/scripts/compare.py) admite imágenes y vídeo. El vídeo requiere FFmpeg. [Revisión](skills/_shared/scripts/review.py) valida pasos y evidencias y señala repeticiones textuales. El juicio de originalidad depende de inspeccionar los trabajos completos del proyecto.
- [Infraestructura Luau](skills/_shared/sync.md) permite integrar tiempo, cancelación, reutilización, presupuesto, curvas, encuadre y articulaciones. El proyecto proporciona controladores, datos de movimiento, límites medidos y el avance externo. Las skills carecen de lógica de combate.
- Roblox Studio con conexión MCP permite construir y realizar capturas autorizadas. El cierre de rendimiento requiere mediciones móviles reales. Un proyecto editable nativo requiere [reapertura y prueba desde Eclipse Animator](skills/_shared/project.md).

## Validación del paquete

Ejecuta `python -B -m unittest discover -s tests -v`. Con Pillow y FFmpeg se incluyen las pruebas multimedia. `python tools/studio_check.py` genera las pruebas Luau para una sesión de Studio con objetos aislados sin insertar nada en el juego. Para pruebas locales opcionales con [Lune](https://github.com/lune-org/lune) ejecuta `python tools/studio_check.py --lune | lune run -`. Los adaptadores locales ejercitan datos y matemáticas. La evaluación de renderizado requiere Studio.

## Licencia

La [licencia MIT](LICENSE) cubre el código y la documentación. Los IDs y vistas previas conservan las condiciones de sus respectivos titulares. Comprueba permisos por experiencia y consulta las [reglas de uso de recursos](skills/_vfx/ownership.md).
