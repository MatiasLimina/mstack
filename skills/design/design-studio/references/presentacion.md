# Guía de presentación

Guía de los diseñadores y de la crítica de [design-studio](../SKILL.md) para las
**Pantallas de presentación**: landings, portfolios, sitios institucionales,
páginas de producto y de precios. Son pantallas que se leen de arriba abajo una
vez, no herramientas que se usan cien veces por día. En una **Pantalla de
operación** esta guía no se aplica: va la [referencia de operación](operacion.md).

Se suma al [núcleo de oficio](oficio.md) y no lo reemplaza: la precedencia de
fuentes, los clichés, las dos pasadas, la jerarquía, las superficies, el piso
WCAG AA, el microcopy y las cuatro pruebas viven allá. El movimiento de la
página (entradas, scroll, hover) vive en la [guía de movimiento](movimiento.md).
Acá va solo lo propio de presentación.

## La página es un argumento

Una landing no es un inventario de secciones: es un argumento con orden. Antes
de componer, escribí en el plan la secuencia en una línea por tramo, con el
verbo de cada uno:

1. **Afirmar**: qué es y para quién, en el primer viewport.
2. **Probar**: la evidencia más fuerte (el producto en uso, un caso, un número
   con fuente).
3. **Explicar**: cómo funciona, solo lo necesario para creerle a la prueba.
4. **Resolver la duda**: la objeción principal (precio, riesgo, esfuerzo).
5. **Pedir**: una sola acción, con el mismo verbo que el CTA del inicio.

Si dos tramos dicen lo mismo, uno sobra. Si un tramo no tiene verbo, es relleno.
El orden puede cambiar según el brief; lo que no cambia es que cada tramo
avance el argumento.

## Ritmo de scroll

El ritmo es la alternancia, no la repetición:

- **Cambiá la densidad de un tramo al siguiente.** Un tramo abierto (una frase
  grande y aire) seguido de uno denso (detalle, tabla, pasos), y de nuevo
  abierto. Tres tramos seguidos con la misma altura y el mismo hueco se leen
  como una plantilla.
- **Cambiá el eje.** Alterná composiciones: texto a la izquierda e imagen a la
  derecha, después una banda a todo ancho, después una columna angosta centrada
  de lectura. No invertir el mismo bloque espejado tres veces.
- **Un tramo memorable, no seis.** Elegí el momento de la página que se lleva
  el gesto fuerte (escala, color, imagen a sangre) y dejá los demás serenos.
- **El espacio entre tramos también es escala.** No uses un único `padding`
  vertical para todas las secciones: el hueco antes del cierre puede ser el
  doble que entre dos tramos de explicación.

## Composición asimétrica

La grilla simétrica de tres columnas iguales es el default. Usá la grilla para
romperla con intención:

- Una grilla de 12 columnas permite pesos como 7/5, 8/4 o 5/7 en lugar de 6/6.
  Elegí la proporción por lo que afirma: el lado ancho es el que manda.
- Dejá que un elemento cruce el borde de su columna o del viewport (una imagen
  que sangra, un título que invade el margen) cuando sea el gesto del tramo.
- Alineá a una línea fuerte de la grilla y dejá el otro lado libre. El
  centrado general hace todo igual de importante.
- Agrupá por proximidad antes que por cajas: un tramo sin tarjetas, con
  contenido alineado y aire, suele leerse mejor que el mismo contenido en
  rectángulos con borde.

## Tipografía display con carácter

En presentación la tipografía es la primera imagen de la marca:

- **Una display con personalidad** para los títulos grandes, elegida por el
  tema (una grotesca condensada, una serif de contraste, una de ancho variable),
  y una de texto calma para el cuerpo. Si la display podría estar en cualquier
  landing de su rubro, cambiala.
- **Escala amplia.** La razón expresiva del núcleo (1,333 o más) y un salto real
  entre el título del hero y el resto: un título de 72-120 px en escritorio
  junto a cuerpo de 17-19 px. En móvil, bajá con `clamp()` sin que pierda el
  salto.
- **Componé el título.** Cortes de línea decididos a mano (`<br>` o
  `text-wrap: balance`), tracking negativo en los tamaños grandes, interlineado
  cerrado (0,95-1,1) en display. Un título de tres líneas que cortó el
  navegador se nota.
- **Ancho de lectura de 60-75 caracteres** en los tramos de texto largo.

## Hero

El primer viewport carga la afirmación y la acción, no un resumen de todo:

- **Una afirmación concreta** con el vocabulario del producto, no un eslogan
  que sirva para cualquiera. El subtítulo dice para quién y qué cambia.
- **Una acción principal** y como mucho una secundaria más débil (enlace, no un
  segundo botón igual de fuerte).
- **Una imagen que pruebe**: el producto real, su resultado o su material. Una
  ilustración genérica de personas con laptops no prueba nada.
- **Evitá el hero de plantilla**: título centrado, dos botones, captura del
  producto inclinada con sombra y logos grises de clientes debajo. Si el brief
  lo pide, se hace; si no, es un default.

## Secciones sin grilla de tarjetas

La fila de tres o cuatro tarjetas iguales (ícono, título, dos líneas) es la
sección más repetida de la web generada. Alternativas según el contenido:

- **Lista con jerarquía**: un beneficio principal grande y los demás en una
  lista compacta debajo.
- **Paso a paso real**: si hay una secuencia, mostrala como secuencia (línea de
  tiempo, pasos con la pantalla de cada uno), no como tarjetas paralelas.
- **Comparación**: antes y después, con y sin el producto, en dos columnas
  desparejas.
- **Un caso**: una historia concreta de un cliente con su número, en lugar de
  seis frases de beneficio.
- **Tabla**: en precios y especificaciones, una tabla bien compuesta compara
  mejor que tarjetas.

Si el contenido realmente son ítems paralelos, variá el peso: uno destacado y
el resto subordinado.

## Precios

- El plan recomendado se distingue por posición y peso, no por un degradado ni
  un "MÁS POPULAR" en mayúsculas con tracking.
- El precio con números tabulares, la unidad y el período visibles junto al
  número, y la diferencia entre planes en palabras del usuario.
- La objeción de precio (prueba, cancelación, facturación) se responde al lado
  del precio, no en una sección de preguntas al final.

## Voz de producto

El microcopy del núcleo vale; en presentación suma esto:

- **Escribí sustantivos y verbos del rubro.** "Cerrá la caja del día en dos
  minutos" dice más que "Simplificá tu gestión".
- **Un número con fuente o ninguno.** Cifras redondas de adorno ("+10.000
  equipos") sin respaldo son relleno; si falta el dato real, marcalo.
- **Testimonios reales o ninguno.** Si no los hay, el tramo de prueba usa el
  producto en uso.

## Evitar en presentación

Se suma a la lista de evitar del núcleo:

- El hero de plantilla descripto arriba.
- Filas de tarjetas idénticas como forma de cada sección.
- Todas las secciones con la misma altura, el mismo padding y el mismo
  centrado.
- Bandas de logos grises sin que el brief los pida.
- Un CTA distinto en cada tramo ("Empezá", "Probalo", "Unite"): una acción, un
  verbo.
- Secciones de relleno (FAQ genérica, "Por qué elegirnos") que no responden una
  duda real del brief.
