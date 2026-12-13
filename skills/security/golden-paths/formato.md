# Formato de `golden-paths`

Referencia de `golden-paths`: define el relevamiento por path (paso 4), el schema de `docs/golden-paths/registry.json` y la plantilla de `docs/golden-paths/audit.md` (paso 5).

## Relevamiento por path (salida de cada subagente)

```markdown
### <id>: <nombre del path>

- **Governance**: CRITICAL | HIGH
- **Verificación**: standard | formal
- **Punto de entrada**: `<archivo:línea>` — <ruta, comando o handler>
- **Estado mutado**: <tablas, sesiones, colas, efectos externos>
- **Archivos dueños**:
  - `<ruta/al/archivo>`
- **Infra compartida**: `<ruta/al/archivo>` (cliente de DB, middleware de auth u otros módulos compartidos que atraviesa el path, o "Ninguna")
- **Duplicados (one core truth)**: <`archivo:línea` + qué duplica, o "Ninguno">
- **Tests y specs actuales**:
  - Unitarios/integración: `<ruta>` (o "Ninguno")
  - E2E: `<ruta>` (o "Ninguno")
  - Fuzz: `<ruta>` (o "Ninguno")
  - Spec formal: `<ruta>` (o "Ninguno")
- **Fronteras de entrada (fuzzing)**: <`archivo:línea` + tipo de entrada: prompt, query, payload, webhook>
- **Drift / degradación** *(solo modo Actualización)*: <archivos movidos/borrados, `disable`/`.skip` detectados, o "Ninguno">
```

## Schema de `docs/golden-paths/registry.json`

Fuente viva consumible por humanos, agentes (`AGENTS.md`) y scripts de CI (drift lock y tests selectivos):

```json
{
  "schemaVersion": 1,
  "updatedAt": "YYYY-MM-DD",
  "coreFiles": [
    "src/core/db.ts"
  ],
  "paths": [
    {
      "id": "billing-checkout",
      "name": "Billing checkout",
      "governance": "CRITICAL",
      "verification": "formal",
      "entryPoint": "src/api/billing/checkout.ts#POST /checkout",
      "mutates": [
        "db:subscriptions",
        "db:invoices",
        "external:stripe"
      ],
      "ownerFiles": [
        "src/api/billing/checkout.ts",
        "src/domain/billing/subscription.ts"
      ],
      "tests": {
        "e2e": [],
        "unit": [
          "src/domain/billing/subscription.test.ts"
        ],
        "fuzz": [],
        "formalSpec": null
      },
      "coverageStatus": "partial"
    }
  ]
}
```

Reglas de campos:
- `schemaVersion`: entero (`1`).
- `coreFiles`: unión de archivos que aparecen en `ownerFiles` de 2 o más paths más la infra compartida reportada por los subagentes; su cambio dispara la corrida completa de golden paths en CI.
- `entryPoint`: archivo más símbolo o ruta (`archivo#símbolo` o `archivo#MÉTODO /ruta`), sin número de línea para evitar drift falso al editar código arriba (los números de línea van en la evidencia de `audit.md`).
- `governance`: `"CRITICAL"` o `"HIGH"`.
- `verification`: `"standard"` o `"formal"`.
- `tests.formalSpec`: ruta a la spec formal (p. ej. archivo `.tla`) si existe, o `null`.
- `coverageStatus`: `"missing"` (sin E2E ni pruebas del flujo), `"partial"` (cobertura incompleta o sin guardrails/fuzzing) o `"locked"` (E2E, fuzzing, drift lock y verificación del nivel cubiertos).

## Plantilla de `docs/golden-paths/audit.md`

```markdown
# Auditoría de golden paths

- **Modo**: Inicial | Actualización
- **Fecha**: YYYY-MM-DD
- **Stack**: <lenguaje, framework, DB>
- **Tooling detectado**: <linter, AST, test runner, CI>
- **Paths auditados**: <cantidad> (`CRITICAL`: <n>, `HIGH`: <n>; verificación `formal`: <n>)

<!-- Solo en modo Actualización -->
## Delta respecto al registro anterior

- **Archivos dueños movidos o borrados**: <lista o "Ninguno">
- **Flujos críticos nuevos**: <lista o "Ninguno">
- **Guardrails degradados**: <`archivo:línea` con `disable`/`.skip`/bypass o "Ninguno">

## 1. One core truth

- **<path-id>** — `<archivo:línea>` duplica `<archivo:línea>`: <qué unificar y qué borrar>.

*(Si no se detectaron duplicados: "Sin duplicaciones detectadas en los paths auditados.")*

## 2. Leyes y guardrails anti-bypass

### ADRs base a crear en `docs/adr/`
- Un camino canónico por golden path.
- Un dueño por concepto (one core truth).
- Los golden paths solo cambian con sus pruebas y verificaciones en verde.
- El linter y los guardrails de CI son ineludibles.

### Reglas de lint/AST y CI para este stack
- <herramienta del stack>: <regla concreta + mensaje de error con el fix>.
- Anti-bypass en CI: fallar ante comentarios `disable`, tests `.skip`/`.only`, flags de bypass (`--no-verify`), edición de configs del linter o de los archivos de guardrails sin aprobación protegida.

## 3. Drift lock y tests selectivos

- **Drift lock en CI**: script que lee `docs/golden-paths/registry.json` y bloquea cambios en `ownerFiles` sin actualizar/validar sus tests o spec asociada.
- **Tests selectivos**: PRs fuera de `ownerFiles` y `coreFiles` corren el set rápido; cambios en `ownerFiles` corren los tests del path afectado; cambios en `coreFiles` corren todos los golden paths.
- **E2E faltantes (1 por path sobre DB con seed)**:
  - **<path-id>**: <escenario E2E concreto a crear>.

## 4. Fuzzing de fronteras y verificación formal

### Fuzzing de fronteras (todos los paths)
- **<path-id>** — `<archivo:línea>` (<tipo de entrada>): <casos inválidos que deben fallar y válidos que deben pasar>.

### Invariantes / property-based (todos los paths)
- **<path-id>**: <invariantes clave a probar en el lenguaje del stack>.

### Verificación formal (`formal` — TLA+/TLC + trace checking)
- **<path-id>**: <máquina de estados e invariantes a modelar, config roto a propósito que debe fallar y escrituras en DB a validar con trace checking>.

*(Si ningún path requiere nivel `formal`: "Ningún path auditado requiere TLA+/TLC en esta corrida.")*

## 5. Limpieza de `AGENTS.md` y `verify-<proyecto>`

- **Reglas a mover de prosa a código**: <regla en `AGENTS.md` → chequeo en lint/CI que la reemplaza>.
- **Enlaces a sumar en `AGENTS.md`** *(respetando el bloque administrado de `agent-instruction`)*: puntero a `docs/golden-paths/registry.json`, `docs/adr/` y comandos de verificación.
- **Contradicciones doc vs. código**: <lista o "Ninguna">.
- **Actualizaciones sugeridas en `verify-<proyecto>`**: <chequeos a incorporar o "Ninguna">.
```
