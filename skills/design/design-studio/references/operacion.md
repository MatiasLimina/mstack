<!-- Origen: Dammyjay93/interface-design, .claude/skills/interface-design/SKILL.md @ 2f9be32 (MIT, Damola Akinleye). Ver NOTICE.md.
     Cambios: destilado y traducido al español; se quitan la memoria propia (system.md), los comandos de review y
     deslop, el flujo de trabajo y la guía de "usar lo que existe"; se agrega la ficha de oficio del estudio; los
     fundamentos transversales (jerarquía, superficies, tokens, estados y pulido) pasan al núcleo de oficio. -->

# Referencia de operación

Guía de Neon (paso 2) y de los diseñadores (paso 4) de [design-studio](../SKILL.md)
para las **Pantallas de operación**: dashboards, paneles de admin, herramientas,
pantallas de configuración e interfaces de datos. En una **Pantalla de
presentación** (landing, sitio, marketing, precios) esta referencia no se aplica.

Se suma al [núcleo de oficio](oficio.md) y no lo reemplaza: la precedencia de
fuentes, los clichés, las dos pasadas, los fundamentos de jerarquía y superficies,
el piso WCAG AA, el microcopy y las cuatro pruebas viven allá y siguen valiendo.
Acá va solo lo propio de operación.

## El problema

Vas a generar una salida genérica. Viste miles de dashboards y esos patrones
pesan: podés explorar el dominio, nombrar una firma y declarar la intención, y aun
así entregar una plantilla (colores cálidos sobre estructuras frías, tipografías
amables sobre layouts genéricos). La intención vive en la prosa, pero el código
sale de patrones, y en esa brecha ganan los defaults.

**La vara:** si otro modelo, ante un pedido parecido, produciría casi lo mismo
que vos, fallaste. No se trata de ser distinto porque sí: la interfaz tiene que
salir de *este* usuario, *esta* tarea y *este* mundo.

En una herramienta, los defaults se disfrazan de infraestructura, de lo que "solo
tiene que funcionar":

- **La navegación parece andamiaje.** Pero es el producto: dónde estás, a dónde
  podés ir, qué importa. Una página flotando en el vacío es una demo de
  componentes, no software.
- **Los datos parecen presentación.** Un número en pantalla no es diseño: ¿qué
  significa para quien lo mira? Un anillo de progreso y una etiqueta apilada
  muestran ambos "3 de 10", pero uno cuenta algo y el otro llena espacio.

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

## Expresión de datos y métricas

Cada patrón tiene infinitas expresiones; no hay dos herramientas iguales. Una
métrica puede ser un número héroe, un dato en línea, un sparkline, un indicador,
una barra de progreso, un delta o una insignia de tendencia. Elegí la que responde
la pregunta de quien mira: ¿cuánto?, ¿va mejor o peor?, ¿contra qué?, ¿tengo que
hacer algo? La misma barra lateral, la misma grilla de tarjetas y las mismas cajas
de "ícono a la izquierda, número grande, rótulo chico" delatan una salida generada.
Antes de construir preguntate cuál es LA cosa que el usuario hace acá y qué
producto resuelve algo parecido con brillantez.

**El color vive en algún lado.** Caminá por la versión física del espacio: qué
materiales, qué luz, qué objetos. La paleta tiene que sentirse como si saliera DE
algún lado, no aplicada SOBRE algo. Además de la temperatura, preguntate si es
callada o ruidosa, densa o espaciosa, seria o juguetona, geométrica u orgánica: una
terminal de trading y una app de meditación son "enfocadas", pero de maneras muy
distintas.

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

## Evitar en operación

Se suma a la lista de evitar del núcleo:

- Una página sin navegación que diga dónde estás y a dónde podés ir.
- La fila de tarjetas KPI idénticas (ícono, número grande, rótulo chico) como
  apertura de cualquier dashboard.
- Métricas sin referencia: un número sin período, meta, delta o comparación no
  dice si hay que hacer algo.
- Gráficos de adorno: si una tabla o un número en línea responden mejor, el
  gráfico sobra.
- Barra lateral de otro color que el lienzo, o más ancha que lo que su contenido
  pide.
- Densidad de folleto en una herramienta de uso diario: padding de landing en
  tablas y formularios que se recorren cien veces por día.
