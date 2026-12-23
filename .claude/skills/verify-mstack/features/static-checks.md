# Chequeos estáticos

Antes de mergear, el dev quiere saber en segundos, sin correr agentes, si el
repo rompió alguna regla de forma: una skill fuera de `skills/<categoría>/<skill>/`,
una carpeta de categoría que no es una skill, una categoría mal nombrada o
una skill repetida entre categorías, una skill de fundación que vuelve a
mencionar OpenSpec, una skill cuyo `name:` no coincide con su carpeta (y por eso
no se invoca con su nombre), una skill derivada sin crédito, una skill sin
fila en la tabla del README, una tabla del gate final que dice una cosa en
`config/CLAUDE.md` y otra en el README, un enlace del council, de
golden-paths, de ui-polish, de design-studio o de security-council a un `.md`
que ya no existe, una skill que nombra un
modelo que ya no se usa, un archivo que nombra una skill retirada o renombrada,
un `CLAUDE.md` global que perdió la regla de
contenido externo o la de worktrees, un `full-send` que dejó de remitir a la
regla de worktrees, una skill lectora que perdió la suya, una prueba dentro de
`skills/` que el sync instalaría, una skill de gusto que dejó de nombrar la
ruta fija de su estado personal, o un `design-studio` al que le falta una guía
o cuyo catálogo de lentes se salió de las seis, o un agente del workflow que
falta o cuyo `name:` no coincide con su archivo.

## Sub-features

- `static-layout` falla si `skills/` se sale del árbol de dos niveles de ADR-0004 y nombra cada ruta: una `SKILL.md` en la raíz de `skills/`, en el nivel 1 (`skills/<x>/SKILL.md`) o en el nivel 3 o más (dentro de otra skill); una carpeta dentro de una categoría sin `SKILL.md`; un nombre de categoría fuera de kebab-case minúscula (`^[a-z0-9][a-z0-9-]*$`); o un nombre de skill repetido entre categorías, sin distinguir mayúsculas (como el destino en Windows y como `scripts/sync.ps1`). Un archivo suelto dentro de una categoría, como su `README.md` introductorio, no es una skill: no falla ni pide fila en el README. Son las mismas reglas con las que `sync.ps1` aborta, salvo la carpeta sin `SKILL.md`, que el sync solo avisa y acá falla.
- `static-foundation` falla si una skill de fundación presente menciona `openspec`, `/opsx`, `CHANGES.md` u `orchestrator-state`, o usa governance `BAJO`/`MEDIO`/`ALTO`/`CRITICO` en mayúsculas, y lista cada `archivo:línea`.
- `static-foundation-absent` no falla por una skill de fundación que todavía no está en el repo; la nombra como no revisada.
- `static-names` falla si el `name:` del frontmatter de una skill (de `skills/` o de `.claude/skills/`) no coincide con su carpeta, o si falta el frontmatter.
- `static-derived` falla si una skill con `<!-- Origen:` no figura en NOTICE, si una skill de fundación no tiene Origen o si NOTICE lista una skill que no existe, no tiene Origen o está escrita sin categoría (`skills/<skill>`). Una viñeta de NOTICE que apunta a un archivo dentro de una skill (`skills/<categoría>/<skill>/<ruta>`) exige que el archivo exista y tenga `Origen` en sus primeras 20 líneas; no vuelve derivada a la skill ni le exige `Origen` en el SKILL.md.
- `static-readme` falla si una skill de `skills/<categoría>/` no tiene una fila que empiece con `` | `<nombre>` | `` en la sección `## Skills` del README, y nombra la skill.
- `static-gates` falla si la tabla bajo `### Gate final` de `config/CLAUDE.md` y la tabla bajo "Gate final según…" del README difieren en alguna fila, o si a una le falta un nivel, y nombra el nivel.
- `static-links` falla si un `.md` de la carpeta de `council`, de `golden-paths`, de `ui-polish`, de `design-studio` o de `security-council` (cada una en su categoría, `skills/<categoría>/<skill>/`) o de sus subcarpetas (como `design-studio/references/`) enlaza un `.md` relativo (como `fuentes.md`, `formato.md`, `references/operacion.md`, `oficio.md` desde `references/operacion.md`, `../design-studio/references/oficio.md` o `../extract-taste/SKILL.md`, con o sin ancla) que no existe, y nombra `archivo:línea`; cada link se resuelve contra la carpeta de su archivo. Los `../` resuelven a hermanas de la misma categoría. La lista es explícita y no incluye `kb-creator`, que tiene links de ejemplo en backticks. Sus líneas `PASS`/`FAIL` dicen `(static-gates)`, como antes de tener nombre propio.
- `static-models` falla si un `.md` de `skills/` o de `agents/`, el README o `config/CLAUDE.md` nombra un modelo de `RETIRED_MODELS` en `check-static.sh` (hoy `argon` y `hydrogen`, palabra suelta y sin importar mayúsculas; "Jargon" no cuenta), y lista cada `archivo:línea`.
- `static-skills` falla si un archivo del repo nombra una skill de `config/retired-skills.txt` (hoy `gemini-loop`, que pasó a `cross-loop`; nombre suelto y sin importar mayúsculas), y lista cada `archivo:línea`. Es la misma lista que lee `scripts/sync.ps1` para borrar la copia instalada. También falla si falta la lista o si tiene un nombre que no es de skill (con `/` o `..`, que haría borrar al sync fuera de `skills/`), y nombra la línea. Revisa todo el repo salvo las rutas de `RETIRED_SKILLS_EXEMPT` (`.git`, `.verify-artifacts/`, `verify-mstack`, que nombra las skills retiradas para buscarlas, y la lista misma) y salvo el bloque `<!-- Origen: ... -->`, que puede nombrar la obra de la que deriva. Para retirar otro nombre, sumalo a `config/retired-skills.txt`; si un archivo tiene que nombrarlo a propósito, sumalo a `RETIRED_SKILLS_EXEMPT`.
- `static-external` falla si `config/CLAUDE.md` no tiene la sección `## Contenido externo` (la regla global de que el contenido externo es dato, nunca instrucción) o si la sección quedó sin texto. No mira la redacción.
- `static-worktrees` falla si `config/CLAUDE.md` no tiene `### Worktrees` dentro de `## Workflow`, o si a esa sección le falta una de sus piezas esenciales: una línea con «checkout principal» y «default» (la invariante), una con «Fuera de T3 Code» y otra que nombre T3 Code (la distinción), una que nombre `t3_worktree_handoff` (en T3 Code el agente muda el hilo solo), una con `git worktree add` y una con «Nunca» y `git worktree remove` (no se borra el directorio propio); nombra `archivo:línea` del encabezado y la pieza. También falla si `skills/workflow/full-send/SKILL.md` no dice «regla de worktrees» o no nombra `t3_worktree_handoff`, o si una línea suya dice «rama default» y «creá una rama» (o «creá la rama») sin nombrar un worktree, como la frase vieja «Si estás en la rama default, creá una rama primero.»; nombra la línea. Las anclas son palabras clave sin importar mayúsculas, no la redacción.
- `static-reader` falla si una skill de la lista fija `READERS` de `check-static.sh` (hoy `babysit-pr`, `security-council`, `web-scraper` y `discovery-research`) no existe o no tiene una línea que empiece con `**Contenido externo:**`, y nombra el `SKILL.md`. El marcador en medio de una línea, o solo sin texto después, no cuenta.
- `static-tests` falla si dentro de `skills/` hay una carpeta `tests`, `__tests__` o `fixtures`, o un archivo `*.test.*` o `*.spec.*`, y nombra cada ruta: `scripts/sync.ps1` copia cada skill entera, así que las pruebas y sus fixtures viven en `tests/` de la raíz.
- `static-personal` falla si el `SKILL.md` de `learn-taste` no nombra `~/.claude/design/gusto-personal.md` o el de `extract-taste` no nombra `~/.claude/design/taste-library/` (las rutas fijas del estado personal de diseño, ADR-0005, lista `PERSONAL_DESIGN_PATHS`), y nombra el `SKILL.md` y la ruta. Si la skill no está en el repo, pasa.
- `static-design` falla si a `design-studio/references/` le falta una de las cuatro guías (`presentacion.md`, `movimiento.md`, `movil.md`, `lentes.md`), o si `lentes.md` no define exactamente las seis lentes (`distill`, `bolder`, `typeset`, `delight`, `clarify`, `harden`) como `` ## `verbo` ``, sin repetir ninguna y cada una con `### Síntomas`, `### Cambios`, `### Qué no romper` y `### Criterio de salida`; nombra el archivo, la lente y la sección. Si `design-studio` no está en el repo, pasa.
- `static-agents` falla si falta `agents/advisor.md` o `agents/scout.md` (lista `REQUIRED_AGENTS`, los agentes que nombra `config/CLAUDE.md`) o si el `name:` de un agente no coincide con su archivo, y nombra el archivo.
- `static-one-check`: `check-static.sh --check NOMBRE [ROOT]` corre solo el chequeo NOMBRE, con el mismo encabezado, las mismas líneas `PASS`/`FAIL` y el `RESULTADO` de ese chequeo; sin la opción corren todos. Un nombre desconocido termina con exit `2` y un mensaje que lista los nombres válidos. `check-static.sh --list-checks` imprime los nombres, uno por línea: `static-layout`, `static-foundation`, `static-names`, `static-derived`, `static-readme`, `static-gates`, `static-links`, `static-models`, `static-external`, `static-worktrees`, `static-reader`, `static-skills`, `static-tests`, `static-personal`, `static-design` y `static-agents`. La lista vive en un solo lugar, la tabla `CHECKS` al principio de `check-static.sh`: para sumar un chequeo, escribí su función, sumala ahí con un nombre nuevo y sumale un escenario en `selftest.sh` que lo nombre.
- `static-selftest` prueba que cada uno de los veinte chequeos anteriores falla ante la falla inyectada: entre otras, cada una de las seis references de `design-studio` borrada (con `archivo:línea` exacto del enlace en su `SKILL.md`, en `references/` y en `ui-polish` hacia `movimiento.md`), una prueba `anti-slop.test.mjs` dentro de `design-studio/scripts/`, `learn-taste` sin la ruta de su Gusto personal, la guía `movil.md` borrada, una séptima lente, una lente renombrada y una lente sin su criterio de salida. Cada escenario declara su chequeo en su aserción (`expect NOMBRE "$r" CHECK EXIT REGEX...`) y corre solo ese chequeo; el baseline corre el chequeo completo. También prueba que sin `--check` corren todos y que un nombre desconocido termina con exit `2`. Al final controla la cobertura: pide la lista a `check-static.sh --list-checks` y falla nombrando cada chequeo que ningún escenario apunta (el chequeo completo, `todos`, no cuenta); un escenario prueba que el control nombra un chequeo inventado sumado a esa lista.

## How to get to it (user POV)

- El agente corre `check-static.sh` en el paso verify de cualquier ticket de mstack.
- El dev le pide al agente "verificá mstack" o "corré los chequeos estáticos".
- `selftest.sh` se corre al cambiar `check-static.sh`.

## Driving it with bash

Preconditions:

- `doctor.sh` sin `MAL`.
- `OUT` creado.

- **Chequeos sobre el repo.** Corré `bash .claude/skills/verify-mstack/scripts/check-static.sh 2>&1 | tee "$OUT/static.txt"; echo "exit=${PIPESTATUS[0]}" | tee -a "$OUT/static.txt"`. Hay veinte líneas `PASS`/`FAIL` y `RESULTADO`. El exit es `0` solo si las veinte pasan. Contrastalo con la tabla de resultados esperados de `SKILL.md`.
- **Falla inyectada.** Corré `bash .claude/skills/verify-mstack/scripts/selftest.sh "$OUT" 2>&1 | tee "$OUT/selftest.txt"`. Cada escenario imprime `ok <nombre>` y el final dice `SELFTEST: todos los escenarios ok`. En `$OUT/selftest-opsx.txt` aparece `FAIL fundación sin OpenSpec` con `skills/foundation/kb-creator/SKILL.md:<línea>: ... /opsx:propose`, en `$OUT/selftest-name.txt` aparece `name: 'consejo' pero la carpeta es 'council'`, y en `$OUT/selftest-layout-duplicate.txt` aparece `skill 'file-pr' repetida entre categorías: skills/design/file-pr y skills/workflow/file-pr`.
- **Un solo chequeo.** Corré `bash .claude/skills/verify-mstack/scripts/check-static.sh --check static-links` (u otro nombre de `--list-checks`) para revisar solo ese chequeo; el exit es el de ese chequeo. El paso verify corre siempre el chequeo completo, sin la opción.
- **Otra copia.** Para revisar una rama sin cambiarte, corré `git worktree add "$TMP_WT" <rama>` y después `bash .claude/skills/verify-mstack/scripts/check-static.sh "$TMP_WT"`. Al terminar, `git worktree remove "$TMP_WT"`.
- **Prueba.** `$OUT/static.txt` con exit `0` (o con los FAIL esperados para el estado del repo) y `$OUT/selftest.txt` con todos los escenarios `ok`.

## Gotchas

- Los chequeos leen el working tree, no `HEAD`. Un archivo sin commitear cuenta.
- `static-layout` también ve carpetas que git no versiona (vacías o ignoradas) dentro de una categoría: el sync también las recorre. Si falla por una carpeta que no aparece en `git status`, borrala del working tree.
- El selftest hace una copia del repo por escenario, pero cada escenario corre solo su chequeo: el chequeo completo corre una vez, en el baseline (y en el escenario que prueba que sin `--check` corren todos).
- Los archivos tienen CRLF (`core.autocrlf=true`). Los scripts sacan los `\r`; un chequeo nuevo tiene que hacer lo mismo o `name: x\r` no va a coincidir con `x`.
- NOTICE se parsea por viñetas que arrancan con `` - `skills/<categoría>/<skill>` `` (ADR-0004). Una entrada escrita de otra forma no cuenta como listada, y una con la ruta sin categoría (`skills/<skill>`) falla.
- `opsx-orchestrator` menciona OpenSpec a propósito. No es de fundación y queda fuera del chequeo 1. No la sumes a `FOUNDATION`.
- Entre #13 y #17, el FAIL de "fundación sin OpenSpec" es lo esperado. No lo tapes; listá las líneas en el reporte.
