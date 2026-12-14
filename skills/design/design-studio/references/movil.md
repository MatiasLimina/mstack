# Guía móvil

Guía de los diseñadores y de la crítica de [design-studio](../SKILL.md) cuando el
**Medio** es móvil, en la fase de diseño: el prototipo tiene que parecer una app
de iOS o Android, no una página web encogida. No cubre la implementación nativa.

Se suma al [núcleo de oficio](oficio.md) y no lo reemplaza: jerarquía, tokens,
estados, el piso WCAG AA y el microcopy viven allá. El movimiento (curvas, toque,
reducción de movimiento) vive en la [guía de movimiento](movimiento.md). Acá va
solo lo propio del teléfono.

## Ergonomía del pulgar

El teléfono se usa con una mano la mayor parte del tiempo. Dividí la pantalla en
tres zonas:

- **Fácil (tercio inferior, centro):** la acción principal, la navegación entre
  secciones y lo que se toca seguido.
- **Estirada (centro y laterales altos):** contenido y acciones secundarias.
- **Difícil (esquinas superiores):** lo que se toca poco: ajustes, cerrar,
  editar. Nunca la acción principal.

Consecuencias de diseño:

- La acción principal va abajo: un botón a lo ancho sobre el indicador de
  inicio, o un botón flotante en Android.
- Las acciones destructivas no quedan junto a la principal ni en la zona fácil
  sin confirmación.
- Los filtros y el orden se abren en una hoja desde abajo, no en un menú
  arriba a la derecha.

## Áreas seguras

El contenido respeta los bordes que el sistema ocupa:

- **Arriba:** la barra de estado, el notch o la Dynamic Island. Ningún texto ni
  control bajo ellos; un fondo o una imagen sí pueden extenderse detrás.
- **Abajo:** el indicador de inicio en iOS y la barra de gestos o de navegación
  en Android. Dejá su margen debajo de la última acción.
- **Teclado:** cuando aparece, el campo activo y su botón de enviar quedan
  visibles encima; el resto se desplaza.
- En los prototipos web, `env(safe-area-inset-*)` y un marco de dispositivo
  con esas zonas dibujadas hacen visible el problema.

## Patrones nativos, no web

- **Navegación:** una barra de pestañas abajo (de 3 a 5 destinos) en iOS; barra
  de navegación inferior o cajón en Android. No un menú hamburguesa como única
  navegación de una app con pocas secciones.
- **Encabezado:** título grande que se achica al hacer scroll (iOS) o barra
  superior con título y acciones (Android); el botón de volver arriba a la
  izquierda.
- **Listas:** filas a lo ancho con separadores finos o agrupadas en bloques,
  con chevron cuando llevan a otra pantalla. No tarjetas con sombra para cada
  fila.
- **Controles:** el selector, el switch, el segmentado y la fecha con forma de
  plataforma. Nada de `<select>` de escritorio, casillas diminutas ni enlaces
  subrayados como acción.
- **Sin hover:** nada se descubre al pasar el mouse. Lo que en escritorio es
  hover acá es visible, va en un menú de la fila o en una pulsación larga con
  alternativa visible.
- Elegí una plataforma de referencia por prototipo (iOS o Android) salvo que el
  brief pida las dos; mezclarlas da una app de ningún lado.

## Hojas desde abajo

- Para acciones y opciones contextuales, una hoja que sube desde el borde
  inferior, con su manija visible, el fondo atenuado detrás y cierre al
  deslizar hacia abajo o tocar afuera.
- Tamaños: media altura para opciones cortas, casi completa para tareas (un
  formulario, un filtro largo). Una hoja no apila otra hoja.
- Los modales centrados de escritorio no van en móvil salvo alertas de
  confirmación breves.

## Áreas táctiles

- El piso de 44×44 del núcleo, en unidades de plataforma: **44×44 pt en iOS y
  48×48 dp en Android** para todo lo tocable, aunque el dibujo visible sea más
  chico.
- Al menos 8 pt/dp entre áreas vecinas: dos objetivos pegados producen toques
  errados.
- Las filas de lista son tocables en todo su ancho, no solo en el texto.

## Gestos del sistema

- No uses los bordes para gestos propios: el borde izquierdo es volver atrás
  en iOS y los dos laterales lo son en Android con gestos; el borde inferior es
  ir al inicio.
- Todo gesto propio (deslizar una fila para archivar, pellizcar) tiene una
  alternativa visible: un botón o un menú.
- El arrastre para refrescar vale en listas que cambian; no en formularios.

## Tipografía escalable

- Partí de los tamaños de la plataforma: cuerpo cerca de 17 pt en iOS y 16 sp
  en Android; nada de texto de lectura por debajo de 13 pt / 12 sp.
- El diseño soporta el texto agrandado por el usuario (Dynamic Type, escala de
  fuente): los contenedores crecen en alto, las filas se parten en dos líneas y
  nada se corta con puntos suspensivos en la información clave.
- Usá unidades relativas en el prototipo (`rem`) para poder probarlo con la
  escala al 130 %.

## Evitar en móvil

- La página de escritorio apilada en una columna.
- Acciones principales arriba a la derecha.
- Menús desplegables y tooltips que dependen del hover.
- Controles con forma web: `<select>` nativo de escritorio, casillas chicas,
  enlaces de texto como botón.
- Contenido bajo el notch, la isla o el indicador de inicio.
- Áreas táctiles por debajo de 44 pt / 48 dp.
- Texto de tamaño fijo que se rompe con la escala del sistema.
