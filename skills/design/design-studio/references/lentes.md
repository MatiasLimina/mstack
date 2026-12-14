# Catálogo de lentes

Las **Lentes** son directivas puntuales de elevación: la crítica de
[design-studio](../SKILL.md) receta una o dos sobre un prototipo tibio y el
diseñador la aplica en un eje concreto. Los nombres son seis verbos fijos en
inglés para que la receta sea corta y sin ambigüedad; la guía de cada una va en
español.

Cada lente se apoya en el [núcleo de oficio](oficio.md) y en las guías hermanas
([presentación](presentacion.md), [movimiento](movimiento.md),
[móvil](movil.md), [operación](operacion.md)): no agrega reglas nuevas, dice
qué palanca de esas guías mover y hasta dónde. La precedencia de fuentes del
núcleo manda también acá: una lente nunca contradice el brief, las reglas del
proyecto ni el **Gusto personal**.

Cómo se usan:

- **Recetá por síntoma, no por gusto.** La crítica nombra el síntoma observado y
  la lente que lo trata. "Le falta algo" no es un síntoma.
- **Una o dos por ronda.** Más lentes a la vez se pisan (`distill` y `delight`
  tiran para lados opuestos).
- **El criterio de salida decide**, no la sensación: si se cumple, la lente
  terminó.

## `distill`

Quitar hasta que quede lo esencial.

### Síntomas

- Más de un punto focal compite en la misma vista.
- Elementos que se repiten en otra parte de la pantalla (el mismo dato dos
  veces, dos botones que hacen lo mismo).
- Decoración que no comunica: íconos al lado de cada título, divisores entre
  todo, insignias sin información.
- Al describir la pantalla en una frase, la mitad de lo que hay no entra.

### Cambios

- Listá cada elemento y su trabajo; borrá los que no tienen uno.
- Juntá lo duplicado en un solo lugar.
- Pasá lo secundario a un segundo nivel (un menú, un detalle expandible, otra
  pantalla).
- Cambiá bordes y cajas por espacio y alineación.
- Reducí la paleta al neutro, un secundario y un acento.

### Qué no romper

- Ninguna acción que el usuario necesita en esta vista desaparece: se mueve,
  no se borra.
- Los estados (error, vacío, carga) y el foco visible siguen ahí.
- La información que justifica la decisión del usuario (precio, plazo, riesgo)
  queda visible.

### Criterio de salida

- Un solo punto focal identificable al entrecerrar los ojos.
- Cada elemento restante tiene un trabajo que podés nombrar en pocas palabras.
- La pantalla se describe en una frase sin dejar afuera nada importante.

## `bolder`

Subir el contraste de las decisiones: escala, peso y color con convicción.

### Síntomas

- Todo tiene tamaño y peso parecidos: la jerarquía es plana.
- La razón de la escala tipográfica es tímida (pasos de 1 o 2 px).
- El acento aparece tan diluido o tan repartido que no guía.
- Pasa la prueba del swap: con la tipografía y el layout de siempre, nada
  cambia.

### Cambios

- Agrandá el punto focal un paso o dos de la escala y achicá lo que lo rodea.
- Subí la razón de la escala (de 1,2 a 1,333 o más en presentación).
- Concentrá el acento en un solo lugar y sacáselo al resto.
- Usá peso además de tamaño: el título más pesado, el meta más liviano.
- Dejá que un elemento rompa la grilla o sangre al borde, uno solo.

### Qué no romper

- El contraste WCAG AA del texto y de los controles.
- La legibilidad del cuerpo: el texto de lectura no se agranda ni se pone en
  display.
- La densidad que pide una **Pantalla de operación**: en una herramienta,
  `bolder` sube la jerarquía, no el tamaño de todo.
- Lo que el brief fijó (marca, paleta, tipografía).

### Criterio de salida

- Al entrecerrar los ojos se distinguen al menos tres niveles de jerarquía.
- El acento ocupa cerca del 10 % de la vista y marca lo principal.
- La prueba del swap falla a favor: con la tipografía de siempre, se pierde
  algo reconocible.

## `typeset`

Componer la tipografía como diseño, no como contenedor.

### Síntomas

- La tipografía es la de sistema o la de siempre sin que el brief lo pida.
- Líneas de cuerpo de más de 80 caracteres o de menos de 40.
- Títulos cortados por el navegador en lugares torpes, con viudas.
- Interlineado y tracking por defecto en todos los tamaños.
- Números que bailan en columnas o contadores.

### Cambios

- Elegí la display y la de texto por el tema y escribí el rol de cada una.
- Fijá una escala con razón y aplicala sin valores sueltos.
- Ajustá el interlineado por tamaño (cerrado en display, cerca de 1,5 en
  cuerpo) y el tracking negativo en los títulos grandes.
- Componé los cortes de los títulos (`text-wrap: balance` o cortes a mano) y
  `text-wrap: pretty` en el cuerpo.
- Limitá el ancho de lectura a 60-75 caracteres y poné números tabulares donde
  cambian.

### Qué no romper

- La tipografía que fijó el brief, las reglas del proyecto o el **Gusto
  personal**.
- El tamaño mínimo de lectura y la escala del sistema en móvil.
- El peso de carga: no más de dos familias y los pesos que se usan.

### Criterio de salida

- Cada tamaño en pantalla pertenece a la escala declarada.
- Ningún título tiene una palabra sola en su última línea.
- El cuerpo se lee entre 60 y 75 caracteres por línea en escritorio.
- Las cifras que cambian están alineadas en columna.

## `delight`

Sumar un momento memorable que pertenezca al producto.

### Síntomas

- La propuesta es correcta pero intercambiable: falla la prueba de signature
  (no hay cinco elementos propios).
- Ningún momento de la experiencia se recordaría al día siguiente.
- Los estados vacíos, las confirmaciones y los errores son texto plano genérico.

### Cambios

- Elegí **un** momento (la acción principal confirmada, el estado vacío, el
  hero) y dale una firma que salga del tema: una ilustración propia, un
  microtexto con la voz del producto, una transición con sentido.
- Llevá el vocabulario y los materiales del tema a un detalle concreto (un
  ícono propio, una textura, un nombre de estado).
- Si la firma es de movimiento, seguí la coreografía de la
  [guía de movimiento](movimiento.md): un solo momento, interrumpible y con
  alternativa reducida.

### Qué no romper

- La velocidad de las tareas frecuentes: el deleite no se interpone en lo que
  se hace cien veces por día.
- La reducción de movimiento y el contraste.
- La seriedad que pide el tema: en un producto financiero o de salud, el
  deleite es precisión y calma, no humor.
- La regla de gastar la audacia en un solo lugar.

### Criterio de salida

- Podés señalar el momento firma y decir de qué parte del tema sale.
- Quitarlo haría a la propuesta más genérica, y agregarlo no hizo más lenta
  ninguna tarea.
- La prueba de signature encuentra cinco elementos concretos.

## `clarify`

Hacer que se entienda sin pensar: qué es, dónde estoy, qué hago ahora.

### Síntomas

- No queda claro cuál es la acción principal o hay dos que compiten.
- Rótulos internos, jerga o abreviaturas donde va el lenguaje del usuario.
- CTAs con verbos vagos ("Enviar", "Continuar").
- El usuario no sabe dónde está ni cómo volver.
- Datos sin referencia: un número sin período, meta o comparación.

### Cambios

- Una acción principal por vista, con verbo concreto, y las demás subordinadas.
- Reescribí rótulos, errores y vacíos con el microcopy del núcleo.
- Hacé visible la ubicación: título de la vista, navegación con el destino
  activo marcado, camino de vuelta.
- Ordená el contenido en el orden de la tarea, no en el de la base de datos.
- Agregá la referencia que falta a cada dato (período, delta, meta).

### Qué no romper

- La densidad que el usuario experto necesita: aclarar no es agregar texto de
  ayuda en todo.
- Los atajos y caminos rápidos que ya existían.
- El tono del producto: claro no es neutro.

### Criterio de salida

- Alguien que no vio la pantalla dice en cinco segundos qué es y qué haría
  primero.
- Cada botón dice qué pasa al tocarlo.
- Cada dato tiene su referencia y cada error dice cómo seguir.

## `harden`

Hacer que la propuesta resista lo real: datos largos, vacíos, errores, teclado,
pantallas chicas.

### Síntomas

- El diseño solo funciona con el contenido ideal del ejemplo.
- Faltan estados: carga, vacío, error, deshabilitado, foco.
- Un nombre largo o un número grande rompe el layout.
- No se puede usar con teclado o el foco no se ve.
- A ancho de teléfono aparece scroll horizontal o se encima texto.

### Cambios

- Probá cada componente con contenido extremo: textos largos, cero ítems,
  mil ítems, cifras de muchos dígitos, idiomas largos.
- Diseñá los estados que faltan con el microcopy útil del núcleo.
- Agregá truncado con alternativa (tooltip, detalle) solo donde perder texto no
  oculta información clave.
- Asegurá el foco visible y el orden de tabulación.
- Revisá el ancho de teléfono, el zoom al 200 % y la reducción de movimiento.

### Qué no romper

- La composición del caso feliz: endurecer no es llenar de cajas y avisos.
- La firma de la propuesta.
- El contenido completo: no se trunca lo que el usuario necesita leer.

### Criterio de salida

- Existen y se ven los estados de carga, vacío, error y deshabilitado de cada
  bloque con datos.
- Ningún contenido extremo de la prueba rompe el layout ni produce scroll
  horizontal.
- Toda acción se completa con teclado y el foco se ve en cada paso.
