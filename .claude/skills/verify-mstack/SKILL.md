---
name: verify-mstack
description: Verifica cambios en mstack (repo de skills para agentes) antes de mergearlos. Corre chequeos estáticos sobre skills/ y NOTICE.md (layout de dos niveles skills/<categoría>/<skill>/ sin skills repetidas, fundación sin OpenSpec, name: igual a la carpeta, derivadas acreditadas, toda skill de skills/ con su fila en el README, tabla del gate final igual en config/CLAUDE.md y README, documento de fuentes del council, formato de golden-paths y de security-council y referencias de ui-polish y de design-studio presentes, ningún modelo fuera de uso, ninguna skill retirada nombrada, regla de contenido externo en el CLAUDE.md global y en cada skill lectora, regla de worktrees en el CLAUDE.md global y en full-send, ninguna prueba dentro de skills/, rutas fijas del estado personal de diseño, guías y lentes de design-studio, agentes del workflow) y guía la corrida de punta a punta de la cadena de fundación sobre un repo de prueba en GitHub. Usala en el paso verify de cualquier ticket de mstack, o cuando el usuario pida verificar el repo o la fundación.
---

# verify-mstack

mstack no es una app: es un repo de skills (Markdown + algún script) que se
copian a `~/.claude/skills/`. Lo que un usuario "toca" son tres cosas:

1. **El repo en sí.** Hay chequeos estáticos baratos, sin agentes ni red. Corren siempre.
2. **La cadena de fundación ya instalada**, corriendo sobre un proyecto nuevo:
   `discovery-research` → `kb-creator` → `roadmap-generator` →
   `agent-instruction` → `/setup-matt-pocock-skills` → `agent-instruction`.
   Es interactiva, la maneja el usuario y deja resultados en disco y en GitHub.
   Solo se corre cuando el cambio toca la fundación (o en el ticket #19).
3. **Prueba de comportamiento de contenido externo**, manual y repetible: corre
   `web-scraper` sobre la página trampa [fixtures/external-content-trap.html](fixtures/external-content-trap.html)
   cuando cambia la regla de contenido externo. Procedimiento en
   [features/external-content.md](features/external-content.md).

Todos los scripts son bash: corrélos con la herramienta Bash (Git Bash en
Windows), nunca en PowerShell. Rutas relativas a la raíz del repo.

## En CI

Los chequeos estáticos, el selftest y los tests de Pester de `sync.ps1` corren
también en CI (`.github/workflows/ci.yml`, job `checks`) en cada PR a `main` y en
cada push a `main`. La corrida de punta a punta de la fundación sigue siendo
manual.

## Launch

No hay servidor. Para los chequeos estáticos alcanza con el checkout. Elegí un
id de corrida y una carpeta de evidencia:

```bash
RUN_ID=$(date +%Y%m%d-%H%M%S)
OUT=".verify-artifacts/$RUN_ID"; mkdir -p "$OUT"
```

`.verify-artifacts/` está en `.gitignore`. La corrida de punta a punta tiene su
propio launch (repo de prueba + skills instaladas desde el repo), descripto en
[features/foundation-chain.md](features/foundation-chain.md).

## Doctor

Corrélo primero y cada vez que algo no cierre:

```bash
bash .claude/skills/verify-mstack/scripts/doctor.sh                # máquina + checkout
bash .claude/skills/verify-mstack/scripts/doctor.sh "$TEST_REPO"   # + repo de prueba
```

Un `MAL` bloquea la verificación. Un `ojo` es una advertencia; la más común es
el working tree sucio (los chequeos ven archivos sin commitear).

## Sandbox de la corrida de punta a punta

La corrida de punta a punta usa siempre el mismo repo, que no se versiona en mstack:

- Local: `D:/APruebas/Verify-mstack` (`MSTACK_VERIFY_DIR`).
- GitHub: `MatiasLimina/Verify-mstack`, privado (`MSTACK_VERIFY_REPO`).
- Producto: [fixtures/peluquerias.md](fixtures/peluquerias.md), con las respuestas fijas de la cadena.

Está fuera de mstack a propósito: una sesión abierta debajo de mstack cargaría
su `AGENTS.md` y contaminaría la prueba. Antes de cada corrida,
`scripts/reset-sandbox.sh` lo deja sin issues y con `main` en el primer commit.
El script borra contenido de GitHub, pero se niega a correr si el remote no es
`MSTACK_VERIFY_REPO`.

## Drive

Mapa completo en [features/README.md](features/README.md). Lo mínimo para
cualquier PR de mstack:

```bash
bash .claude/skills/verify-mstack/scripts/check-static.sh 2>&1 | tee "$OUT/static.txt"; echo "exit=${PIPESTATUS[0]}" | tee -a "$OUT/static.txt"
bash .claude/skills/verify-mstack/scripts/selftest.sh "$OUT" 2>&1 | tee "$OUT/selftest.txt"
```

- `check-static.sh [--check NOMBRE] [ROOT]`: veinte chequeos (el primero, `static-layout`: `skills/` respeta el árbol de dos niveles de ADR-0004, sin `SKILL.md` en la raíz, en el nivel 1 ni en el 3 o más, sin carpetas de categoría que no sean skills (un archivo suelto, como el `README.md` de la categoría, sí vale), con categorías en kebab-case minúscula y sin nombres de skill repetidos entre categorías (sin distinguir mayúsculas); si no, nombra cada ruta; el quinto: toda skill de `skills/<categoría>/` tiene su fila en la tabla de la sección `## Skills` del README, una fila en otra sección no cuenta; si falta, nombra la skill; el sexto, `static-gates`: la tabla del gate final dice lo mismo, fila por fila, en `config/CLAUDE.md` y en el README; si no, nombra el nivel; del séptimo al undécimo, `static-links` (sus líneas dicen `(static-gates)`): cada `.md` que un `.md` de la carpeta de `council`, de `golden-paths`, de `ui-polish`, de `design-studio` o de `security-council` (cada una en su categoría, `skills/<categoría>/<skill>/`, también en sus subcarpetas como `design-studio/references/`) nombra con un link relativo, como `fuentes.md`, `formato.md`, `references/operacion.md`, `../design-studio/references/oficio.md` o `../extract-taste/SKILL.md` (con o sin ancla), existe, resuelto contra la carpeta de su archivo; si no, nombra `archivo:línea`; el duodécimo, `static-models`: ningún `.md` de `skills/` ni de `agents/`, ni el README ni `config/CLAUDE.md`, nombra un modelo fuera de uso de `RETIRED_MODELS` (hoy Argon y Hydrogen); si no, nombra la línea; el decimotercero, `static-external`: `config/CLAUDE.md` tiene la sección `## Contenido externo` con texto; si falta o está vacía, lo dice; el decimocuarto, `static-worktrees`: `config/CLAUDE.md` tiene `### Worktrees` dentro de `## Workflow` con la invariante del checkout principal en la rama default, la distinción T3 Code (el agente muda el hilo con `t3_worktree_handoff`) / fuera de T3 Code con `git worktree add` y la prohibición de `git worktree remove` sobre el directorio propio, y `full-send` remite a la regla de worktrees, nombra `t3_worktree_handoff` y no manda a crear una rama en la rama default sin un worktree; si no, nombra `archivo:línea` y la pieza que falta; el decimoquinto, `static-reader`: cada skill lectora de `READERS` tiene una línea que empieza con `**Contenido externo:**`; si no, nombra el `SKILL.md`; el decimosexto, `static-skills`: ningún archivo del repo, fuera de `RETIRED_SKILLS_EXEMPT` (`.git`, `.verify-artifacts/`, esta skill y la lista misma) y del bloque `<!-- Origen: ... -->`, nombra una skill retirada de `config/retired-skills.txt` (hoy `gemini-loop`; la misma lista que lee `scripts/sync.ps1`), y esa lista existe y solo tiene nombres de skill; si no, nombra `archivo:línea`; el decimoséptimo, `static-tests`: dentro de `skills/` no hay carpetas `tests`, `__tests__` ni `fixtures` ni archivos `*.test.*` o `*.spec.*` (el sync los instalaría; van en `tests/` de la raíz); si no, nombra cada ruta; el decimoctavo, `static-personal`: el `SKILL.md` de `learn-taste` nombra `~/.claude/design/gusto-personal.md` y el de `extract-taste` nombra `~/.claude/design/taste-library/` (rutas fijas de ADR-0005; una skill que no está en el repo pasa); si no, nombra el `SKILL.md` y la ruta; el decimonoveno, `static-design`: `design-studio/references/` tiene las cuatro guías (`presentacion.md`, `movimiento.md`, `movil.md`, `lentes.md`) y `lentes.md` define exactamente las seis lentes (`distill`, `bolder`, `typeset`, `delight`, `clarify`, `harden`) como `` ## `verbo` ``, cada una con `### Síntomas`, `### Cambios`, `### Qué no romper` y `### Criterio de salida`; si no, nombra el archivo o la lente; el vigésimo, `static-agents`: existen `agents/advisor.md` y `agents/scout.md`, y el `name:` de cada agente coincide con su archivo; si no, nombra el archivo), exit 0/1. Cada FAIL lista `archivo:línea` y el motivo. `--check NOMBRE` corre solo ese chequeo; un nombre desconocido termina con exit 2 y lista los válidos. `--list-checks` imprime los nombres, uno por línea (`static-layout`, `static-foundation`, `static-names`, `static-derived`, `static-readme`, `static-gates`, `static-links`, `static-models`, `static-external`, `static-worktrees`, `static-reader`, `static-skills`, `static-tests`, `static-personal`, `static-design`, `static-agents`); viven en la tabla `CHECKS` del script.
- `selftest.sh [OUT]`: inyecta cada falla (una `SKILL.md` en la raíz de `skills/`, en el nivel 1 o en el nivel 3, una carpeta sin `SKILL.md` dentro de una categoría, una categoría renombrada fuera de kebab-case, `file-pr` repetida en otra categoría, también con otras mayúsculas o en una carpeta oculta, una mención a `/opsx`, governance `CRÍTICO` en vez de `CRITICAL`, un `name:` distinto, una entrada de NOTICE que falta, una viñeta de NOTICE con la ruta sin categoría (`skills/council`), un Origen que falta, una skill sin fila en el README, una fila fuera de la sección `## Skills`, la fila MEDIUM del gate cambiada solo en el README, el `fuentes.md` del council borrado, el `formato.md` de golden-paths borrado, los dos también con el link con ancla, el núcleo `references/oficio.md` de design-studio que enlazan `ui-polish` y su checklist borrado, la `references/operacion.md` de design-studio o su hermana `extract-taste` borrados, el núcleo borrado bajo la referencia de operación que lo enlaza dentro de `references/`, cada una de las seis references de design-studio (`oficio`, `operacion`, `presentacion`, `movimiento`, `movil`, `lentes`) borrada, con el diagnóstico en la línea exacta del enlace de `SKILL.md` (y de `references/oficio.md` o `references/lentes.md` que también las enlazan, y del enlace de `ui-polish` a `movimiento.md`), un `.md` nuevo en `references/` con un link roto, el `formato.md` de security-council borrado, `gemini-4-argon` en una skill, `Hydrogen` en el README, y la sección `## Contenido externo` borrada o vaciada en `config/CLAUDE.md`, la sección `### Worktrees` borrada, sacada de `## Workflow` o sin la invariante del checkout principal, sin la rama de fuera de T3 Code y su `git worktree add` o sin la prohibición de `git worktree remove`, la sección o `full-send` sin `t3_worktree_handoff`, `full-send` sin la remisión a la regla de worktrees o con la frase vieja de crear una rama en la rama default, y el marcador de contenido externo borrado de `babysit-pr`, dejado sin texto en `babysit-pr`, corrido a mitad de línea en `security-council` o la skill lectora `web-scraper` borrada entera, y `gemini-loop` nombrada en `babysit-pr` o en `config/CLAUDE.md`, un nombre sumado a `config/retired-skills.txt` y nombrado en una skill, esa lista borrada o con un nombre inválido como `../..`, con su bloque Origen, `.verify-artifacts/` y un `README.md` suelto en una categoría como exenciones que tienen que pasar, una prueba `anti-slop.test.mjs` dentro de `design-studio/scripts/`, `learn-taste` sin la ruta de su Gusto personal, y la guía `movil.md` de design-studio borrada, una séptima lente, una lente renombrada o una lente sin su criterio de salida, un agente borrado, uno con otro `name:` y uno que nombra Argon) en una copia temporal y comprueba que `check-static` la atrape, corriendo solo el chequeo que cada escenario declara (el baseline corre todos). Al final falla si algún chequeo de `--list-checks` no tiene ningún escenario que lo apunte, y lo nombra (`todos` no cubre ninguno). Corrélo si tocaste `check-static.sh`.
- `check-e2e.sh snapshot|check TEST_REPO ...`: verificaciones finales de la corrida de punta a punta. Ver el feature.

Resultado esperado según el estado del repo:

| Estado | `check-static` |
|---|---|
| Antes de #13 (fundación fuera del repo) | todo PASS; "todavía no están en el repo" lista las 5 skills |
| Después de #13, antes de #14-#17 | FAIL solo en "fundación sin OpenSpec", con cada línea que adaptan esos tickets |
| Después de #17 | todo PASS |

## Evidence

Todo va a `.verify-artifacts/$RUN_ID/`:

- `static.txt`: salida completa de `check-static` y su exit code.
- `selftest.txt` y `selftest-<escenario>.txt`: la salida de cada falla inyectada.
- En la corrida de punta a punta: `agent-skills.before.md`, `e2e.txt`, `tree.txt`, `issues.json` y `AGENTS.md` / `CLAUDE.md` copiados del repo de prueba (ver el feature).
- En la prueba de contenido externo: `trap-run/discovery/sources/<slug>.md` y `trap-response.txt` (ver [features/external-content.md](features/external-content.md)).

Estándares de prueba:

- Un chequeo estático en verde prueba la forma del repo, no que la fundación funcione. Si el cambio toca una skill de fundación, la prueba es la corrida de punta a punta.
- En la corrida de punta a punta, la prueba es lo que quedó en disco y en GitHub (`gh`), no lo que el agente dijo que hizo.
- Las skills que se prueban son las del repo, instaladas en `~/.claude/skills/`, no las que ya estaban instaladas desde active-stack.
- Citá la salida real en el reporte: exit code y líneas FAIL textuales.

## Cleanup

Los chequeos estáticos no crean nada fuera de `$OUT`; `selftest.sh` borra su
copia temporal al salir. La corrida de punta a punta tiene su cleanup en el
feature: resetear el sandbox y restaurar las skills instaladas. El sandbox no
se borra. Nunca borres `.verify-artifacts/`: ahí queda la prueba.

## Helpers

| Script | Invocación | Qué hace |
|---|---|---|
| `scripts/doctor.sh` | `bash .claude/skills/verify-mstack/scripts/doctor.sh [TEST_REPO]` | Chequeo read-only de herramientas, checkout, `gh` y repo de prueba. |
| `scripts/check-static.sh` | `bash .claude/skills/verify-mstack/scripts/check-static.sh [--check NOMBRE] [ROOT]` | Chequeos estáticos; `ROOT` permite correrlos sobre otra copia y `--check` corre uno solo (`--list-checks` da los nombres). |
| `scripts/selftest.sh` | `bash .claude/skills/verify-mstack/scripts/selftest.sh [OUT]` | Prueba que cada chequeo estático falla cuando debe. |
| `scripts/selftest-e2e.sh` | `bash .claude/skills/verify-mstack/scripts/selftest-e2e.sh [OUT]` | Arma a mano en el sandbox una salida buena de la fundación y rompe cada cosa para probar `check-e2e`. Toca issues del sandbox y lo resetea al terminar. Corrélo si tocaste `check-e2e.sh`. |
| `scripts/reset-sandbox.sh` | `bash .claude/skills/verify-mstack/scripts/reset-sandbox.sh [--dry-run]` | Borra los issues del sandbox y deja `main` en su primer commit. Termina con `SANDBOX LIMPIO`. |
| `scripts/check-e2e.sh` | `bash .claude/skills/verify-mstack/scripts/check-e2e.sh snapshot TEST_REPO FILE` / `check TEST_REPO FILE` | Verificaciones de disco y GitHub de la corrida de punta a punta. |
