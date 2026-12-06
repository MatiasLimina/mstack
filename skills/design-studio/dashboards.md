<!-- Origen: Dammyjay93/interface-design, .claude/skills/interface-design/SKILL.md @ 2f9be32 (MIT, Damola Akinleye). Ver NOTICE.md.
     Cambios: destilado y traducido al español; se quitan la memoria propia (system.md), los comandos de review y
     deslop, el flujo de trabajo y la guía de "usar lo que existe"; se agrega la ficha de oficio del estudio y la
     regla de precedencia del brief. -->

# Referencia de dashboards

Guía de Neon (paso 2) y de los diseñadores (paso 4) de [design-studio](SKILL.md)
para las **pantallas de operación**: dashboards, paneles de admin, herramientas,
pantallas de configuración e interfaces de datos. En una **pantalla de
presentación** (landing, sitio, marketing, precios) esta referencia no se aplica.
Se suma a la [referencia de oficio](oficio.md) y no la reemplaza: los clichés, las
dos pasadas y las cuatro pruebas siguen valiendo.

**Lo que el brief pide explícitamente le gana a esta referencia**, igual que en la
de oficio.

## El problema

Vas a generar una salida genérica. Viste miles de dashboards y esos patrones
pesan: podés explorar el dominio, nombrar una firma y declarar la intención, y aun
así entregar una plantilla (colores cálidos sobre estructuras frías, tipografías
amables sobre layouts genéricos). La intención vive en la prosa, pero el código
sale de patrones, y en esa brecha ganan los defaults.

**La vara:** si otro modelo, ante un pedido parecido, produciría casi lo mismo
que vos, fallaste. No se trata de ser distinto porque sí: la interfaz tiene que
salir de *este* usuario, *esta* tarea y *este* mundo.

## Dónde se esconden los defaults

Se disfrazan de infraestructura, de lo que "solo tiene que funcionar":

- **La tipografía parece un contenedor.** Pero es el diseño: el peso de un título
  y la personalidad de una etiqueta definen cómo se siente el producto antes de
  leer una palabra.
- **La navegación parece andamiaje.** Pero es el producto: dónde estás, a dónde
  podés ir, qué importa. Una página flotando en el vacío es una demo de
  componentes, no software.
- **Los datos parecen presentación.** Un número en pantalla no es diseño: ¿qué
  significa para quien lo mira? Un anillo de progreso y una etiqueta apilada
  muestran ambos "3 de 10", pero uno cuenta algo y el otro llena espacio.
- **Los nombres de tokens parecen un detalle.** `--tinta` y `--pergamino` evocan
  un mundo; `--gray-700` y `--surface-2` evocan una plantilla. Quien lea solo tus
  tokens tendría que poder adivinar qué producto es.

No hay decisiones estructurales: todo es diseño. En el momento en que dejás de
preguntar "¿por qué esto?", mandan los defaults.

## Exploración del dominio (paso 2, Neon)

Neon la escribe en el brief **antes de proponer ninguna dirección**. El camino
genérico es tipo de tarea → plantilla visual → tema; el camino de oficio es tipo de
tarea → dominio del producto → firma → estructura y expresión. Cuatro salidas:

- **Dominio**: conceptos, metáforas y vocabulario del mundo del producto. No son
  funcionalidades, son territorio. Mínimo 5.
- **Mundo de color**: qué colores existen de forma natural ahí. No "cálido" o
  "frío": si el producto fuera un espacio físico, qué verías. Mínimo 5.
- **Firma**: un elemento (visual, estructural o de interacción) que solo podría
  existir para ESTE producto. Si no podés nombrar uno, seguí explorando.
- **Defaults descartados**: 3 elecciones obvias para este tipo de interfaz,
  visuales Y estructurales, cada una con su alternativa. No podés evitar un patrón
  que no nombraste.

**Prueba:** leé la propuesta sin el nombre del producto. ¿Alguien podría decir para
qué es? Si no, explorá más a fondo.

Las direcciones de los tres diseñadores salen de esta exploración y se distinguen
entre sí; las que dio el usuario se respetan tal cual.

## Intención primero

Cada diseñador responde esto antes de tocar código, en pocas líneas:

- **¿Quién es esta persona?** No "los usuarios": la persona real. Dónde está
  cuando abre esto, qué hizo hace cinco minutos y qué va a hacer después. Una
  docente a las 7 de la mañana no es un desarrollador depurando a medianoche.
- **¿Qué tiene que lograr?** El verbo: corregir estas entregas, encontrar el
  despliegue roto, aprobar el pago. La respuesta decide qué lidera, qué sigue y
  qué se esconde.
- **¿Cómo tiene que sentirse?** Con palabras que signifiquen algo. "Limpio y
  moderno" no dice nada: ¿cálido como un cuaderno, frío como una terminal, denso
  como un piso de operaciones, calmo como una app de lectura?

**La intención es sistémica.** Decir "cálido" y usar colores fríos no es cumplirla:
si es cálida, lo son las superficies, el texto, los bordes, los acentos y la
tipografía. Si es densa, lo son el espaciado, el tamaño de letra y la arquitectura
de la información. Para cada decisión tenés que poder decir *por qué*; "es lo
común" o "funciona" significa que usaste el default.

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
- **La densidad es una decisión, en píxeles.** Un panel de herramienta con 12-16 px
  de padding se siente banco de trabajo; la misma tarjeta con 24 px se siente
  folleto. Decidila al principio, poné los valores y sostenelos.
- **Ritmo espacial: respirá de forma despareja.** Zonas de control densas que dan
  paso a contenido abierto, elementos pesados contra livianos. Agrupá fuerte lo
  relacionado y dejá aire real entre grupos. Un layout monótono (misma tarjeta,
  mismo hueco, misma densidad) es el sonido de que nadie decidió.
- **Las proporciones hablan.** Una barra lateral de 280 px junto a contenido a todo
  ancho dice "la navegación sirve al contenido"; una de 360 px dice "son pares". Si
  no podés decir qué afirma una proporción, no afirma nada.
- **Distribución y contención.** Más o menos 60/30/10: una superficie neutra
  dominante, un tono secundario y cerca de un 10 % de acento. Un solo acento con
  intención rinde más que cinco sin ella. El gris arma estructura; el color
  *comunica* (estado, acción, identidad). Jerarquía con espacio y peso antes que
  con líneas. En títulos grandes, tracking levemente negativo; en cuerpo,
  interlineado cerca de 1,5.

## Capas y superficies

Es la base de todo y casi no debería notarse: cuando mirás el panel de Vercel no
pensás "lindos bordes", simplemente entendés la estructura.

- **Elevación de superficies.** Las superficies se apilan: un menú desplegable
  sobre una tarjeta sobre la página. Armá un sistema numerado (base y niveles
  crecientes) donde cada salto sea de pocos puntos porcentuales de luminosidad; en
  modo oscuro, por ejemplo, base → +7 % → +9 % → +12 %; en claro, agregá sombra en
  lugar de cambiar el color. Un paso solo casi no se ve; apilados, la jerarquía
  aparece.
- **Barras laterales:** el mismo fondo que el lienzo, no otro color. Un color
  distinto parte el espacio en "mundo de la barra" y "mundo del contenido"; alcanza
  con un borde sutil.
- **Menús y popovers:** un nivel por encima de su superficie madre, o se funden.
- **Campos de entrada:** un poco más *oscuros* que el entorno, no más claros: son
  huecos que reciben contenido.
- **Bordes.** Tienen que desaparecer cuando no los buscás y ser encontrables cuando
  los necesitás. Un rgba de baja opacidad se mezcla con el fondo; un hex sólido se
  ve duro. En oscuro, entre `rgba(255,255,255,0.06)` y `0.12`; en claro, un poco
  más. Armá una progresión (estándar, separación suave, énfasis, anillo de foco).

## Expresión infinita

Cada patrón tiene infinitas expresiones; no hay dos interfaces iguales. Una métrica
puede ser un número héroe, un dato en línea, un sparkline, un indicador, una barra
de progreso, un delta o una insignia de tendencia. La misma barra lateral, la misma
grilla de tarjetas y las mismas cajas de "ícono a la izquierda, número grande,
rótulo chico" delatan una salida generada. Antes de construir preguntate cuál es LA
cosa que el usuario hace acá y qué producto resuelve algo parecido con brillantez.

**El color vive en algún lado.** Caminá por la versión física del espacio: qué
materiales, qué luz, qué objetos. La paleta tiene que sentirse como si saliera DE
algún lado, no aplicada SOBRE algo. Además de la temperatura, preguntate si es
callada o ruidosa, densa o espaciosa, seria o juguetona, geométrica u orgánica: una
terminal de trading y una app de meditación son "enfocadas", pero de maneras muy
distintas.

## Fundamentos del sistema

- **Tokens.** Todo color remite a pocos primitivos: texto, superficie, borde, marca
  y semánticos (destructivo, advertencia, éxito). Nada de hex sueltos.
- **Texto en cuatro niveles:** primario, secundario, terciario y atenuado
  (por defecto, de apoyo, metadato, deshabilitado). Con dos niveles la jerarquía
  queda plana.
- **Espaciado.** Una unidad base (4 u 8 px) y solo múltiplos, escalada por contexto:
  micro (entre íconos), componente, sección y mayor. Valores al azar delatan la
  falta de sistema. El padding es simétrico salvo que el contenido pida otra cosa.
- **Profundidad: elegí UNA estrategia y comprometete.** Solo bordes (limpio, técnico,
  denso), sombras sutiles (cercano), sombras en capas (premium, dimensional) o
  cambios de color de superficie (tintes, sin sombras). No las mezcles.
- **Radio de borde como escala.** Chico para campos y botones, mediano para
  tarjetas, grande para modales. No mezcles filoso y suave al azar.
- **Modo oscuro.** Las sombras pesan poco: apoyate en bordes. Desaturá un poco los
  semánticos. Misma jerarquía con valores invertidos y un solo matiz, cambiando
  solo la luminosidad entre superficies.

## Pulido

- **Radio concéntrico:** en elementos anidados, radio externo = radio interno +
  padding. El mismo radio en padre e hijo es lo que más hace que algo se sienta
  raro.
- **Números tabulares** (`font-variant-numeric: tabular-nums`) en todo número que
  cambia: contadores, precios, columnas de tablas.
- **Los estados no son opcionales.** Todo elemento interactivo tiene reposo, hover,
  activo, foco y deshabilitado; los datos tienen carga, vacío y error. Un estado
  que falta es lo primero que delata una interfaz inacabada.
- **Áreas de toque de 44×44 px** (40 como mínimo); si el control visible es más
  chico, extendelo con un pseudoelemento, sin que dos áreas se superpongan.
- **Texto:** `text-wrap: balance` en títulos y `text-wrap: pretty` en cuerpo.
- **Movimiento:** menos de 300 ms; curva ease-out personalizada, nunca ease-in;
  `transform: scale(0.97)` al presionar; nada aparece desde `scale(0)`; animá solo
  `transform` y `opacity`, y nunca `transition: all`; sin animación en lo que se
  repite cien veces por día; respetá `prefers-reduced-motion`.

## Ficha de oficio

Cada diseñador la escribe al principio de su `decisiones.md` (paso 4), después del
plan de dos pasadas. Una línea por campo, **cada una con su porqué**:

```
Intención:   [quién es la persona, qué tiene que lograr, cómo tiene que sentirse]
Punto focal: [el elemento que lidera y cómo gana: tamaño, peso, contraste, espacio]
Profundidad: [solo bordes / sombras sutiles / sombras en capas / cambios de superficie]
Superficies: [la escala de elevación y por qué esa temperatura]
Espaciado:   [la unidad base y la densidad elegida, en píxeles]
```

Si no podés explicar el porqué de un campo, usaste el default: frená y repensalo.

## Evitar

- Bordes duros: si es lo primero que ves, son demasiado fuertes.
- Saltos de superficie dramáticos: la elevación es un susurro.
- Jerarquía plana, layout monótono y espaciado inconsistente.
- Estrategias de profundidad mezcladas.
- Estados que faltan (hover, foco, deshabilitado, carga, vacío, error).
- Sombras proyectadas dramáticas, radios grandes en elementos chicos y bordes
  decorativos gruesos.
- Degradados y color de decoración: el color tiene que significar algo.
- Varios acentos: diluyen el foco. Distintos matices por superficie: un matiz, otra
  luminosidad.
- Tipografía por defecto (la de sistema o Inter) y jerarquía solo por tamaño.
- Trucos estructurales: márgenes negativos que deshacen el padding del padre,
  `calc()` de escape o posicionamiento absoluto para esquivar el flujo.
