<!-- Origen: pbakaus/impeccable @ 9196bd7 (Apache-2.0, Paul Bakaus): skill/reference/audit.md,
     skill/reference/audit.native.md y skill/reference/polish.md. Ver NOTICE.md.
     Cambios: destilado y traducido al español; se quitan el puntaje 0-4 por dimensión, el detector y el
     binario `impeccable`, el guardado del reporte, las capturas de `impeccable shot` y la recomendación de
     otros comandos; los problemas se escriben como Observaciones; se suma una sección de escritorio y el
     orden del Pulido pasa a ser la regla de prioridad. -->

# Checklist de ui-polish

Criterio técnico de la Revisión de UI y del Pulido de [ui-polish](SKILL.md).
Mira lo que se puede comprobar en el código, no opiniones visuales: eso lo
cubre [la referencia de oficio](../design-studio/references/oficio.md).

Usá la sección del medio del proyecto y, si el proyecto tiene dos (por ejemplo,
una web y una app Expo), cada sección sobre sus archivos.

## Prioridades

Cada Observación lleva una:

- **P0 bloqueante**: impide completar una tarea, pierde datos, muestra un
  estado engañoso o deja un camino inaccesible.
- **P1 mayor**: dificultad seria, viola WCAG AA o la guía de la plataforma.
- **P2 menor**: molesta y hay forma de esquivarlo.
- **P3 pulido**: detalle sin impacto real. Pocas: una cola larga de P3 tapa
  lo que importa.

Lo funcional va antes que lo cosmético. En la misma prioridad, ordená así:
(1) tareas rotas, pérdida de datos, estado engañoso, caminos inaccesibles;
(2) estados faltantes: carga, vacío, error, éxito, deshabilitado, sin permiso;
(3) flujo, jerarquía, responsive y desvío del sistema de diseño;
(4) inconsistencias visuales y de movimiento; (5) limpieza de código y assets.

## Web

### Accesibilidad

- **Contraste**: texto por debajo de 4.5:1, o de 3:1 en texto grande.
- **Movimiento**: `prefers-reduced-motion` necesita una alternativa que
  conserve el cambio de estado. Marcá el `0.01ms` global que borra feedback
  útil, los destellos y el movimiento que bloquea el foco o la lectura.
- **ARIA**: elementos interactivos sin rol, etiqueta o estado.
- **Teclado**: foco sin indicador visible, orden de tabulación ilógico,
  trampas de foco.
- **HTML semántico**: jerarquía de encabezados rota, sin landmarks, `div`
  donde va un `button`.
- **Texto alternativo**: imágenes sin `alt` o con uno que no describe.
- **Formularios**: inputs sin label, errores poco claros, campos obligatorios
  sin indicar.

### Performance

- Lecturas y escrituras de layout dentro de loops.
- Animaciones de propiedades de layout, o blur, filtros y sombras sin límite.
- Imágenes sin lazy loading o sin optimizar.
- `will-change` aplicado en general o dejado en reposo.
- Imports o dependencias que no se usan.
- Re-renders innecesarios o memoización faltante donde cuesta.

### Theming

- Colores escritos a mano en vez de tokens.
- Modo oscuro sin variantes o con contraste pobre.
- Tokens equivocados o tipos de token mezclados.
- Valores que no cambian al cambiar de tema.

### Responsive

- Anchos fijos que rompen en teléfono; scroll horizontal en pantallas
  angostas.
- **Áreas táctiles** menores a 44×44 px. WCAG AA (SC 2.5.8) pide al menos
  24×24 px salvo excepción (espaciado suficiente, control equivalente, texto
  en línea).
- **Gestos táctiles rotos**: sliders, superficies de arrastre o tiras con
  scroll que solo escuchan el mouse, sin `touch-action`, o que quedan
  trabadas tras un gesto interrumpido.
- Layouts que se rompen al agrandar el texto; breakpoints faltantes.
- **RTL**: solo en páginas con `dir="rtl"`. Propiedades físicas (`margin-left`,
  `left:`, `text-align: left`) donde van las lógicas, e íconos de dirección
  que apuntan al revés. Marcalas solo si el resultado está mal: el centrado
  `left: 50%; transform: translateX(-50%)` es correcto en ambos sentidos.

### Integridad de la implementación

- Atajos repetidos y desvío del sistema de diseño: el mismo componente
  rehecho a mano en varios lugares, valores sueltos donde hay tokens.
- Contenido engañoso o puramente decorativo.
- Estructura intercambiable con la de cualquier otro producto (cruzalo con
  los clichés de la referencia de oficio).

## Móvil

React Native / Expo, SwiftUI / UIKit, Compose o Flutter. Se revisa desde el
código; no hay navegador.

### Accesibilidad (VoiceOver / TalkBack)

- Controles sin etiqueta de accesibilidad, rol o estado anunciado.
- Orden de lectura y de foco ilógico; foco perdido al navegar.
- **Escalado de texto**: tamaños fijos que anulan Dynamic Type (iOS) o `px`
  en vez de `sp` (Android); layouts que se cortan con texto grande.
- **Áreas táctiles** menores a 44 pt (iOS) o 48 dp (Android), o pegadas.
- Reducir movimiento ignorado: parallax o deslizamientos grandes sin
  crossfade.
- Contraste insuficiente en claro o en oscuro.

### Performance

- Trabajo pesado antes del primer frame.
- Listas largas sin virtualizar (`FlatList`, `LazyColumn`, `List`).
- Trabajo síncrono en el camino de un scroll o gesto.
- Re-renders (React Native) o recomposiciones (Compose) innecesarios; keys o
  memoización faltantes.
- Imágenes a tamaño completo para miniaturas, sin caché.
- Bundle o binario inflado por dependencias que no se usan.

### Apariencia y theming

- Hex escritos a mano en vez de colores semánticos del sistema, roles de
  color de Material o tokens.
- Modo oscuro sin variantes, con contraste pobre o invertido a la rápida.
- Android 12+: Dynamic Color sin paleta estática de respaldo.
- Materiales visuales hechos a mano donde el sistema ya los da.

### Conformidad con la plataforma

- Gestos del sistema rotos: swipe desde el borde para volver (iOS), Back
  predictivo secuestrado (Android).
- Contenido debajo del notch, la Dynamic Island, el indicador de inicio, la
  barra de estado o el teclado (insets sin respetar).
- Navegación ajena a la plataforma: patrones de iOS en Android o al revés,
  tab bars sobrecargadas.
- Controles con forma web: botones estilo HTML, toggles propios, affordances
  que dependen del hover.
- Íconos de familias mezcladas en vez de SF Symbols o Material Symbols.
- **Integridad**: atajos repetidos o patrones decorativos que chocan con el
  producto, la plataforma o el sistema de diseño del proyecto.

### Adaptabilidad

- En tablet, el layout de teléfono estirado.
- Orientación horizontal cortada, ignorada o bloqueada sin motivo.
- Inputs tapados por el teclado.
- Multitarea (Split View, multi-ventana) que rompe el layout.

## Escritorio

Electron, Tauri, NW.js o WebView2: la UI es web, así que vale toda la
sección [Web](#web). Sumá:

- La ventana chica o maximizada rompe el layout; el contenido no se adapta a
  los tamaños de ventana que la app permite.
- Atajos de teclado que chocan con los del sistema, o acciones frecuentes sin
  atajo.
- Áreas de arrastre de la ventana que tapan controles o los dejan sin click.
- Hover como única forma de descubrir una acción.

## Pulido

- **Refinar, nunca rediseñar a escondidas.** Conservá el mundo visual, el
  contenido, el comportamiento y todo lo que está fuera del alcance. Si el
  concepto mismo está mal, decilo en el resumen en vez de reemplazarlo; si la
  implementación ignoró entero el del Diseño aprobado, eso ya va como
  `Desvío estructural` en el encabezado de la Revisión, nunca en el Pulido.
- **Arreglá la causa en el nivel más chico que corresponde**: un token que
  falta, un componente compartido que reemplaza un caso suelto, o el defecto
  local. Seguí las convenciones del proyecto aunque no tenga un sistema
  formal.
- **Estados e interacción**: completá default, hover, foco, activo,
  deshabilitado, carga, error y éxito con foco de teclado visible, labels y
  áreas táctiles correctas. El movimiento, coherente e interrumpible; no
  sumes animación para que el pulido se note.
- **Contenido**: terminología, mayúsculas y puntuación consistentes.
  No cambies afirmaciones del texto sin preguntar.
- **Código**: sacá el código de debug, los estilos muertos y la duplicación
  que haya creado el propio pulido. Promové a token solo los valores que se
  reusan de verdad.
- Terminá con un diff limpio: sin cambios accidentales ni archivos
  temporales.
