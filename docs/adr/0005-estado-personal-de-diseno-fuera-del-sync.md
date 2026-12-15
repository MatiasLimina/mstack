# Estado personal de diseño fuera del sync

El gusto personal global (`gusto-personal.md`) y la biblioteca personal de referencias (`taste-library/<fuente>/`) viven en `~/.claude/design/`, fuera del repositorio `mstack` y fuera de `~/.claude/skills/`. `scripts/sync.ps1` nunca toca esa carpeta porque cada skill sincronizada se reemplaza entera en cada ejecución, `MatiasLimina/mstack` es un repositorio público y ADR-0004 prohíbe archivos o subcarpetas de runtime sueltos bajo `skills/<categoría>/`. Así, `/learn-taste`, `/extract-taste`, `/design-studio` y `/ui-polish` pueden leer y escribir ese estado desde cualquier proyecto por ruta fija sin depender de la ubicación del clon de `mstack` ni arriesgar pérdida de datos en el próximo sync.

## Considered Options

- **Guardar `gusto-personal.md` y `taste-library/` dentro de `skills/design/` o de una skill:** choca con ADR-0004 si quedan sueltos en `skills/design/`, y si viven dentro de una skill (`design-studio/` o `learn-taste/`), `sync.ps1` pisa y borra las reglas o lienzos escritos desde otros proyectos en la siguiente sincronización.
- **Versionarlos en una carpeta propia en la raíz del repo (`design/`):** expone preferencias y referencias personales en un repositorio público, obliga a que `sync.ps1` gestione merge o sincronización no destructiva (subiendo el riesgo a `governance:high`) y requiere que los agentes conozcan la ruta local del clon de `mstack` cuando trabajan en otros proyectos.

## Consequences

- `scripts/sync.ps1` no cambia: sigue siendo copia destructiva solo de `skills/<categoría>/<skill>/` y archivos globales administrados, y la Spec 2 se mantiene en `governance:medium`.
- Las reglas globales se rigen por la precedencia `brief explícito` > `docs/design/DESIGN.md` (proyecto) > `~/.claude/design/gusto-personal.md` (global) > lienzos de referencia > módulos de oficio.
- En `~/.claude/design/taste-library/<fuente>/` (fuera de git) se puede conservar `source.<ext>` junto a su `.gitignore` para comparar visualmente, mientras `design-studio` sigue excluyendo `source.*` al copiar un lienzo ganador dentro de un repositorio en `docs/design/<slug>/taste/`.
- El respaldo o migración de `~/.claude/design/` entre máquinas queda a cargo del usuario, fuera del flujo de `git push` de `mstack`.
