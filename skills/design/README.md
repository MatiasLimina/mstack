# Diseño

Las skills para explorar cómo se ve algo, medir referencias, aprender el gusto
del usuario y pulir la UI ya implementada. Las tres primeras escriben en
`docs/design/` del proyecto donde corren; `ui-polish` edita el código de UI y
de `docs/design/` solo lee `DESIGN.md` y el Diseño aprobado.

| Skill | Para qué | Cuándo |
|---|---|---|
| [`design-studio`](design-studio/SKILL.md) | Tres diseñadores proponen en paralelo, con Gemini Neon de líder y assets compartidos; cada opción pasa el Chequeo anti-slop y la crítica visual con Lentes, elegís entre capturas y la ganadora queda como Diseño aprobado en `docs/design/<slug>/` (con `tokens.css` y ficha de handoff). A pedido, un Estudio profundo de dos rondas. | Desde `grill-with-docs`, cuando hay que decidir cómo se ve algo. |
| [`extract-taste`](extract-taste/SKILL.md) | Mide una referencia visual y deja un lienzo con su gusto en `docs/design/taste/<fuente>/`, o en tu Biblioteca de referencias (`~/.claude/design/taste-library/<fuente>/`) si lo pedís. | Sola, o desde `design-studio` cuando le das referencias. |
| [`learn-taste`](learn-taste/SKILL.md) | Vuelve reglas las correcciones de la sesión y las escribe en `docs/design/DESIGN.md`, o en tu Gusto personal (`~/.claude/design/gusto-personal.md`) si valen para todos tus proyectos. | Al cerrar `design-studio`, o después de corregir diseño a mano. |
| [`ui-polish`](ui-polish/SKILL.md) | Revisa la UI que cambió la rama, mide su fidelidad contra el Diseño aprobado, propone Observaciones P0-P3 y aplica el Pulido de las aprobadas. | Después de `implement` en un ticket de UI. |

## Cómo se conectan

```
extract-taste ──→ lienzo (docs/design/taste/<fuente>/)
                       │
                       ▼
design-studio ──→ Diseño aprobado (docs/design/<slug>/) ──→ /learn-taste ──→ docs/design/DESIGN.md
     │                        │                                                   │
     │                        └── fidelidad ──────────┐                           │
     └── references/oficio.md + movimiento.md ────────┤                           │
                                                      ▼                           ▼
                                   ui-polish (checklist.md + oficio + DESIGN.md + Gusto personal)
```

`docs/design/DESIGN.md` es la fuente de verdad del gusto del usuario: lo
escribe solo `learn-taste`, y `design-studio` y `ui-polish` lo leen. Lo que
pide una regla de ahí le gana a la referencia de oficio y al checklist. El
Diseño aprobado es la referencia de fidelidad: `ui-polish` contrasta el código
contra sus tokens, su ficha de handoff y sus capturas.
Fuera de los repos, en `~/.claude/design/` (ADR-0005, el sync no lo toca),
viven el Gusto personal y la Biblioteca de referencias. La precedencia de las
fuentes de gusto la fija el [núcleo de oficio](design-studio/references/oficio.md#precedencia-de-fuentes).

## Qué hace cada pieza

| Archivo | Qué es | Quién lo lee |
|---|---|---|
| [`design-studio/SKILL.md`](design-studio/SKILL.md) | El flujo del estudio: brief, referencias, assets, diseñadores en paralelo, Chequeo anti-slop, crítica visual con Lentes, elección, Estudio profundo opcional y cierre del Diseño aprobado con handoff. | El agente que corre `/design-studio`. |
| `design-studio/scripts/anti-slop.mjs` | Script del Chequeo anti-slop: renderiza cada opción, guarda capturas y separa problemas técnicos de señales de salida genérica de IA. Sus pruebas viven en `tests/anti-slop/` de la raíz. | `design-studio`, con Node 18+ y un Chrome. |
| [`design-studio/references/oficio.md`](design-studio/references/oficio.md) | El núcleo de oficio, para todo tipo de pantalla y medio: precedencia de fuentes, clichés visuales de la IA, plan en dos pasadas, fundamentos de jerarquía, superficies, tokens y estados, piso WCAG AA, microcopy sin relleno y las cuatro pruebas de calidad. | Los diseñadores y la crítica de `design-studio`, y `ui-polish`. |
| [`design-studio/references/operacion.md`](design-studio/references/operacion.md) | Lo propio de las pantallas de operación (dashboards, paneles, herramientas): exploración del dominio, intención, expresión de datos, ficha de oficio y su lista de evitar. | Neon y los diseñadores, solo en esas pantallas. |
| [`design-studio/references/presentacion.md`](design-studio/references/presentacion.md) | Lo propio de las pantallas de presentación (landings, portfolios, sitios, precios): la página como argumento, ritmo de scroll, composición asimétrica, tipografía display, hero y secciones sin grilla de tarjetas. | Los diseñadores y la crítica, solo en esas pantallas. |
| [`design-studio/references/movimiento.md`](design-studio/references/movimiento.md) | El movimiento de toda interfaz interactiva: cuándo no animar, curvas, duraciones, respuesta al toque, un solo momento firma, interrupción y reducción de movimiento. | Los diseñadores y la crítica, y `ui-polish` cuando el alcance anima. |
| [`design-studio/references/movil.md`](design-studio/references/movil.md) | Lo propio del medio móvil en diseño: pulgar, áreas seguras, patrones nativos de iOS y Android, hojas desde abajo, áreas táctiles, gestos del sistema y tipografía escalable. | Los diseñadores y la crítica, cuando el medio es móvil. |
| [`design-studio/references/lentes.md`](design-studio/references/lentes.md) | El catálogo de las seis lentes (`distill`, `bolder`, `typeset`, `delight`, `clarify`, `harden`): síntomas, cambios, qué no romper y criterio de salida de cada una. | La crítica, que las receta, y los diseñadores, que las aplican. |
| [`extract-taste/SKILL.md`](extract-taste/SKILL.md) | Cómo medir una referencia y armar el lienzo. | El agente que corre `extract-taste`. |
| `extract-taste/measure.mjs` | Script que mide la referencia con un Chromium. | `extract-taste`, con Node 18+. |
| `extract-taste/canvas/` | Plantilla del lienzo (`index.html` y `canvas.js`). | `extract-taste`, que la copia a la carpeta de salida. |
| [`learn-taste/SKILL.md`](learn-taste/SKILL.md) | Cómo proponer reglas con su motivo y escribir solo las aprobadas. | El agente que corre `/learn-taste`. |
| [`ui-polish/SKILL.md`](ui-polish/SKILL.md) | El flujo de Revisión de UI y Pulido, con el Gusto personal y la fidelidad al Diseño aprobado entre sus fuentes, y un único commit al final. | El agente que corre `/ui-polish`. |
| [`ui-polish/checklist.md`](ui-polish/checklist.md) | Criterio técnico comprobable en el código (accesibilidad, performance, estados), por medio: web, móvil y escritorio. | `ui-polish`. |

## Cómo modificarla

- **Editá acá, no en `~/.claude/skills/`.** El sync reemplaza entera cada
  skill instalada; después de editar, corré `.\scripts\sync.ps1`.
- **Para cambiar el criterio visual**, editá un módulo de
  `design-studio/references/`: `oficio.md` (lo transversal; lo usan
  `design-studio` y `ui-polish` a la vez), `operacion.md` o `presentacion.md`
  (según el tipo de pantalla), `movimiento.md` (también la lee `ui-polish`),
  `movil.md` o `lentes.md` (solo `design-studio`). Las cuatro últimas son guías propias del stack, sin bloque
  Origen ni entrada en `NOTICE.md`. Cada tema tiene un único dueño:
  una regla vive en un solo módulo. Para un criterio técnico de código, editá
  `ui-polish/checklist.md`.
- **No edites `extract-taste/measure.mjs` ni `extract-taste/canvas/`**: son
  copias idénticas del origen. Si cambian, actualizá su bloque Origen y
  `NOTICE.md`.
- **Las piezas derivadas** (`references/oficio.md`, `references/operacion.md`,
  `checklist.md`, `extract-taste`, `learn-taste`, `ui-polish`) tienen un bloque
  `<!-- Origen: ... -->` y una entrada en [`NOTICE.md`](../../NOTICE.md).
  Si cambiás qué se tomó del origen, actualizá el renglón "Cambios" del bloque.
- **Enlaces.** Entre skills de esta carpeta usá links relativos
  (`../design-studio/references/oficio.md`): funcionan igual en el repo y en la
  instalación plana. Hacia otra categoría, como `council`, nombrá la ruta
  instalada (`~/.claude/skills/council/fuentes.md`) en vez de un link
  ([ADR-0004](../../docs/adr/0004-skills-por-categoria-en-repo-e-instalacion-plana.md)).
- **Un archivo nuevo** va dentro de la carpeta de su skill, nunca suelto en
  `design/`: lo suelto no se instala.
- **Antes del PR**, corré los chequeos de `verify-mstack`: `check-static.sh`
  verifica que existan los `.md` que enlazan `design-studio` (sus seis
  references y `extract-taste`) y `ui-polish` (oficio y movimiento).

Este archivo es solo para navegar el repo: el sync no lo instala.
