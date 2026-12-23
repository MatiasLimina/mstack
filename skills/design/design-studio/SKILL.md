---
name: design-studio
description: Explora un diseño (web, app móvil, app de escritorio o imagen) con tres diseñadores en paralelo, Gemini Neon como líder, y te trae opciones para elegir.
disable-model-invocation: true
---

# design-studio

Un estudio de diseño de tres miembros que produce **prototipos descartables**
para que el usuario elija. Esta sesión escribe solo en dos lugares: la
carpeta de corrida (se crea en el paso 1, para los lienzos de referencia, los
assets y las opciones, y la reutilizan los pasos siguientes) y
`docs/design/<slug>/`, el **Diseño aprobado** (paso 8). El código de la app
queda intacto: la ganadora se implementa después por el flujo normal (spec →
tickets → implement). El **Gusto personal** y la **Biblioteca de referencias**
(`~/.claude/design/`, ADR-0005) se leen, nunca se escriben.

## Reglas que valen en todos los pasos

- **Rutas absolutas, no archivos pegados.** Los diseñadores son de otros
  proveedores y no cargan plugins: leen los módulos de oficio, los lienzos,
  `docs/design/DESIGN.md`, `~/.claude/design/gusto-personal.md`, las capturas
  y los reportes por su ruta absoluta. Todo brief a un delegado lleva esas
  rutas.
- **Precedencia de fuentes**: la del [núcleo de oficio](references/oficio.md)
  (brief explícito > `docs/design/DESIGN.md` > **Gusto personal** > lienzos de
  referencia > módulos de oficio). Lo que el brief pide explícitamente le gana
  a la lista de clichés: ni se corrige ni se marca en la crítica.
- **Ritmo**: una ronda por defecto. El [Estudio profundo](#estudio-profundo)
  (dos rondas) corre solo si el usuario lo pide ("a fondo", "profundo", "en 2
  rondas").

## Miembros

| Rol | Proveedor / modelo | Razonamiento |
|---|---|---|
| Líder y diseñador | `antigravity` / `gemini-4-neon` | `thought_level: high` |
| Diseñador | `claudeAgent` / `claude-opus-5-6` | effort `high` |
| Diseñador | `opencode` / un modelo gratis (ver [Diseñador de OpenCode](#diseñador-de-opencode)) | su nivel más alto |

- Un miembro se cambia con una línea en "Overrides de skills" del
  `CLAUDE.md` global, una por rol: `design-studio — líder: <proveedor>/<modelo>`,
  `design-studio — diseñador opus: ...` o `design-studio — diseñador opencode: ...`.
  Los roles sin línea usan la tabla.
- Gemini va siempre por `antigravity`, nunca por `opencode`.
- El tercer diseñador viene de OpenCode para sumar un ángulo de otra familia
  de modelos.
- **Neon lidera con lo que escribe**: el brief, la crítica y el mini-brief de
  Ronda 2. La orquestación (lanzar delegados, generar assets, correr el
  **Chequeo anti-slop**, mostrar) la hace esta sesión, porque un delegado no
  puede lanzar otros delegados.

## Disponibilidad

Llamá a `orchestrator_capabilities` y resolvé cada miembro antes de hacer
cualquier otra cosa.

- Sin `orchestrator_capabilities` (fuera de T3 Code) o sin Neon: no arranques.
  Reportá el motivo.
- Si falta Opus: decile al usuario y preguntale si sigue con menos opciones.
  Si falta el diseñador de OpenCode que eligió, mostrale las alternativas de
  la recomendación; si no hubo recomendación (lo nombró él), preguntale cuál
  usar.
- Cada miembro que falta se reporta; el reemplazo lo elige el usuario,
  nunca vos.

## Diseñador de OpenCode

El usuario lo nombra al invocar la skill ("design-studio con Qwen") o en el
override `design-studio — diseñador opencode: <proveedor>/<modelo>`; en ese
caso usá ese, sin recomendar. Si no, recomendale uno:

- Seguí los pasos 2 a 4 de "Recomendar el tercer miembro" de la skill
  `council` (`~/.claude/skills/council/SKILL.md`; está en otra categoría del
  repo, por eso va sin enlace): solo modelos gratis de OpenCode, fuentes y
  reglas de su `fuentes.md` (`~/.claude/skills/council/fuentes.md`).
  La tarea es la fila "UI / web" del mapa, también para imágenes.
- Armala mientras Neon escribe el brief (paso 2) y presentala en la parada
  del brief (paso 3): el modelo elegido con motivo y dos alternativas. Esa
  parada reemplaza el "frená" del paso 4 del council.
- Neon escribe el brief antes de la parada porque es miembro fijo; ningún
  otro delegado arranca hasta que el usuario acepte el diseñador.

## 1. Detectar el medio y el tipo de pantalla

Leé el pedido y el repo para decidir el **Medio**:

| Medio | Señales |
|---|---|
| web | Next, Vite, Astro, Remix, SvelteKit, HTML suelto; pedido de landing, sitio o dashboard |
| móvil | Expo, React Native, Flutter, proyectos iOS/Android |
| escritorio | Electron, Tauri, WPF, SwiftUI para macOS |
| imagen | pedido de logo, ícono, ilustración o banner |

Si las señales se contradicen o no hay ninguna, preguntale al usuario el medio.

Decidí también el **Tipo de pantalla**, independiente del medio:

| Tipo de pantalla | Señales |
|---|---|
| operación | dashboard, panel de admin, herramienta, pantalla de configuración, interfaz de datos: el usuario viene a completar una tarea |
| presentación | landing, sitio, portfolio, marketing, precios: el usuario viene a decidir algo |

Si el pedido mezcla los dos o no alcanza para decidir, preguntale al
usuario. Si trae pantallas de los dos tipos, cada especialista vale solo para
las suyas.

### Módulos de oficio

Con el medio y el tipo, fijá los **módulos de oficio** de la corrida. Todo
paso que diga "los módulos de oficio" pasa estas rutas absolutas:

| Módulo | Va cuando |
|---|---|
| [Núcleo de oficio](references/oficio.md) | siempre |
| [Movimiento e interacción](references/movimiento.md) | medio web, móvil o escritorio |
| [Operación](references/operacion.md) | pantalla de operación |
| [Presentación](references/presentacion.md) | pantalla de presentación |
| [Móvil](references/movil.md) | medio móvil |

El [catálogo de Lentes](references/lentes.md) no es un módulo de diseño: va
en la crítica (paso 5), en el mini-brief y la Ronda 2 del Estudio profundo y
en los retoques que nombran **Lentes** (paso 7).

### Fuentes de gusto y referencias

Buscá el **design system** del proyecto (tokens, config de Tailwind,
variables CSS, librería de componentes, tema): es una restricción del brief.
Anotá la ruta absoluta de `docs/design/DESIGN.md` y de
`~/.claude/design/gusto-personal.md` si existen. Juntá además las referencias
y las direcciones que el usuario haya dado al invocar la skill.

Creá siempre la **carpeta de corrida** fuera del repo (el scratchpad de la
sesión si existe; si no, el directorio temporal del sistema), con una
subcarpeta por diseñador: `opus/`, `opencode/`, `neon/`. La usan los lienzos
de abajo, los assets y el paso 4, aunque no haya referencias que medir.

Si el usuario no dio URLs ni imágenes, listá los lienzos de la **Biblioteca
de referencias** (`~/.claude/design/taste-library/*/index.html`): si hay,
pasan a Neon en el paso 2. Si nombra un lienzo de su biblioteca, usalo tal
cual, con su ruta absoluta, sin volver a extraer.

### Medir las referencias visuales

Si el usuario dio referencias visuales (una URL o una imagen), medilas antes
del brief, **hasta 2**: si dio más, preguntale cuáles dos usar. Esas fuentes
reemplazan la propuesta desde la biblioteca.

`<fuente>` es el slug corto de la referencia, como lo define
[extract-taste](../extract-taste/SKILL.md): en kebab-case, el host de la URL
sin `www` y con los puntos como guiones (`https://www.stripe.com/` →
`stripe-com`), o el nombre del archivo de la imagen sin extensión.

Un lienzo vive en una de tres **carpetas de lienzo**:
`docs/design/taste/<fuente>/` y `~/.claude/design/taste-library/<fuente>/`
(lienzos previos) o `<carpeta de corrida>/taste/<fuente>/` (medido en esta
corrida). Por cada referencia:

- Si ya hay un lienzo de esa fuente en una carpeta de lienzos previos,
  reutilizalo sin volver a extraer, y anotá su ruta absoluta.
- Si no, corré extract-taste sobre la fuente con la carpeta de salida
  `<carpeta de corrida>/taste/` en lugar del `docs/design/taste/` por
  defecto: su `check` corre sobre el `index.html` de ahí, no sobre
  `docs/design/taste/`. Anotá la ruta absoluta del lienzo. La fuente
  (`source.*`, que extract-taste no commitea) queda ahí, en la carpeta de
  corrida.
- Dentro de design-studio, extract-taste omite su oferta de editar
  `AGENTS.md` o `CLAUDE.md` y no abre el navegador, salvo que el usuario lo
  pida.

Una referencia que no se puede medir (la URL no abre, el archivo no es una
imagen) se reporta y se sigue con las demás; no frena la sesión.

## 2. Brief (Neon)

Lanzá a Neon con `delegate_task` (rol `design`, repo de solo lectura) para que
escriba el **brief**. Pasale:

- el pedido, el medio, el tipo de pantalla y el ritmo;
- el design system (rutas, no archivos pegados), las referencias y las
  direcciones del usuario;
- las rutas absolutas de `docs/design/DESIGN.md` y de
  `~/.claude/design/gusto-personal.md`, si existen: el brief las trata como
  restricciones, con la precedencia de las reglas de arriba;
- la ruta absoluta de cada `index.html` de los lienzos de referencias, si hay
  (Neon lee primero sus valores de `:root` y su encabezado);
- si no hay referencias del usuario, la lista de lienzos de la **Biblioteca de
  referencias**: Neon lee solo el encabezado de cada uno (`Feels`, `Rules`,
  `Avoid`) y propone hasta dos afines al pedido, o ninguno si no encajan;
- los módulos de oficio.

El brief cubre:

- Público, objetivo y tono.
- Restricciones: design system, `docs/design/DESIGN.md` y **Gusto personal**
  si existen, marca, accesibilidad, idioma del contenido.
- Si hay lienzos de referencias (medidos o propuestos desde la biblioteca,
  con el motivo de cada propuesta), qué toma cada dirección de ellos (valores,
  reglas o piezas); el contenido, el nombre y las imágenes de la fuente nunca.
- Pantallas: las que nombra el pedido, máximo 3. Si el pedido es amplio
  ("diseñame la app"), Neon elige las 2 o 3 más representativas y lo dice.
- Solo en pantallas de operación, la **exploración del dominio** de la
  [referencia de operación](references/operacion.md), antes de las direcciones: 5
  conceptos del mundo del producto, 5 colores de ese mundo, una firma y 3
  elecciones obvias descartadas con su alternativa.
- Una **dirección** por diseñador (Opus, OpenCode, Neon), distinta entre sí:
  una frase de estilo más 2-3 decisiones concretas (paleta, tipografía, densidad,
  layout). Las direcciones que dio el usuario se respetan tal cual; Neon
  completa solo las libres.
- **Assets** (opcional, medio web, móvil o escritorio): hasta 3 imágenes que
  el pedido necesite (fotografía editorial, texturas, ilustración compleja),
  cada una con nombre de archivo, prompt y si es compartida o de una
  dirección. Íconos y geometría limpia quedan en SVG; no van acá.

## 3. Parada del brief

Mostrale al usuario un resumen del brief: medio, tipo de pantalla y ritmo
detectados (y la exploración del dominio, si es de operación), restricciones
(con las referencias medidas, los lienzos propuestos desde la biblioteca y si
existen `docs/design/DESIGN.md` y el **Gusto personal**), pantallas, la
dirección de cada diseñador y los assets, más la recomendación del diseñador
de OpenCode si hace falta. Esperá su OK al brief y al diseñador. Si acepta,
cambia o descarta un lienzo propuesto, cambia o reemplaza una dirección o un
asset, o elige otro modelo, actualizá y seguí sin volver a parar. Esta es la
única parada antes de diseñar.

## 4. Diseño en paralelo

Usá la carpeta de corrida que creaste en el paso 1, con sus subcarpetas
`opus/`, `opencode/` y `neon/`; no crees otra. Si el brief declara assets,
generalos antes de lanzar a nadie, como dice [Assets](#assets).

Lanzá los tres con `delegate_task` en paralelo, cada uno con el brief completo,
su dirección, la ruta absoluta de su subcarpeta, los módulos de oficio, las
rutas absolutas de los lienzos de referencias, de `docs/design/DESIGN.md` y
del **Gusto personal** si existen, la lista de assets de su subcarpeta y la
de los que fallaron (ver [Assets](#assets)), y estas reglas:

- El repo es de solo lectura. Escribe únicamente en su subcarpeta.
- Trabaja en dos pasadas, como dice el núcleo de oficio: primero escribe su
  plan (paleta, tipografía y layout), lo revisa contra la lista de clichés y
  recién después construye.
- Si hay lienzos, lee primero los valores de `:root` y el encabezado de cada
  `index.html`, después las piezas que su pantalla necesite, y respeta sus
  reglas y sus `Avoid`, como pide la sección "Construir con un gusto" de
  [extract-taste](../extract-taste/SKILL.md). Nunca copia el nombre, las
  palabras ni las imágenes de la fuente.
- Usa los assets de su subcarpeta por su ruta relativa `assets/<archivo>`;
  no dibuja en SVG lo que un asset ya resuelve. Los que fallaron los
  resuelve con CSS o SVG, sin nombrar su `assets/<archivo>`.
- Formato de salida según el medio:
  - **web**: `opcion.html` autocontenido (CSS y JS inline, sin dependencias
    remotas salvo fuentes; los assets de `assets/` sí), con layout
    responsive.
  - **móvil**: `opcion.html` con las pantallas lado a lado, cada una dentro de
    un marco de teléfono de 390 px de ancho.
  - **escritorio**: `opcion.html` con las pantallas dentro de un marco de
    ventana (barra de título y controles del sistema operativo del proyecto).
  - **imagen**: el prompt de su imagen, o `opcion.svg` sin generador; ver
    [Imágenes](#imágenes).
- Una nota `decisiones.md` de 5-10 líneas: paleta, tipografía, layout, cómo
  interpretó su dirección, qué lienzo y qué assets usó. Suma el plan revisado
  y lo que cambió al revisarlo contra la lista de clichés. En pantallas de
  operación suma además la **ficha de oficio** de la referencia de operación:
  intención, punto focal, profundidad, superficies y espaciado, cada uno con
  su porqué.

No esperes sin hacer nada: chequeá cada opción a medida que llega.

## 5. Chequeo anti-slop y crítica

Antes del primer chequeo de la corrida, comprobá una sola vez que hay Node y
navegador, con la misma búsqueda de Chrome que usa el script (el argumento
`chequeo` evita que el script se ejecute como comando):

```
node -e "import(require('node:url').pathToFileURL(process.argv[2]).href).then((m) => process.exit(m.findChrome() ? 0 : 1))" chequeo <ruta absoluta de scripts/anti-slop.mjs>
```

Si sale con 0, corré el **Chequeo anti-slop** sobre cada opción web, móvil o
escritorio apenas llega, con [`scripts/anti-slop.mjs`](scripts/anti-slop.mjs)
por su ruta absoluta. Con cualquier otro resultado (sin `node`, o sale con 1),
seguí toda la corrida por **Sin Node o sin navegador**, más abajo.

```
node <ruta absoluta de scripts/anti-slop.mjs> <subcarpeta>/opcion.html --out <subcarpeta>/anti-slop --medium web|mobile|desktop --allow-fonts "<fuentes del brief>"
```

- `--medium`: `web`, `mobile` (móvil) o `desktop` (escritorio).
- `--allow-fonts`: solo las familias que el brief permite explícitamente
  (design system, lienzo, dirección); sin ninguna, omitilo.
- Deja en `--out` las capturas (`web-1280.png` y `web-390.png`,
  `mobile-marco.png` o `desktop-1280.png`) y `anti-slop.json`, con
  `technical` (problemas técnicos) y `slop` (señales de salida genérica).

**Devolución automática**: si el script sale con código 3 (con el navegador
ya comprobado, significa que la página no renderiza), o si `technical` trae
`consola` o `imagen-rota`, devolvé la opción a su autor con el error y volvé a chequearla. Máximo un reintento; si
sigue rota, pasa a la crítica marcada. El resto de los hallazgos (contraste,
foco, overflow, señales de slop) no se devuelve: va a la crítica.

**Sin Node o sin navegador**: avisale al usuario una vez y capturá con
`html_preview` (web: anchos 1280 y 390; móvil: el ancho que entre el marco,
hasta 1600; escritorio: 1280), revisando su salida de consola. Una opción que
no renderiza vuelve a su autor igual.

En medio imagen no hay chequeo: capturá con `html_preview` el SVG embebido en
un HTML mínimo, ancho 728, o usá la imagen generada tal cual.

Con las opciones listas, lanzá a Neon para la **crítica**. Pasale el brief y,
por opción, las rutas absolutas de sus capturas PNG (para mirarlas, no solo
leer el código), de `anti-slop.json`, de `opcion.html` y de `decisiones.md`;
más, por ruta absoluta, los módulos de oficio, los lienzos de referencias que
usa la corrida, `docs/design/DESIGN.md` y el **Gusto personal** si existen, y
el [catálogo de Lentes](references/lentes.md).
Por cada opción, la crítica cubre:

- **Lo que se ve** en las capturas: impresión en dos segundos, squint test
  real sobre la captura y balance visual.
- Los hallazgos del reporte, los clichés y las cuatro pruebas (swap, squint,
  signature y token) del núcleo de oficio. Una opción con un cliché que el
  brief no pidió se marca con el motivo y se muestra igual.
- En pantallas de operación, la ficha de oficio: un campo sin porqué se marca.
- Fortalezas, debilidades y si cumple el brief (y si no, por qué).
- **Lentes recetadas**: una o dos por opción mejorable, cada una con el
  síntoma que trata; o "lista" si no necesita ninguna.

Cierra con su favorita.

## 6. Presentación

Mostrá cada opción con `html_preview` (si no corrió en el paso 5) y después
`html_render`; en medio imagen, `opcion.png` u `opcion.svg` embebida en un HTML
mínimo. Orden: A (Opus), B (OpenCode, con el
nombre del modelo), C (Neon), cada una con su párrafo de crítica y sus
**Lentes** recetadas. Las que Neon marcó como "no cumple", rotas o por un
cliché que el brief no pidió se muestran igual, con la marca y el motivo.
Cerrá con la favorita de Neon y preguntale al usuario cuál elige (en un
Estudio profundo, qué rescata o combina para la Ronda 2).

## 7. Retoques

El usuario elige una opción y pide cambios: libres ("la B con la paleta de la
A"), **Lentes** por nombre ("la A con `bolder` y `clarify`") o las dos cosas.
Cada retoque:

1. Si pide cambiar o regenerar un asset, generalo primero (ver
   [Assets](#assets)).
2. Lo hace el autor de la opción elegida, en su subcarpeta, con el pedido del
   usuario; si cita otra opción, la ruta de esa opción; si nombra **Lentes**,
   la ruta absoluta del [catálogo de Lentes](references/lentes.md).
3. Volvés a correr el **Chequeo anti-slop**, con la misma devolución
   automática del paso 5.
4. Neon revisa el resultado contra el brief y el pedido, con las capturas y
   el reporte nuevos.
5. Mostrás la nueva captura con el comentario de Neon.

Repetí hasta que el usuario diga "listo". No hay límite de rondas.

## 8. Cierre: Diseño aprobado

Con el "listo", guardá la ganadora en el repo, en `docs/design/<slug>/`
(`<slug>`: el pedido en kebab-case corto). En medio imagen se guardan solo
la imagen ganadora (`opcion.png` u `opcion.svg`) y su `README.md` con las
decisiones, sin handoff. En web, móvil o escritorio:

- `opcion.html`.
- Capturas en PNG: las últimas del **Chequeo anti-slop** de la ganadora,
  copiadas con el nombre que les dio el script (`web-1280.png` y
  `web-390.png`, `mobile-marco.png` o `desktop-1280.png`). Solo si faltó el
  navegador: abrí el HTML con `preview_open`, `preview_resize` a cada ancho
  del paso 5 y `preview_snapshot` con `save: true`, guardalas con esos mismos
  nombres y cerrá la pestaña al terminar.
- `assets/`: solo los archivos que `opcion.html` referencia, con la misma
  ruta relativa `assets/<archivo>`.
- `tokens.css`: lo escribe esta sesión, sin delegados, con los valores
  exactos de la ganadora como variables de `:root` autocontenidas: colores, tipografía, escala, espaciado, radios, superficies
  y curvas y duraciones de movimiento. Va aunque el proyecto tenga design
  system: es el contrato estable de la implementación.
- `README.md` con las decisiones: el `decisiones.md` del autor, más el medio,
  el brief resumido y por qué ganó (en palabras del usuario si las dio), y
  una sección `## Handoff`, concisa:
  mapeo de `tokens.css` al design system del proyecto si existe, tipografía,
  breakpoints, estados interactivos y casos borde, movimiento, mapeo a
  componentes nativos (solo móvil) y lista de assets.
- `taste/<fuente>/`, solo si la ganadora se basó en un lienzo de referencia
  (lo que dice el `decisiones.md` de su autor): copiá a
  `docs/design/<slug>/taste/<fuente>/` la carpeta del lienzo (cualquiera de
  las [carpetas de lienzo](#medir-las-referencias-visuales)), con
  `index.html` y `canvas.js` **sin la fuente**: ni `source.*` ni el
  `.gitignore` de al lado. La pieza `Source` del `index.html` queda sin su
  imagen; es lo esperado, porque la
  fuente es obra ajena y no se commitea. Si el lienzo se reutilizó, se copia
  igual: la ganadora lo lleva consigo. Mencioná en el `README.md` de la
  ganadora de qué fuente viene.

Las opciones descartadas (y la Ronda 1 de un Estudio profundo) quedan solo en
la carpeta de corrida. Todo lo copiado cae dentro de `docs/design/<slug>/`,
así que la sesión sigue escribiendo solo en dos lugares.

Ofrecé siempre convertir las correcciones en reglas con `/learn-taste` (sirve
sobre todo si hubo retoques en el paso 7): las guarda como reglas del
proyecto (`docs/design/DESIGN.md`) o, si valen para todos sus proyectos, en
su **Gusto personal**. Mostrale el comando tal cual, **sin correrlo**: la
skill solo la invoca el usuario.

```
/learn-taste
```

Terminá con el próximo comando, tal cual:

```
/mattpocock-skills:to-spec
```

## Estudio profundo

Dos rondas en la misma corrida. La Ronda 1 son los pasos 4 a 6 tal cual: tres
direcciones divergentes.

1. **Freno.** Tras presentar la Ronda 1, esperá que el usuario diga qué
   rescata o combina. Si pidió modo autónomo, no frenes: decide la crítica de
   Neon.
2. **Mini-brief (Neon).** Con esa decisión, Neon escribe el mini-brief de
   Ronda 2: dos direcciones finalistas, qué hereda cada una de la Ronda 1 y
   las **Lentes** a aplicar (pasale la crítica de Ronda 1 y el
   [catálogo de Lentes](references/lentes.md)). Puede pedir assets nuevos.
   No hay segunda parada de brief: seguí directo.
3. **Finalistas.** Creá `<carpeta de corrida>/ronda-2/` con una subcarpeta
   por finalista; la Ronda 1 queda intacta como referencia. Las hacen los
   autores de las dos opciones elegidas; si se sintetiza desde una sola base
   o desde las tres, Opus y Neon. Generá o copiá sus assets a
   `ronda-2/<autor>/assets/` y lanzalos como en el paso 4, con el mini-brief,
   su dirección finalista, las rutas de las opciones de Ronda 1 que heredan y
   el catálogo de Lentes.
4. **Chequeo, crítica y presentación** de las dos finalistas: pasos 5 y 6.
   Los pasos 7 y 8 siguen sobre la Ronda 2.

## Assets

Los assets del brief los genera esta sesión, nunca los diseñadores: así los
tres trabajan con las mismas imágenes (ADR-0006). Por cada asset, usá el
primer **generador de imágenes** disponible:

1. El override `design-studio — imágenes: <skill o herramienta>` de
   "Overrides de skills" del `CLAUDE.md` global.
2. El generador nativo de Antigravity (`image-generator`): directo si esta
   sesión corre en Antigravity; si no, un `delegate_task` puntual a
   `antigravity` con el prompt y la ruta de salida.
3. Ninguno o falla: avisale al usuario antes del paso 4 y seguí. Ese asset
   no se copia: va en la lista de assets que fallaron que recibe cada
   diseñador, para que lo resuelva con CSS o SVG.

Copiá cada asset a `assets/<archivo>` dentro de la subcarpeta de cada
diseñador que lo usa (todos si es compartido), para que el chequeo, la vista
previa y el **Diseño aprobado** usen la misma ruta relativa. En la Ronda 2 o
en un retoque, un asset nuevo o regenerado se genera y se copia antes de
relanzar al diseñador.

## Imágenes

En medio imagen, resolvé el generador de imágenes (el orden de
[Assets](#assets)) antes del paso 4. El paso 4 es uno solo, sin ida y vuelta:

- **Con generador**: cada diseñador escribe en su subcarpeta `prompt.md`, el
  prompt de su imagen, y su `decisiones.md`. Apenas llega, esta sesión genera
  esa imagen y la guarda como `opcion.png` en la misma subcarpeta; el
  diseñador no vuelve a intervenir.
- **Sin generador, o si el usuario pidió un gráfico vectorial**: cada
  diseñador escribe `opcion.svg` (logo, ícono o ilustración simple, con
  `viewBox` y sin imágenes raster embebidas). Si el pedido necesita una foto
  o una ilustración compleja, avisale al usuario que el resultado en SVG va a
  ser una aproximación.
