---
name: design-studio
description: Explora un diseño (web, app móvil, app de escritorio o imagen) con tres diseñadores en paralelo, Gemini Neon como líder, y te trae opciones para elegir.
disable-model-invocation: true
---

# design-studio

Un estudio de diseño de tres miembros que produce **prototipos descartables**
para que el usuario elija. Esta sesión escribe solo en dos lugares: la
carpeta de corrida (paso 4) y `docs/design/<slug>/` (paso 8). El código de la
app queda intacto: la ganadora se implementa después por el flujo normal
(spec → tickets → implement).

## Miembros

| Rol | Proveedor / modelo | Razonamiento |
|---|---|---|
| Líder y diseñador | `antigravity` / `gemini-4-neon` | `thought_level: high` |
| Diseñador | `claudeAgent` / `claude-opus-5-5` | effort `high` |
| Diseñador | `opencode` / un modelo gratis (ver [Diseñador de OpenCode](#diseñador-de-opencode)) | su nivel más alto |

- Un miembro se cambia con una línea en "Overrides de skills" del
  `CLAUDE.md` global, una por rol: `design-studio — líder: <proveedor>/<modelo>`,
  `design-studio — diseñador opus: ...` o `design-studio — diseñador opencode: ...`.
  Los roles sin línea usan la tabla.
- Gemini va siempre por `antigravity`, nunca por `opencode`.
- El tercer diseñador viene de OpenCode para sumar un ángulo de otra familia
  de modelos.
- **Neon lidera con lo que escribe**: el brief y la crítica. La orquestación
  (lanzar delegados, renderizar, mostrar) la hace esta sesión, porque un
  delegado no puede lanzar otros delegados.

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

- Seguí los pasos 2 a 4 de "Recomendar el tercer miembro" del
  [council](../council/SKILL.md#recomendar-el-tercer-miembro): solo modelos
  gratis de OpenCode, fuentes y reglas de [fuentes.md](../council/fuentes.md).
  La tarea es la fila "UI / web" del mapa, también para imágenes.
- Armala mientras Neon escribe el brief (paso 2) y presentala en la parada
  del brief (paso 3): el modelo elegido con motivo y dos alternativas. Esa
  parada reemplaza el "frená" del paso 4 del council.
- Neon escribe el brief antes de la parada porque es miembro fijo; ningún
  otro delegado arranca hasta que el usuario acepte el diseñador.

## 1. Detectar el medio y el tipo de pantalla

Leé el pedido y el repo para decidir el **medio**:

| Medio | Señales |
|---|---|
| web | Next, Vite, Astro, Remix, SvelteKit, HTML suelto; pedido de landing, sitio o dashboard |
| móvil | Expo, React Native, Flutter, proyectos iOS/Android |
| escritorio | Electron, Tauri, WPF, SwiftUI para macOS |
| imagen | pedido de logo, ícono, ilustración o banner |

Si las señales se contradicen o no hay ninguna, preguntale al usuario el medio.

Decidí también el **tipo de pantalla**, independiente del medio:

| Tipo de pantalla | Señales |
|---|---|
| operación | dashboard, panel de admin, herramienta, pantalla de configuración, interfaz de datos: el usuario viene a completar una tarea |
| presentación | landing, sitio, marketing, precios: el usuario viene a decidir algo |

Si el pedido mezcla los dos o no alcanza para decidir, preguntale al usuario.
Solo las **pantallas de operación** usan la [referencia de dashboards](dashboards.md)
(`dashboards.md`, junto a este `SKILL.md`); en una **pantalla de presentación** no
se aplica. Si el pedido trae pantallas de los dos tipos, la referencia vale solo
para las de operación.

Buscá también el **design system** del proyecto (tokens, config de Tailwind,
variables CSS, librería de componentes, tema). Lo que encuentres es una
restricción del brief. Juntá además las referencias y las direcciones que el
usuario haya dado al invocar la skill.

## 2. Brief (Neon)

Lanzá a Neon con `delegate_task` (rol `design`, repo de solo lectura) para que
escriba el **brief**. Pasale el pedido, el medio, el tipo de pantalla, el design system (rutas, no
archivos pegados), las referencias y las direcciones del usuario. El brief
cubre:

- Público, objetivo y tono.
- Restricciones: design system, marca, accesibilidad, idioma del contenido.
- Pantallas: las que nombra el pedido, máximo 3. Si el pedido es amplio
  ("diseñame la app"), Neon elige las 2 o 3 más representativas y lo dice.
- Solo en pantallas de operación, la **exploración del dominio** de la
  [referencia de dashboards](dashboards.md), antes de las direcciones: 5
  conceptos del mundo del producto, 5 colores de ese mundo, una firma y 3
  elecciones obvias descartadas con su alternativa. Neon la lee por su ruta
  absoluta (los delegados no cargan plugins).
- Una **dirección** por diseñador (Opus, OpenCode, Neon), distinta entre sí: una
  frase de estilo más 2-3 decisiones concretas (paleta, tipografía, densidad,
  layout). Las direcciones que dio el usuario se respetan tal cual; Neon
  completa solo las libres.

## 3. Parada del brief

Mostrale al usuario un resumen del brief: medio y tipo de pantalla detectados (y la exploración del dominio, si es de operación), restricciones,
pantallas y la dirección de cada diseñador, más la recomendación del
diseñador de OpenCode si hace falta. Esperá su OK al brief y al diseñador. Si
cambia o reemplaza una dirección, o elige otro modelo, actualizá y seguí sin
volver a parar. Esta es la única parada antes de diseñar.

## 4. Diseño en paralelo

Creá una **carpeta de corrida** fuera del repo (el scratchpad de la sesión si
existe; si no, el directorio temporal del sistema) con una subcarpeta por
diseñador: `opus/`, `opencode/`, `neon/`.

Lanzá los tres con `delegate_task` en paralelo, cada uno con el brief completo,
su dirección, la ruta absoluta de su subcarpeta, la ruta absoluta de la
[referencia de oficio](oficio.md) (`oficio.md`, junto a este `SKILL.md`; los
diseñadores son de otros proveedores y no cargan plugins, así que la leen por
esa ruta) y estas reglas:

- El repo es de solo lectura. Escribe únicamente en su subcarpeta.
- Trabaja en dos pasadas, como dice la referencia de oficio: primero escribe su
  plan (paleta, tipografía y layout), lo revisa contra la lista de clichés y
  recién después construye. Lo que el brief pide explícitamente le gana a la
  lista de clichés.
- En pantallas de operación, lee también la ruta absoluta de la
  [referencia de dashboards](dashboards.md) y suma la ficha de oficio a su
  `decisiones.md`. En pantallas de presentación no la lee.
- Entrega según el medio:
  - **web**: `opcion.html` autocontenido (CSS y JS inline, sin dependencias
    remotas salvo fuentes), con layout responsive.
  - **móvil**: `opcion.html` con las pantallas lado a lado, cada una dentro de
    un marco de teléfono de 390 px de ancho.
  - **escritorio**: `opcion.html` con las pantallas dentro de un marco de
    ventana (barra de título y controles del sistema operativo del proyecto).
  - **imagen**: ver [Imágenes](#imágenes).
- Una nota `decisiones.md` de 5-10 líneas: paleta, tipografía, layout y cómo
  interpretó su dirección. Suma el plan revisado y lo que cambió al revisarlo
  contra la lista de clichés. En pantallas de operación suma además la **ficha
  de oficio** de la referencia de dashboards: intención, punto focal,
  profundidad, superficies y espaciado, cada uno con su porqué.

No esperes sin hacer nada: renderizá cada opción a medida que llega.

## 5. Captura y crítica

Capturá cada opción con `html_preview`:

| Medio | Capturas |
|---|---|
| web | ancho 1280 y ancho 390 |
| móvil | ancho que entre el marco completo (hasta 1600) |
| escritorio | ancho 1280 |
| imagen | el SVG embebido en un HTML mínimo, ancho 728 |

Revisá la salida de consola de `html_preview`. Si una opción no renderiza,
devolvésela a su autor con el error y esperá la corrección.

Con las tres opciones listas, lanzá a Neon para la **crítica**: pasale el brief,
las rutas de las tres carpetas, el tipo de pantalla y la ruta absoluta de la
[referencia de oficio](oficio.md) (y, en pantallas de operación, la de la
[referencia de dashboards](dashboards.md)). Por cada opción: fortalezas, debilidades, si
cumple el brief (y si no, por qué) y cuál es su favorita.

La crítica suma los clichés y las cuatro pruebas (swap, squint, signature y
token) de la referencia. Una opción con un cliché que el brief no pidió se marca
con el motivo y se muestra igual. Lo que el brief pide explícitamente no se marca. En pantallas de operación, la
crítica revisa además la ficha de oficio: un campo sin porqué se marca.

## 6. Presentación

Mostrá cada opción con `html_render`, en orden A (Opus), B (OpenCode, con el
nombre del modelo), C (Neon),
cada una con su párrafo de crítica. Las que Neon marcó como "no cumple" o
por un cliché que el brief no pidió se muestran igual, con la marca y el motivo. Cerrá con la favorita de Neon y
preguntale al usuario cuál elige.

## 7. Retoques

El usuario elige una opción y pide cambios ("la B con la paleta de la A").
Cada retoque:

1. Lo hace el autor de la opción elegida, en su subcarpeta, con el pedido del
   usuario y, si cita otra opción, la ruta de esa opción.
2. Neon revisa el resultado contra el brief y el pedido.
3. Mostrás la nueva captura con el comentario de Neon.

Repetí hasta que el usuario diga "listo". No hay límite de rondas.

## 8. Cierre

Con el "listo", guardá la ganadora en el repo, en `docs/design/<slug>/`
(`<slug>`: el pedido en kebab-case corto):

- `opcion.html` (o el SVG).
- Capturas en PNG: abrí el HTML con `preview_open`, `preview_resize` a cada
  ancho de la tabla del paso 5 y `preview_snapshot` con `save: true`. Copiá
  cada PNG con un nombre que diga el ancho (`captura-1280.png`). Cerrá la
  pestaña al terminar.
- `README.md` con las decisiones: el `decisiones.md` del autor, más el medio,
  el brief resumido y por qué ganó (en palabras del usuario si las dio).

Las opciones descartadas quedan solo en la carpeta de corrida. Terminá con el
próximo comando, tal cual:

```
/mattpocock-skills:to-spec
```

## Imágenes

Antes de diseñar una imagen, fijate si hay un **generador de imágenes**
configurado: una línea `design-studio — imágenes: <skill o herramienta>` en
"Overrides de skills" del `CLAUDE.md` global.

- Con generador: cada diseñador escribe un prompt con su dirección; el
  generador produce la imagen y la entrega queda en su subcarpeta.
- Sin generador: cada diseñador entrega `opcion.svg` (logo, ícono o
  ilustración simple, con `viewBox` y sin imágenes raster embebidas).
  Si el pedido necesita una foto o una ilustración compleja, avisale al
  usuario que el resultado en SVG va a ser una aproximación.
