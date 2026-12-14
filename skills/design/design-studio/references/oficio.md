<!-- Origen: anthropics/skills, skills/frontend-design @ 41bbe19 (Apache-2.0, Anthropic) y los fundamentos y las cuatro
     pruebas de Dammyjay93/interface-design, .claude/skills/interface-design/SKILL.md @ 2f9be32 (MIT, Damola Akinleye).
     Ver NOTICE.md.
     Cambios: destilado y traducido al español; se quitan las secciones de redacción de interfaz y de memoria de
     sesión; se agregan la precedencia de fuentes del estudio, el formato de las dos pasadas, el piso WCAG AA y las
     reglas de microcopy; los fundamentos de jerarquía, superficies y sistema salen de la referencia de dashboards. -->

# Núcleo de oficio

Guía de los diseñadores y de la crítica de [design-studio](../SKILL.md), y del
pulido de [ui-polish](../../ui-polish/SKILL.md). Vale para cualquier **Tipo de
pantalla** y cualquier **Medio**: frena los clichés visuales de la IA y fija los
fundamentos que separan "se ve diseñado" de "se ve generado". Se usa en el paso 4
(plan en dos pasadas) y en el paso 5 (crítica).

Este núcleo es el único dueño de lo transversal. Los módulos hermanos de esta
carpeta suman lo propio de un tipo de pantalla o de una disciplina y no repiten
lo de acá:

- [Referencia de operación](operacion.md): **Pantallas de operación**
  (dashboards, admin, herramientas).
- [Guía de presentación](presentacion.md): **Pantallas de presentación**
  (landings, portfolios, sitios, precios).
- [Guía de movimiento](movimiento.md): curvas, duraciones, respuesta al toque,
  coreografía y reducción de movimiento, en toda interfaz interactiva.
- [Guía móvil](movil.md): el **Medio** móvil (pulgar, áreas seguras, patrones
  nativos, gestos).
- [Catálogo de lentes](lentes.md): las seis **Lentes** que la crítica receta
  para elevar una propuesta.

## Precedencia de fuentes

Cuando dos fuentes se contradicen, gana la de más arriba:

1. **El brief explícito** del pedido.
2. **Las reglas de gusto del proyecto** (`docs/design/DESIGN.md`).
3. **El Gusto personal** del usuario (`~/.claude/design/gusto-personal.md`).
4. **Los lienzos de referencia.**
5. **Los módulos de oficio**: este núcleo y sus hermanos.

Si el brief o la dirección del diseñador piden uno de los rasgos de abajo con sus
palabras (por ejemplo, "fondo crema con serif y acento terracota"), se hace tal
cual y no se marca. Las listas de este núcleo solo aplican a los ejes que las
fuentes de arriba dejan libres: no gastes esa libertad en un default.

## Partí del tema

Antes de elegir nada, definí el tema concreto: qué es el producto, quién lo usa y
cuál es su trabajo principal. Si el brief no lo dice, proponelo y dejalo escrito
en el plan. Las decisiones distintivas salen del rubro, los materiales y el
vocabulario del tema, no de un estilo genérico: un juguete para chicas de 8 a 11
años y un tablero para analistas financieros no se parecen en nada. Armá el diseño
con el contenido real del brief, no con texto de relleno genérico.

## Clichés de la IA

Cinco familias que aparecen por defecto. Todas son legítimas para algún brief;
son defaults, no decisiones.

1. **Crema y terracota**: fondo crema cálido (cerca de `#F4F1EA`), serif display de alto contraste y acento terracota o arcilla (cerca de `#D97757`).
2. **Negro con un solo acento**: fondo casi negro con un único acento verde ácido o bermellón.
3. **Diario**: layout de periódico con filetes finos, `border-radius` cero y columnas densas.
4. **Kit SaaS de tarjetas**: el contenido cortado en tarjetas idénticas, un mismo radio en todo sin importar la jerarquía, la misma sombra gris suave bajo cada una y degradados como decoración.
5. **Accesorios de plantilla**: aparecen sin importar el tema.
   - Etiqueta en MAYÚSCULAS con tracking amplio sobre cada título.
   - Metadatos unidos con puntos medios (`A · B · C`).
   - Rótulos del tipo `PALABRA — fragmento` con guion largo espaciado.
   - Un casi negro teñido (`#0B0B0B`, `#111`) en lugar del negro.
   - Una tipografía monoespaciada para cada dato chico.
   - Una `→` al final de cada enlace y botón.

También son tells de página generada:

- Resaltar una sola palabra de un título (en cursiva, negrita o de otro color).
- Etiquetas de tipografía innecesarias sobre el contenido.
- Marcadores numerados (`01 / 02 / 03`) cuando el contenido no es una secuencia.
- Un hero con un número grande, una etiqueta chica, estadísticas de apoyo y un acento en degradado.
- Movimiento repetido en cada bloque: los clichés de movimiento están en [movimiento.md](movimiento.md).

## Plan en dos pasadas

Cada diseñador trabaja en dos pasadas y no escribe código hasta cerrar la primera.

**Pasada 1 — plan.** Un plan corto y compacto, escrito antes de construir:

- **Color**: la paleta base en 4 a 6 valores hex con nombre.
- **Tipografía**: las tipografías y el rol de cada una. Una familia o dos; si son dos, claramente distintas. Líneas de menos de 80 caracteres.
- **Layout**: el concepto en una frase por opción y un wireframe en ASCII para comparar. Incluí la alineación (izquierda, centrado, justificado).
- **Principios**: qué hace única a esta propuesta.

**Revisión.** Contrastá el plan con la lista de clichés y con el brief. Si una parte
es lo que producirías para cualquier pedido parecido (probalo: imaginá otro brief
similar y fijate si llegás al mismo lugar), cambiala. Anotá qué cambiaste y por
qué. Un cliché que el brief pidió explícitamente se queda.

**Pasada 2 — construcción.** Recién con el plan revisado, escribí el código y
seguilo. Cuidá la especificidad de los selectores CSS: clases por tipo (`.section`)
y por elemento (`.cta`) se pisan entre sí, sobre todo en el espaciado entre
secciones.

## Jerarquía y composición

Es lo que más separa "se ve diseñado" de "se ve generado". Los defaults producen
planitud: todo del mismo tamaño, peso y espaciado, y el ojo no tiene a dónde ir.

- **Un punto focal por vista.** Cada pantalla tiene una cosa a la que el usuario
  vino. Esa domina por tamaño, contraste, posición o el espacio que la rodea.
  Nombrala antes de construir y hacela ganar; bajá lo demás a propósito.
- **La escala de tipos es una razón, y el peso pesa más que el tamaño.** Elegí una
  razón (cerca de 1,2 para UI densa y calma, 1,25 para la mayoría, 1,333 para la
  expresiva) y subí por pasos; no 15/16/17. Sumá peso y color/opacidad como
  palancas: un mismo tamaño sostiene tres niveles con `valor 600 / primario`,
  `rótulo 500 / secundario`, `meta 400 / atenuado`. Si al entrecerrar los ojos no
  distinguís título, cuerpo y rótulo, la jerarquía es débil.
- **La tipografía es diseño, no contenedor.** El peso de un título y la
  personalidad de una etiqueta definen cómo se siente el producto antes de leer
  una palabra.
- **La densidad es una decisión, en píxeles.** Un bloque con 12-16 px de padding
  se siente banco de trabajo; el mismo con 24 px se siente folleto. Decidila al
  principio, poné los valores y sostenelos.
- **Ritmo espacial: respirá de forma despareja.** Zonas densas que dan paso a
  contenido abierto, elementos pesados contra livianos. Agrupá fuerte lo
  relacionado y dejá aire real entre grupos. Un layout monótono (mismo bloque,
  mismo hueco, misma densidad) es el sonido de que nadie decidió.
- **Las proporciones hablan.** Una columna de 280 px junto a contenido a todo
  ancho dice "esto sirve al contenido"; una de 360 px dice "son pares". Si no
  podés decir qué afirma una proporción, no afirma nada.
- **Distribución y contención.** Más o menos 60/30/10: una superficie neutra
  dominante, un tono secundario y cerca de un 10 % de acento. Un solo acento con
  intención rinde más que cinco sin ella. El gris arma estructura; el color
  *comunica* (estado, acción, identidad). Jerarquía con espacio y peso antes que
  con líneas. En títulos grandes, tracking levemente negativo; en cuerpo,
  interlineado cerca de 1,5.

## Capas y superficies

Es la base de todo y casi no debería notarse: quien mira entiende la estructura
sin pensar en los bordes.

- **Elevación de superficies.** Las superficies se apilan: un menú desplegable
  sobre una tarjeta sobre la página. Armá un sistema numerado (base y niveles
  crecientes) donde cada salto sea de pocos puntos porcentuales de luminosidad; en
  modo oscuro, por ejemplo, base → +7 % → +9 % → +12 %; en claro, agregá sombra en
  lugar de cambiar el color. Un paso solo casi no se ve; apilados, la jerarquía
  aparece.
- **Paneles laterales:** el mismo fondo que el lienzo, no otro color. Un color
  distinto parte el espacio en dos mundos; alcanza con un borde sutil.
- **Menús y popovers:** un nivel por encima de su superficie madre, o se funden.
- **Campos de entrada:** un poco más *oscuros* que el entorno, no más claros: son
  huecos que reciben contenido.
- **Bordes.** Tienen que desaparecer cuando no los buscás y ser encontrables cuando
  los necesitás. Un rgba de baja opacidad se mezcla con el fondo; un hex sólido se
  ve duro. En oscuro, entre `rgba(255,255,255,0.06)` y `0.12`; en claro, un poco
  más. Armá una progresión (estándar, separación suave, énfasis, anillo de foco).
- **Profundidad: elegí UNA estrategia y comprometete.** Solo bordes (limpio,
  técnico, denso), sombras sutiles (cercano), sombras en capas (premium,
  dimensional) o cambios de color de superficie (tintes, sin sombras). No las
  mezcles.
- **Radio de borde como escala.** Chico para campos y botones, mediano para
  tarjetas, grande para modales. No mezcles filoso y suave al azar.
- **Radio concéntrico:** en elementos anidados, radio externo = radio interno +
  padding. El mismo radio en padre e hijo es lo que más hace que algo se sienta
  raro.

## Tokens y estados

- **Tokens semánticos.** Todo color remite a pocos primitivos: texto, superficie,
  borde, marca y semánticos (destructivo, advertencia, éxito). Nada de hex
  sueltos. El nombre también cuenta: `--tinta` y `--pergamino` evocan un mundo;
  `--gray-700` y `--surface-2`, una plantilla.
- **Texto en cuatro niveles:** primario, secundario, terciario y atenuado
  (por defecto, de apoyo, metadato, deshabilitado). Con dos niveles la jerarquía
  queda plana.
- **Espaciado.** Una unidad base (4 u 8 px) y solo múltiplos, escalada por
  contexto: micro (entre íconos), componente, sección y mayor. Valores al azar
  delatan la falta de sistema. El padding es simétrico salvo que el contenido
  pida otra cosa.
- **Modo oscuro.** Las sombras pesan poco: apoyate en bordes. Desaturá un poco los
  semánticos. Misma jerarquía con valores invertidos y un solo matiz, cambiando
  solo la luminosidad entre superficies.
- **Los estados no son opcionales.** Todo elemento interactivo tiene reposo, hover,
  activo, foco y deshabilitado; los datos tienen carga, vacío y error. Un estado
  que falta es lo primero que delata una interfaz inacabada.
- **Números tabulares** (`font-variant-numeric: tabular-nums`) en todo número que
  cambia: contadores, precios, columnas de tablas.
- **Texto:** `text-wrap: balance` en títulos y `text-wrap: pretty` en cuerpo.

## Piso de calidad (WCAG AA)

Se cumple sin anunciarlo, en todo diseño:

- **Contraste AA real:** 4,5:1 para texto normal y 3:1 para texto grande (desde
  24 px, o 18,66 px —14 pt— en negrita) y para bordes de controles, íconos que
  transmiten algo y el anillo de foco. Medilo sobre el fondo real, no sobre el del token.
- **El color nunca es la única señal:** un error, un estado o un enlace se
  distinguen también por texto, ícono o forma.
- **Foco de teclado visible** en todo lo interactivo (`:focus-visible`), con
  contraste suficiente contra su entorno.
- **Movimiento reducido respetado** (`prefers-reduced-motion`): lo que se mueve
  sin que el usuario lo pida se apaga o pasa a un cambio de estado. Curvas,
  duraciones, coreografía y el resto del movimiento viven en la
  [guía de movimiento](movimiento.md).
- **Áreas de toque de 44×44 px** (40 como mínimo); si el control visible es más
  chico, extendelo con un pseudoelemento, sin que dos áreas se superpongan.
- **Responsive hasta el ancho de teléfono**, sin scroll horizontal.
- **Gastá la audacia en un solo lugar:** un elemento memorable y todo lo demás
  sereno. Sacá la decoración que no sirve al brief.

## Microcopy sin relleno

Las palabras también delatan una salida genérica. Escribí con el contenido y el
vocabulario reales del producto:

- **Botones y CTAs con un verbo concreto** que diga qué pasa al tocarlos:
  "Exportar factura", "Reservar turno", no "Enviar", "Continuar" ni "Empezar"
  sueltos. El mismo verbo en el botón y en la confirmación que le sigue.
- **Errores útiles:** qué pasó, en palabras del usuario, y cómo seguir. "No
  pudimos guardar: la fecha de vencimiento es anterior a hoy" y no "Ocurrió un
  error". Nunca culpes al usuario ni muestres códigos internos solos.
- **Estados vacíos útiles:** qué va a aparecer acá y la primera acción para que
  aparezca. Un vacío es una puerta, no un callejón.
- **Fuera los titulares vacíos:** "Bienvenido a…", "Todo lo que necesitás",
  "Llevá tu X al siguiente nivel", "Potenciá tu…" y sus parientes. Si el título
  podría ir en cualquier producto, reescribilo con lo que este hace.
- **Nada de relleno:** ni lorem ipsum, ni testimonios inventados, ni cifras de
  adorno. Si falta el contenido real, usá uno plausible del tema y marcalo.

## Evitar

- Bordes duros: si es lo primero que ves, son demasiado fuertes.
- Saltos de superficie dramáticos: la elevación es un susurro.
- Jerarquía plana, layout monótono y espaciado inconsistente.
- Estrategias de profundidad mezcladas.
- Estados que faltan (hover, foco, deshabilitado, carga, vacío, error).
- Sombras proyectadas dramáticas, radios grandes en elementos chicos y bordes
  decorativos gruesos.
- Degradados y color de decoración: el color tiene que significar algo.
- Varios acentos: diluyen el foco. Distintos matices por superficie: un matiz,
  otra luminosidad.
- Tipografía por defecto (la de sistema o Inter) y jerarquía solo por tamaño.
- Trucos estructurales: márgenes negativos que deshacen el padding del padre,
  `calc()` de escape o posicionamiento absoluto para esquivar el flujo.

## Las cuatro pruebas

Corrélas sobre tu resultado antes de entregarlo; si alguna falla, iterá.

- **Swap**: cambiá tu tipografía por la de siempre y tu layout por una plantilla estándar. Si nada se siente distinto, ahí usaste el default.
- **Squint**: entrecerrá los ojos. La jerarquía tiene que seguir legible (qué está sobre qué, dónde se dividen las secciones) y nada debe saltar con dureza.
- **Signature**: señalá cinco elementos concretos donde aparezca tu firma. "La sensación general" no cuenta.
- **Token**: leé tus variables CSS en voz alta. ¿Pertenecen al mundo de este producto o podrían ser de cualquier proyecto?
