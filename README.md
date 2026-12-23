# mstack

Mi stack personal de skills para agentes (Claude Code y T3 Code), armado
tomando lo que más me sirve de otros stacks y adaptándolo a mi forma de
trabajar.

## Skills

Las skills viven en `skills/<categoría>/<skill>/` y se instalan planas en
`~/.claude/skills/<skill>/` ([ADR-0004](docs/adr/0004-skills-por-categoria-en-repo-e-instalacion-plana.md)).
Cada categoría tiene un `README.md` que explica qué agrupa.

### Workflow

El día a día: revisar cambios, consultar al council, abrir y vigilar PRs, y el modo OpenSpec. Carpeta: [`skills/workflow/`](skills/workflow/README.md).

| Skill | Decí | Qué hace | Origen |
|---|---|---|---|
| `cross-loop` | "cross loop" | Revisa un cambio en loop, hasta que los dos agentes estén de acuerdo, con un revisor de otro proveedor que el del hilo: si el hilo es Claude revisa Gemini (Neon en MEDIUM y HIGH, Carbon en CRITICAL o cuando lo pedís); si es de otro proveedor revisa Opus. Más razonamiento y rondas en HIGH y CRITICAL. Sin fallback: si el revisor no está disponible, reporta el bloqueo. | Adaptada de `sol-loop` ([tstack](https://github.com/t3dotgg/tstack)) |
| `file-pr` | "abrí el PR" | Abre un PR con título y descripción concisos, sin secretos. | Adaptada de `file-pr` ([tstack](https://github.com/t3dotgg/tstack)) |
| `babysit-pr` | "vigilá el PR" | Vigila CI y reviews del PR hasta que esté listo para mergear. Incluye `pr-wait`. | Adaptada de `babysit-pr` ([tstack](https://github.com/t3dotgg/tstack)) |
| `council` | "council" | Convoca a Opus, Gemini y un tercer modelo a elección para revisar o dar feedback. Gemini es Carbon si revisa un cambio CRITICAL o de seguridad, y Neon para todo lo demás. Si no nombrás al tercero, te recomienda un modelo gratis de OpenCode (motivo y dos alternativas, según sus [fuentes](skills/workflow/council/fuentes.md)) y espera tu OK. | Adaptada de `council` ([tstack](https://github.com/t3dotgg/tstack)) |
| `full-send` | "full send" | Lleva el cambio solo hasta un PR mergeado: prueba, code-review, cross-loop, PR y vigilancia. | Adaptada de `full-send` ([tstack](https://github.com/t3dotgg/tstack)) |
| `full-stop` | "full stop" | Igual que `full-send`, pero deja el PR listo sin mergear. | Adaptada de `full-stop` ([tstack](https://github.com/t3dotgg/tstack)) |
| `opsx-orchestrator` | "opsx" | Modo orquestador OpenSpec (propose/apply/archive), opt-in para proyectos que usan `openspec/`. | Propia (antes vivía en el `CLAUDE.md` global) |
| `leaving-pr-comments` | (automática) | Formatea los comentarios que un agente deja en GitHub en tu nombre. La usan `file-pr` y `babysit-pr`. | Adaptada de `leaving-pr-comments` ([tstack](https://github.com/t3dotgg/tstack)) |
| `unslop` | `/unslop` | Saca de un texto las marcas típicas de la escritura de IA. Solo la invocás vos. | Copia de `unslop` ([pstack](https://github.com/cursor/plugins/tree/main/pstack)) |
| `create-verification-skill` | `/create-verification-skill` | Crea en `.claude/skills/` la skill `verify-<proyecto>` de un repo: cómo levantar la app, manejarla como un usuario y guardar la prueba. Se corre una vez por proyecto. Solo la invocás vos. | Adaptada de `create-verification-skill` ([pstack](https://github.com/cursor/plugins/tree/main/pstack)) |
| `maintain-verification-skill` | `/maintain-verification-skill` | Recorre la app y corrige la skill `verify-<proyecto>` si quedó vieja, con un PR como máximo. Solo la invocás vos. | Adaptada de `maintain-verification-skill` ([pstack](https://github.com/cursor/plugins/tree/main/pstack)) |

### Diseño

Explorar, medir, aprender y pulir diseño. Carpeta: [`skills/design/`](skills/design/README.md).

| Skill | Decí | Qué hace | Origen |
|---|---|---|---|
| `design-studio` | `/design-studio` | Explora un diseño (web, móvil, escritorio o imagen): Gemini Neon lidera, tres diseñadores proponen en paralelo (Neon, Opus y un modelo gratis de OpenCode que te recomienda, como el `council`), con los mismos assets que genera la sesión, y elegís entre capturas. Cada opción pasa el Chequeo anti-slop (capturas y señales de salida genérica de IA) antes de la crítica visual de Neon, que receta Lentes; si pedís un Estudio profundo, una segunda ronda refina dos finalistas aplicándolas. La ganadora queda como Diseño aprobado en `docs/design/<slug>/`, con `tokens.css` y ficha de handoff para implementarla. Lee `DESIGN.md` y tu Gusto personal; si das referencias visuales (hasta 2) las mide con `extract-taste`, y si no, usa tu Biblioteca de referencias. Los diseñadores siguen módulos de oficio (núcleo, operación, presentación, movimiento y móvil) que frenan los clichés visuales de la IA. Al cerrar te ofrece `/learn-taste`. Solo la invocás vos. | Propia, con referencias de `frontend-design` ([anthropics/skills](https://github.com/anthropics/skills)) e `interface-design` ([Dammyjay93](https://github.com/Dammyjay93/interface-design)) |
| `extract-taste` | "extraé el gusto de `<fuente>`" | Convierte una referencia visual (URL, imagen, video o app) en un lienzo con su gusto: paleta, tipografías, escala, firma y piezas en código, con valores medidos y de 3 a 6 reglas con números. Queda en `docs/design/taste/<fuente>/`, o en tu biblioteca personal `~/.claude/design/taste-library/<fuente>/` si lo pedís; la fuente nunca se commitea. | Adaptada de `extract-taste` ([ibelick/skills](https://github.com/ibelick/skills)) |
| `learn-taste` | `/learn-taste` | Convierte las correcciones de diseño de la sesión en reglas con su motivo y las escribe en `docs/design/DESIGN.md` o, si valen para todos tus proyectos, en tu gusto personal `~/.claude/design/gusto-personal.md`. Propone cada regla con su destino y escribe solo las que aprobás; un motivo que no diste se marca como inferido y se confirma antes. Solo la invocás vos. | Adaptada de `learn-taste` ([emilkowalski/skills](https://github.com/emilkowalski/skills)) |
| `ui-polish` | `/ui-polish` | Pule UI ya implementada, después de `implement` en tickets de UI: muestra una Revisión de UI con Observaciones P0-P3 (`archivo:línea` y arreglo propuesto) sobre los archivos de UI que cambió la rama o las rutas que nombres, sin tocar el código; espera que elijas y aplica el Pulido de las aprobadas, con tests y un único commit `style: pulir UI (#N)`. Web, móvil y escritorio. Respeta `docs/design/DESIGN.md` y tu Gusto personal, mide la fidelidad contra el Diseño aprobado de la rama (tokens, handoff y capturas) y usa el núcleo de oficio y la guía de movimiento de `design-studio`. A diferencia de `design-critique`, `accessibility-review` y `design-system`, que critican diseños y mockups, lee y arregla el código. Solo la invocás vos. | Adaptada de `audit` y `polish` ([pbakaus/impeccable](https://github.com/pbakaus/impeccable)) |

### Seguridad

Auditar la seguridad y blindar los flujos críticos. Carpeta: [`skills/security/`](skills/security/README.md).

| Skill | Decí | Qué hace | Origen |
|---|---|---|---|
| `security-council` | `/security-council` | Audita la seguridad de un sistema o consulta qué medidas tomar: Gemini Neon orquesta, Opus y Gemini Carbon auditan en paralelo y el reporte priorizado queda en `docs/security/` (ignorado por git si el repo es público). Solo la invocás vos. | Propia |
| `golden-paths` | `/golden-paths` | Audita los flujos críticos de un repo existente (Inicial o Actualización), registra sus archivos dueños y governance en `docs/golden-paths/registry.json` y deja un plan de blindaje en 5 bloques en `docs/golden-paths/audit.md` listo para `to-spec`. Solo la invocás vos. | Propia |

### Fundación

La cadena de arranque de un proyecto grande y vacío; el orden está más abajo, en la subsección Fundación de la sección Workflow. Carpeta: [`skills/foundation/`](skills/foundation/README.md).

| Skill | Decí | Qué hace | Origen |
|---|---|---|---|
| `discovery-research` | "investiguemos el producto" | Fundación, paso opcional: investiga competidores (con `web-scraper`) y guía una Q&A sobre el producto antes de la KB. Deja el resultado en `discovery/`. | Adaptada de [Group-Active-IA/discovery-research](https://github.com/Group-Active-IA/discovery-research) |
| `web-scraper` | "investigá este competidor: `<URL>`" | Saca de la URL de un competidor una nota con esquema fijo. La usa `discovery-research`. | Adaptada de [Group-Active-IA/web-scraper](https://github.com/Group-Active-IA/web-scraper) |
| `kb-creator` | "armá la KB" | Fundación: arma la base de conocimiento del proyecto en `knowledge-base/`, el vocabulario en `GLOSSARY.md` y las decisiones como ADRs en `docs/adr/`. | Adaptada de [Group-Active-IA/kb-creator](https://github.com/Group-Active-IA/kb-creator) |
| `roadmap-generator` | "armá el roadmap" | Fundación: publica el plan de trabajo como un issue de roadmap en GitHub, con una línea de task list por spec futura. | Adaptada de [Group-Active-IA/roadmap-generator](https://github.com/Group-Active-IA/roadmap-generator) |
| `agent-instruction` | "generá el AGENTS.md" | Fundación: escribe las instrucciones del proyecto en `AGENTS.md` (y un `CLAUDE.md` que lo importa) a partir de la KB y el roadmap, sin pisar las secciones ajenas como `## Agent skills`. | Adaptada de [JuanCruzRobledo/agent-instruction](https://github.com/JuanCruzRobledo/agent-instruction) |

## Agentes

Sub-agentes de solo lectura que viven en `agents/` y se instalan en
`~/.claude/agents/`. Los dos son propios.

| Agente | Modelo | Qué hace |
|---|---|---|
| `advisor` | Opus | Segunda opinión en dos casos: el mismo error falla 2 veces seguidas, o aceptás que reemplace el gate final porque no hay ruta al revisor. |
| `scout` | Haiku | Barridos grandes de archivos y documentación; devuelve rutas y líneas. |

## Workflow

El modo de trabajo de Matt Pocock con agregados. Los pasos con `/` los
escribís vos (esas skills no las puede invocar un agente); el resto lo encadena
el agente. Tracker en GitHub Issues: un PR por ticket, salvo las specs todas
LOW/MEDIUM, que van en un PR por spec
([ADR-0003](docs/adr/0003-implement-spec-con-un-pr-por-spec-solo-en-low-medium.md)).

```
/mattpocock-skills:grill-with-docs ─┬─ (trabado / dudas de diseño) ──→ council          [divergente]
                                    ├─ (cómo se ve algo) ──→ /design-studio → docs/design/
                                    ├─ (dudas de seguridad) ──→ /security-council → docs/security/
                                    └─ (blindar flujos críticos) ──→ /golden-paths → docs/golden-paths/
                  ▼
/mattpocock-skills:to-spec        → issue de spec
                  ▼
/mattpocock-skills:to-tickets     → issues hijos con bloqueos y governance:*
                  ▼
¿algún ticket HIGH/CRITICAL o sin label? (ADR-0003)
  ├─ no → /mattpocock-skills:implement-spec #<spec>  (en su worktree; worktrees en paralelo, un PR por spec)
  │         ▼
  │       verify-<proyecto> → gate final del nivel de la spec → PR listo → babysit-pr
  └─ sí → por ticket desbloqueado (su worktree, rama <tipo>/<N>-<slug>):
            /mattpocock-skills:implement #N en su worktree  (tdd + code-review) ── (mismo error 2 veces) ──→ advisor  [causa raíz]
                    │ └─ (ticket de UI, opcional) ──→ /ui-polish
                    ▼
            verify-<proyecto>                                        [¿funciona de verdad?]
                    ▼
            gate final según governance                              [convergente]
                    ▼
            file-pr (Closes #N) → babysit-pr   ← full-stop / full-send encadenan desde verify
```

Todo trabajo que abre un PR corre en su propio worktree y el checkout
principal queda en `main` y limpio (regla en `config/CLAUDE.md`, "Worktrees").

Cada proyecto necesita antes `/mattpocock-skills:setup-matt-pocock-skills` con
GitHub como tracker.

Gate final según el nivel de governance del cambio (detalle en `config/CLAUDE.md`):

| Nivel | Revisión |
|---|---|
| LOW | Tests en verde |
| MEDIUM | `mattpocock-skills:code-review` + `cross-loop` |
| HIGH | `mattpocock-skills:code-review` + `cross-loop` |
| CRITICAL | `mattpocock-skills:code-review` + `cross-loop` + `council` |

### Fundación

Solo para proyectos grandes y vacíos; el resto arranca directo con
`/mattpocock-skills:grill-with-docs`. Es una cadena sin orquestador ni archivo
de estado: cada skill lee de disco o de GitHub lo que dejó la anterior y termina diciéndote
el próximo comando.

```
discovery-research (opcional, con web-scraper)   → discovery/
          ▼
kb-creator                                       → knowledge-base/, GLOSSARY.md, docs/adr/
          ▼
roadmap-generator                                → issue de roadmap en GitHub (task list)
          ▼
agent-instruction                                → AGENTS.md + CLAUDE.md (@AGENTS.md)
          ▼
/mattpocock-skills:setup-matt-pocock-skills      → agrega ## Agent skills a AGENTS.md
          ▼
agent-instruction (otra vez)                     → suma las skills de Matt, conserva ## Agent skills
```

Lo que produce cae en los formatos que ya leen las skills de Matt. Después,
cada ítem del issue de roadmap entra al workflow normal con
`/mattpocock-skills:grill-with-docs`; cuando `to-spec` crea la spec, el agente
deja la línea del ítem como `- [ ] R-NN #N` (conserva el ID y reemplaza el
resto) y GitHub la tilda sola al cerrarse la spec.

## Instalación

Clonar el repo y correr el script de sincronización (copia las skills, los
agentes y `config/CLAUDE.md` a `~/.claude/`, haciendo backup en `CLAUDE.md.bak`
sin tocar tus otras skills ni agentes):

```powershell
git clone https://github.com/MatiasLimina/mstack
cd mstack
.\scripts\sync.ps1
```

Para actualizar después de un `git pull`, volvé a correr `.\scripts\sync.ps1`.
Acepta `-DryRun` (muestra qué cambiaría sin escribir nada) y `-SkipClaudeMd`
(deja intacto el `CLAUDE.md` global).

**Ojo:** cada skill de mstack instalada en `~/.claude/skills/` se reemplaza entera
en cada sincronización, así que lo que edites a mano ahí se pierde. Las
ediciones van en el repo de mstack. Las skills de otras fuentes no se tocan.

Con los agentes pasa lo mismo: se reemplazan solo los que publica mstack
(`advisor` y `scout`). Si el instalado era distinto, queda en `<agente>.md.bak`.

Cuando mstack retira o renombra una skill, el nombre viejo va a
`config/retired-skills.txt`, y el script borra su copia instalada en
`~/.claude/skills/` y la informa con `REMOVED`. Solo borra las de esa lista: una
skill que instalaste por tu cuenta no se toca, aunque no esté en el repo.

Si usás Antigravity (Gemini Neon en T3 Code), el script también mantiene
`~/.gemini/config/skills.json`: ahí las rutas al plugin de Matt llevan la
versión, y Claude Code borra la versión vieja al actualizar el plugin. El
script las reapunta a la versión instalada (backup en `skills.json.bak`) y
avisa con `WARN` de cualquier ruta que no exista. También saca la entrada que
apunte a una skill retirada dentro de `~/.claude/skills/`. Volvé a correrlo después de
cada actualización del plugin. `-SkipAntigravity` lo saltea.

T3 Code no lee ese archivo: arma para Antigravity una config aislada por
provider en `~/.t3/userdata/providers/antigravity/<hash>/config/`. Después de
reapuntar, el script copia `skills.json` a cada una (backup en
`skills.json.bak` si la copia difería). Si no encuentra ninguna, avisa con
`WARN` y sigue: abrí Antigravity una vez en T3 Code y volvé a correrlo.
`-T3AntigravityProvidersDir` cambia la carpeta de providers.

Para que Neon siga el mismo workflow que Claude, el script también mantiene en
`~/.gemini/GEMINI.md` un bloque entre `<!-- BEGIN MSTACK … -->` y
`<!-- END MSTACK -->` con `config/CLAUDE.md` y un preámbulo para Neon (que
resuelva o ignore lo que es solo de Claude, como `scout` o `advisor`, y que
saltee engram si no tiene sus herramientas). El resto del archivo, como el
bloque de engram, queda intacto; si el archivo cambia, el anterior queda en
`GEMINI.md.bak`. Si el bloque ya existe pero quedó desactualizado, reemplaza
solo lo que hay entre los marcadores. Si los marcadores no cuadran (BEGIN sin
END, END sin BEGIN, END antes que BEGIN o más de un bloque), avisa con `WARN`,
no toca el archivo y sigue con el resto del sync: arreglalo a mano y volvé a
correrlo. T3 Code recopia `~/.gemini/GEMINI.md` a su provider de Antigravity en
cada hilo nuevo, así que el bloque llega al próximo hilo de Neon. Ojo: Gemini
CLI y Antigravity fuera de T3 leen el mismo archivo y también lo reciben.
`-SkipAntigravity` también saltea este paso, y `-GeminiMd` cambia la ruta.

Los tests del script corren contra carpetas temporales:

```powershell
Invoke-Pester -Path .\scripts\sync.Tests.ps1
```

### Dependencias

El workflow usa skills de terceros que este repo no copia:

```powershell
# Matt Pocock (grill-with-docs, to-spec, implement, tdd, code-review): plugin, se actualiza solo
claude plugin marketplace add mattpocock/skills
claude plugin install mattpocock-skills@mattpocock --scope user
```

No mezcles el plugin de Matt con copias sueltas de sus skills en
`~/.claude/skills`: quedarían duplicadas.

Las skills de fundación, las de verificación y los agentes `advisor` y `scout`
vienen en este repo: no hacen falta active-stack ni pstack. Si igual usás
active-stack, ojo: su install/update reescribe el `CLAUDE.md` global y puede
reinstalar sus propios agentes; después de correrlo, volvé a correr
`.\scripts\sync.ps1`.

`config/CLAUDE.md` es el `CLAUDE.md` global: shell, workflow, governance,
gate final y preferencias. Reemplaza al tuyo (el bloque de instalación hace
backup en `CLAUDE.md.bak`).

### AGENTS.md en otros agentes

La fundación deja las instrucciones de cada proyecto en `AGENTS.md`, y el
`CLAUDE.md` del proyecto solo lo importa (`@AGENTS.md`).

- **Gemini CLI** lee `GEMINI.md` por defecto. Para que lea `AGENTS.md` en
  todos los proyectos, agregalo una vez a sus archivos de contexto en
  `$env:USERPROFILE\.gemini\settings.json` (si el archivo ya existe, sumá la
  clave sin pisar el resto):

  ```json
  {
    "context": {
      "fileName": ["AGENTS.md", "GEMINI.md"]
    }
  }
  ```

- **OpenCode** lee `AGENTS.md` sin configurar nada.

## Preferencias personales

Los modelos y presupuestos que pueden cambiar con el tiempo van en el
`CLAUDE.md` / `AGENTS.md`, no dentro de las skills, para poder actualizar las
skills sin perder la configuración. Cada skill documenta sus defaults.

## Licencia

[MIT](LICENSE). Las partes derivadas de terceros conservan su aviso en
[`NOTICE.md`](NOTICE.md).

## Créditos

Este stack se apoya en el trabajo de otros. Gracias a:

- **Theo Browne** — [tstack](https://github.com/t3dotgg/tstack) (MIT).
  `cross-loop`, `file-pr`, `babysit-pr`, `council`, `full-send`,
  `full-stop` y `leaving-pr-comments` son adaptaciones de sus skills
  (`sol-loop` y las homónimas).
  Ver [`NOTICE.md`](NOTICE.md).
- **Matt Pocock** — [skills](https://github.com/mattpocock/skills) (MIT).
  El flujo `grill-with-docs` → `to-spec` → `implement` + `tdd` → `code-review`
  del workflow usa sus skills tal cual; este repo no copia su código.
- **Group-Active-IA** — [discovery-research](https://github.com/Group-Active-IA/discovery-research),
  [kb-creator](https://github.com/Group-Active-IA/kb-creator),
  [roadmap-generator](https://github.com/Group-Active-IA/roadmap-generator) y
  [web-scraper](https://github.com/Group-Active-IA/web-scraper) (Apache-2.0).
  Las skills de fundación homónimas se adaptaron de esos repos para el
  workflow con GitHub Issues (`web-scraper` solo suma la regla de contenido
  externo).
  Ver [`NOTICE.md`](NOTICE.md).
- **Juan Cruz Robledo** — [agent-instruction](https://github.com/JuanCruzRobledo/agent-instruction) (Apache-2.0).
  `agent-instruction` es una adaptación de su skill.
  Ver [`NOTICE.md`](NOTICE.md).
- **Lauren Tan** — [pstack](https://github.com/cursor/plugins/tree/main/pstack) (MIT).
  `create-verification-skill` y `maintain-verification-skill` son adaptaciones
  de sus skills homónimas, y `unslop` es una copia de la suya.
  Ver [`NOTICE.md`](NOTICE.md).
- **Julien Thibeaut (ibelick)** — [skills](https://github.com/ibelick/skills) (MIT).
  `extract-taste` es una adaptación de su skill homónima (el script de medición
  y el lienzo se copian sin cambios).
  Ver [`NOTICE.md`](NOTICE.md).
- **Emil Kowalski** — [skills](https://github.com/emilkowalski/skills) (MIT).
  `learn-taste` es una adaptación de su skill homónima.
  Ver [`NOTICE.md`](NOTICE.md).
- **Anthropic** — [skills](https://github.com/anthropics/skills) (Apache-2.0).
  El núcleo de oficio de `design-studio` (`skills/design/design-studio/references/oficio.md`)
  está destilada de su skill `frontend-design`.
  Ver [`NOTICE.md`](NOTICE.md).
- **Damola Akinleye (Dammyjay93)** — [interface-design](https://github.com/Dammyjay93/interface-design) (MIT).
  Los fundamentos y las cuatro pruebas de calidad (swap, squint, signature y
  token) del núcleo de oficio de `design-studio` vienen de su skill, y la
  referencia de operación (`skills/design/design-studio/references/operacion.md`)
  está destilada de ella.
  Ver [`NOTICE.md`](NOTICE.md).

Si alguna skill de este repo pasa a derivar de otro trabajo, su licencia y
autoría se agregan a `NOTICE.md` y al encabezado de la skill.
