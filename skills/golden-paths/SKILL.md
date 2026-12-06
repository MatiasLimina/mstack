---
name: golden-paths
description: Audita un repo existente para identificar y registrar sus golden paths (flujos críticos) en docs/golden-paths/registry.json y genera un plan de blindaje en 5 bloques en docs/golden-paths/audit.md listo para /mattpocock-skills:to-spec. Solo lectura del código de la app; soporta modo Inicial y Actualización.
disable-model-invocation: true
---

# golden-paths

Audita los **golden paths** de un repositorio existente (flujos críticos que no pueden romperse en producción) y arma un plan incremental para blindarlos con verificación mecánica y guardrails anti-bypass.

Esta skill es agnóstica de sesión (corre en Claude Code o T3 Code sin exigir un modelo fijo). El código de la app, `AGENTS.md`, `docs/adr/`, `verify-<proyecto>` y las configuraciones de lint/CI quedan intactos: esta sesión escribe **únicamente** `docs/golden-paths/registry.json` y `docs/golden-paths/audit.md`, y todo arreglo o guardrail entra después por `/mattpocock-skills:to-spec`.

## 1. Modo, stack y tooling

1. **Modo.** Comprobá si existe `docs/golden-paths/registry.json`:
   - No existe → modo **Inicial** (relevamiento completo del repo).
   - Existe → modo **Actualización** (leé el registro actual y las fechas/paths ya cubiertos).
2. **Stack y tooling.** Detectá lenguaje, framework, base de datos, linters, herramientas AST (`oxlint`, `eslint`, `ruff`, `ast-grep`, `semgrep`, etc.), test runners y CI leyendo manifests (`package.json`, `pyproject.toml`, `go.mod`, `Cargo.toml`, workflows de CI) y documentación del repo (`AGENTS.md`, `README.md`, `knowledge-base/`, `docs/adr/`). Si la documentación contradice al código, manda el código y anotá la contradicción para el bloque 5 de `audit.md`.

Criterio de cierre: modo definido (`Inicial` o `Actualización`), stack y herramientas de lint/AST/test/CI listados, y registro previo leído si aplica.

## 2. Candidatos a golden paths

Relevá los puntos de entrada del sistema (rutas HTTP/RPC, jobs, webhooks, CLI, pantallas principales) para proponer los **golden paths** candidatos:

- En modo **Inicial**: identificá los flujos críticos de negocio (signup/auth, onboarding, core loop, billing/pagos, webhooks o pipelines críticos).
- En modo **Actualización**: verificá primero los paths ya registrados (archivos dueños movidos o borrados, tests ausentes o guardrails degradados) y buscá flujos críticos nuevos sin registrar.

Para cada candidato asigná:
- **`governance`**: `CRITICAL` por defecto en auth, billing, seguridad o mutación de datos críticos; `HIGH` en core loop no destructivo.
- **Nivel de verificación** (criterio pragmático por capas):
  - `standard`: drift lock + E2E sobre DB con seed + fuzzing de fronteras + invariantes/property-based en el lenguaje del stack.
  - `formal`: todo lo anterior más TLA+/TLC (con config roto a propósito que debe fallar) y trace checking contra escrituras reales en DB — reservado **solo** para paths con máquinas de estado complejas, dinero o concurrencia.

Si hay más de 6–8 candidatos en una corrida Inicial, proponé priorizar los **5–6 más críticos** ahora y dejar el resto para una corrida de Actualización.

Criterio de cierre: lista candidata completa con `governance`, nivel de verificación y motivo por cada path (y delta de drift si es Actualización).

## 3. Parada

Mostrale al usuario en un solo mensaje: modo, stack y tooling detectado, y la tabla de golden paths candidatos (nombre, `governance`, nivel de verificación y, si aplica, la propuesta de priorizar 5–6). Esperá su OK o ajustes antes de lanzar subagentes.

Es la única parada de la skill. Si el usuario agrega, quita o reclasifica paths, ajustá la lista y seguí.

Criterio de cierre: lista final de golden paths, `governance` y nivel de verificación confirmados por el usuario.

## 4. Auditoría en paralelo

Lanzá un subagente de solo lectura en paralelo por cada golden path confirmado (usando la herramienta nativa de subagentes de tu sesión). Cada brief incluye el stack, el nombre del path, su `governance`, su nivel de verificación y el formato de salida de [formato.md](formato.md) para el relevamiento por path.

Cada subagente inspecciona el código real y devuelve con evidencia (`archivo:línea`):
1. **Punto de entrada** exacto.
2. **Estado mutado** (tablas/colecciones, sesiones, colas, efectos externos).
3. **Archivos dueños** exactos (todos los módulos que el flujo atraviesa y posee).
4. **Duplicaciones ("one core truth")**: caminos paralelos, helpers repetidos o fuentes de verdad duplicadas que tocan el mismo concepto.
5. **Tests actuales**: unitarios, integración y E2E existentes para ese path (o "sin cobertura").
6. **Fronteras de entrada para fuzzing**: inputs de usuario, prompts, queries, webhooks o payloads donde validar rechazo de entradas inválidas y paso de entradas válidas.
7. En modo **Actualización**: archivos dueños movidos/borrados respecto al registro previo y degradación de guardrails (comentarios `disable`, `.skip`/`.only` o reglas desactivadas).

Criterio de cierre: todos los subagentes entregaron su relevamiento con evidencia `archivo:línea` en cada punto.

## 5. Síntesis y escritura de artefactos

Consolidá los resultados de los subagentes y escribí **únicamente** estos dos archivos usando el schema y la plantilla de [formato.md](formato.md):

1. `docs/golden-paths/registry.json` — registro vivo en JSON válido, con versión de schema y los datos confirmados de cada golden path (en modo Actualización, conservá los paths no re-auditados y aplicá los cambios verificados).
2. `docs/golden-paths/audit.md` — diagnóstico y plan de blindaje (en modo Actualización, encabezado con el delta respecto al registro anterior) organizado siempre en los **5 bloques en orden**:
   1. **One core truth**: duplicados y fuentes de verdad paralelas a unificar antes de blindar.
   2. **Leyes y guardrails anti-bypass**: los 4 ADRs base a crear en `docs/adr/` (un camino canónico, un dueño por concepto, los golden paths solo cambian con sus pruebas en verde, el linter es ineludible) y las reglas concretas para el linter/AST y CI del stack (bloqueo de comentarios `disable`, `.skip`/`.only`, flags de bypass como `--no-verify` y edición de configs/archivos de guardrails, con mensajes de error que nombran el fix).
   3. **Drift lock y tests selectivos**: mapa en CI que consume `docs/golden-paths/registry.json` para bloquear cambios en archivos dueños sin validar/actualizar sus pruebas/spec, 1 E2E sobre DB con seed por path, ejecución rápida en PRs que no tocan ningún golden path y corrida completa cuando se toca el core.
   4. **Fuzzing de fronteras y verificación formal**: fuzzing en las fronteras relevadas (probando que lo inválido falla y lo válido sigue pasando) + invariantes/property-based en todos los paths, y TLA+/TLC + config roto + trace checking en DB solo en los paths marcados como `formal`.
   5. **Limpieza de `AGENTS.md` y `verify-<proyecto>`**: reglas verificables por máquina a mover fuera de prosa hacia lint/CI, enlaces a `docs/golden-paths/registry.json` y `docs/adr/` respetando el bloque administrado de `agent-instruction`, y actualizaciones sugeridas para `verify-<proyecto>`.

Verificá antes de cerrar que `docs/golden-paths/registry.json` parsea como JSON válido y que ningún otro archivo del repo fue modificado.

Criterio de cierre: ambos archivos escritos conforme a [formato.md](formato.md), JSON válido, y el resto del working tree sin cambios de esta skill.

## 6. Cierre

Resumí al usuario: modo corrido, cantidad de golden paths registrados (y cuántos en nivel `formal`), las brechas más críticas detectadas y las rutas `docs/golden-paths/registry.json` y `docs/golden-paths/audit.md`. Cerrá con el próximo comando, tal cual:

```
/mattpocock-skills:to-spec
```

Criterio de cierre: el usuario recibió el resumen y el comando exacto.
