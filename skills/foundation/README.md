# Fundación

La cadena que arranca un proyecto grande y vacío, antes del primer
`grill-with-docs`. No hay orquestador: cada skill lee lo que dejó la anterior
y termina diciendo el próximo comando.

| Paso | Skill | Deja |
|---|---|---|
| 1 (opcional) | [`discovery-research`](discovery-research/SKILL.md) | `discovery/`. Usa `web-scraper` para cada competidor. |
| — | [`web-scraper`](web-scraper/SKILL.md) | Una nota con esquema fijo por URL de competidor. |
| 2 | [`kb-creator`](kb-creator/SKILL.md) | `knowledge-base/`, `GLOSSARY.md` y `docs/adr/`. |
| 3 | [`roadmap-generator`](roadmap-generator/SKILL.md) | El issue de roadmap en GitHub. |
| 4 y 6 | [`agent-instruction`](agent-instruction/SKILL.md) | `AGENTS.md` y un `CLAUDE.md` que lo importa. |

El paso 5 es `/mattpocock-skills:setup-matt-pocock-skills`, que no vive en
este repo. Todas derivan de repos de terceros: si cambiás una, mantené su
bloque `<!-- Origen: ... -->` y su entrada en [`NOTICE.md`](../../NOTICE.md).
Un cambio acá se prueba con la corrida de punta a punta de `verify-mstack`,
no solo con los chequeos estáticos.

Este archivo es solo para navegar el repo: el sync no lo instala.
