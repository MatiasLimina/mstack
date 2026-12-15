# Guía de movimiento

Guía de los diseñadores y de la crítica de [design-studio](../SKILL.md) para
toda interfaz interactiva, en cualquier **Tipo de pantalla** y **Medio**. Es la
única dueña del movimiento: curvas, duraciones, respuesta al toque,
coreografía, interrupción y reducción de movimiento. El
[núcleo de oficio](oficio.md) solo exige respetar `prefers-reduced-motion` como
parte del piso de calidad y remite acá para el resto.

## Primero: ¿hace falta?

Antes de animar algo, nombrá qué le explica al usuario. El movimiento sirve para
tres cosas:

- **Respuesta**: confirmar que el sistema recibió una acción (presionar,
  arrastrar, enviar).
- **Continuidad**: mostrar de dónde viene y a dónde va algo que cambia de lugar
  o de tamaño (un panel que se abre, una fila que se borra).
- **Énfasis**: el único momento firma de la vista (ver abajo).

Si no cumple ninguna, no se anima. No animes:

- Lo que el usuario repite cien veces por día (abrir un menú de uso constante,
  cambiar de pestaña en una herramienta, escribir en un campo).
- El contenido que el usuario vino a leer: el texto aparece, no "entra".
- La carga de datos con secuencias largas: un esqueleto estático o un
  indicador sobrio alcanza.
- Cada sección de una página al entrar en pantalla.

## Curvas

- **Entradas y respuestas: `ease-out`.** Arranca rápido y frena: se siente que
  responde al instante. Una curva de referencia:
  `cubic-bezier(0.22, 1, 0.36, 1)`.
- **Salidas: más cortas que las entradas**, con `ease-in` suave o la misma
  `ease-out`. Lo que se va no merece la atención de lo que llega.
- **Movimiento en pantalla (de A a B): `ease-in-out`** moderado,
  `cubic-bezier(0.65, 0, 0.35, 1)`.
- **Gestos y arrastres: spring.** Cuando el movimiento sigue al dedo o lo
  suelta, una curva de resorte críticamente amortiguada (sin rebote visible)
  conserva la velocidad del gesto. Rebote solo si el tema es lúdico y el brief
  lo permite.
- **Nunca `linear`** salvo en lo que gira o avanza sin fin (un indicador de
  progreso indeterminado).

## Duraciones

- Respuesta al toque: **80-120 ms**.
- Elementos chicos (tooltip, menú, toggle): **120-200 ms**.
- Paneles, hojas y modales: **200-300 ms** de entrada; la salida, un tercio
  menos.
- Nada de la interfaz pasa de **400 ms**; el momento firma de una página de
  presentación puede llegar a 600-800 ms porque ocurre una vez.
- Cuanto más grande el recorrido, algo más de tiempo; cuanto más frecuente la
  acción, menos.

## Qué propiedades

- Animá solo **`transform` y `opacity`**: no disparan layout y van fluidas.
- **Nunca `transition: all`**: declarás cada propiedad que se mueve.
- Para cambios de alto, usá `grid-template-rows: 0fr → 1fr` o una
  transformación, no `height: auto` animado a mano.
- **Nada aparece desde `scale(0)`**: un elemento que nace de un punto se ve
  como un error. Partí de `scale(0.95)` a `0.98` con `opacity: 0`.
- Las sombras y desenfoques animados cuestan: si hacen falta, animá la
  `opacity` de una capa con la sombra ya puesta.

## Respuesta táctil

- **Presionar: `scale(0.97)`** en botones y tarjetas tocables, en 80-120 ms,
  con vuelta a `scale(1)` al soltar. Es la señal más barata de que algo se
  tocó.
- El estado activo se ve también sin animación (cambio de fondo o de borde):
  la escala acompaña, no reemplaza.
- El hover es un extra de escritorio, nunca la única forma de descubrir una
  acción. En táctil, `@media (hover: hover)` lo encierra.
- Un control que dispara algo lento muestra su estado (cargando, hecho) en el
  mismo control, sin mover el layout.

## Coreografía: un solo momento firma

- Cada vista tiene **como mucho un momento orquestado**: la entrada del hero,
  la apertura del producto, la confirmación de la acción principal. Ese momento
  puede escalonar sus partes (30-60 ms entre elementos, no más de 4-5 pasos).
- **Nada de entradas repetidas por bloque**: el fade con slide-up en cada
  sección, el escalonado de cada lista y la transición de hover en cada
  tarjeta son el cliché, no la firma.
- Lo que se mueve junto se mueve con la misma curva y la misma dirección. Dos
  curvas distintas en un mismo gesto se leen como desprolijidad.
- La dirección tiene sentido: lo que se abre desde un botón crece desde ese
  botón (`transform-origin`), lo que se descarta sale hacia donde se arrastró.

## Interrumpibilidad

- Toda animación se puede interrumpir: si el usuario vuelve a tocar, cierra o
  navega a mitad de camino, el elemento sale desde donde está, no salta al
  final ni espera a terminar.
- Preferí transiciones CSS (se revierten desde el valor actual) a animaciones
  con `@keyframes` para estados que el usuario puede revertir.
- Nunca bloquees la interacción mientras algo anima: el botón siguiente ya
  responde.

## Reducción de movimiento

Con `prefers-reduced-motion: reduce`:

- **El cambio de estado se conserva; el viaje se quita.** Un panel que se
  deslizaba aparece con un fundido corto (100-150 ms) o directo; una fila
  borrada desaparece sin colapsar animada. El usuario sigue viendo que algo
  cambió.
- Se apagan el parallax, el scroll animado, los loops decorativos, los
  autoplay y las entradas al hacer scroll.
- Se mantiene la respuesta mínima al toque si es solo de color u opacidad.
- No alcanza con `animation: none` global: revisá que ningún estado quede
  invisible porque dependía de una animación para llegar a `opacity: 1`.

```css
@media (prefers-reduced-motion: reduce) {
  .panel { transition: opacity 120ms ease-out; transform: none; }
}
```

## Evitar

- Animar por defecto: cada elemento con su entrada.
- Hover con transición en cada tarjeta de una grilla.
- Duraciones de 500 ms o más en interfaz que se usa a diario.
- Rebotes y elásticos sin que el tema lo pida.
- Scroll secuestrado o velocidades de scroll alteradas.
- Animaciones que esconden contenido hasta terminar.
