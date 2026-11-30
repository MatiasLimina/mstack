---
name: security-council
description: Audita la seguridad de un sistema completo (o de un área), o consulta qué medidas tomar para un tema puntual, con dos auditores de proveedores distintos (Opus y Gemini Carbon) y deja un reporte priorizado en docs/security/. Revisa el sistema, no un diff (para un diff usá council o security-review). Corre solo en una sesión Gemini Neon.
disable-model-invocation: true
---

# security-council

Dos **auditores** de proveedores distintos leen el mismo código por su cuenta,
esta sesión cruza sus **hallazgos** y escribe un **reporte de seguridad**.
Seguridad es un dominio CRITICAL: esta sesión escribe solo en
`docs/security/<slug>.md` y en el `.gitignore` (paso 8). El código de la app
queda intacto: los arreglos entran después por el flujo normal.

No reemplaza a `council` (revisa un diff en el gate CRITICAL) ni a
`security-review` (cambios, no sistemas).

## Auditores

| Rol | Proveedor / modelo | Razonamiento |
|---|---|---|
| Auditor opus | `claudeAgent` / `claude-opus-5-5` | effort `high` |
| Auditor carbon | `antigravity` / `gemini-4-carbon` | `thought_level: high` |

- Un auditor se cambia con una línea en "Overrides de skills" del `CLAUDE.md`
  global, una por rol: `security-council — auditor opus: <proveedor>/<modelo>`
  o `security-council — auditor carbon: <proveedor>/<modelo>`. Los roles sin
  línea usan la tabla.
- Gemini va siempre por `antigravity`, nunca por `opencode`.
- El orquestador es esta sesión: un delegado no puede lanzar otros delegados
  ni conversar con el usuario. No tiene override.

## 0. Arranque

Dos chequeos, en este orden. Si uno falla, frená y reportá el motivo.

1. **Sesión en Gemini Neon.** Si corrés en otro modelo, no sigas: decile al
   usuario que cambie el modelo de la sesión a Gemini Neon en T3 Code (selector
   de modelo del hilo) y que vuelva a invocar `/security-council`.
2. **`orchestrator_capabilities` disponible.** Llamala y resolvé los dos
   auditores. Sin ella (fuera de T3 Code) no corras una versión degradada:
   reportá el bloqueo.

Si falta un auditor, decile al usuario cuál y preguntale si sigue con uno solo
o aborta. El reemplazo lo elige el usuario, nunca vos.

## 1. Modo

Inferí del pedido el **modo**:

| Modo | Pedido típico | Los hallazgos son |
|---|---|---|
| Auditoría | "auditá el backend", "revisá la seguridad del sistema" | vulnerabilidades que ya existen |
| Consulta | "cómo protejo los webhooks de Stripe que voy a agregar" | medidas por tomar, exista o no el código |

Si el pedido admite los dos, preguntale al usuario cuál es antes de seguir.
El alcance es el sistema entero o el área que nombra el pedido.

## 2. Stack

Detectalo por los manifests (`package.json`, `pyproject.toml`, `go.mod`,
`Cargo.toml`, `Dockerfile`, IaC, CI) y por la documentación del proyecto
(`AGENTS.md`, `README`, `knowledge-base/`). Si se contradicen, manda el código
y la contradicción es un hallazgo de severidad baja.

## 3. Mapa

Lanzá el agente `scout` para armar el **mapa de superficie de ataque**: rutas
y líneas agrupadas por categoría (entradas y rutas, autenticación y
autorización, manejo de secretos, configuración de seguridad, dependencias),
sin conclusiones ni juicios. Pasale el alcance y el stack.

En una Consulta el mapa corre solo si la consulta toca código existente.
Criterio de cierre: cada categoría tiene sus rutas o dice "sin entradas".

## 4. Escáneres

Buscá en el PATH los escáneres deterministas conocidos (de secretos, de
dependencias, de patrones de código: por ejemplo `gitleaks`, `trufflehog`,
`osv-scanner`, `npm audit`, `pip-audit`, `semgrep`, `trivy`, según el stack) y
corré los instalados. Su salida es evidencia para los auditores. Los
faltantes que habrían aplicado quedan anotados para la sección de
recomendaciones del reporte; instalar es decisión del usuario, fuera de esta
skill.

## 5. Parada

Mostrale al usuario, en un solo mensaje: modo, stack, alcance (cantidad de
archivos del mapa), resumen de los escáneres y qué auditores corren. Esperá su
OK. Es la única parada antes de los auditores. Si cambia el alcance, ajustá y
seguí sin volver a parar.

Si el mapa supera unos 60 archivos, proponé partir la Auditoría en **áreas** y
correr una por vez, cada una con su corrida completa (pasos 6 a 8) y su
reporte, para que los auditores no lean en diagonal.

## 6. Auditores en paralelo

Lanzá los dos con `delegate_task` en paralelo, con el mismo brief y el mismo
alcance (nunca se reparten el repo: el consenso solo significa algo si los dos
leyeron lo mismo). El brief contiene:

- El pedido, el modo, el stack y el alcance.
- El mapa (rutas, no archivos pegados) y la salida de los escáneres.
- El formato de hallazgo de [formato.md](formato.md).
- La regla: repo de solo lectura. Leen el código por su cuenta y no se
  limitan al mapa.

No esperes sin hacer nada: con el primer resultado, empezá a verificar sus
hallazgos (paso 7) mientras el otro auditor sigue. Si un auditor falla o no
responde, reportalo y que el usuario decida si seguís con uno solo o abortás.

## 7. Síntesis

Con los hallazgos de ambos:

1. Emparejá los que describen el mismo problema y marcá cada hallazgo como
   **consenso**, **solo Opus** o **solo Carbon**.
2. Verificá contra el código cada hallazgo de un solo auditor. Si lo refutás,
   va a **Descartados** con el motivo; si lo confirmás, queda con su origen.
3. Si la severidad está en disputa, gana la más alta y se anotan las dos.
4. Si un hallazgo crítico o alto sigue en disputa (uno lo niega o los dos
   difieren en lo esencial), hacé una ronda cruzada solo sobre ese hallazgo:
   cada auditor recibe el argumento del otro y responde. Las demás
   discrepancias no la necesitan.
5. Ordená por severidad y, en una Consulta, dentro de cada nivel de menor a
   mayor esfuerzo.

Criterio de cierre: todo hallazgo reportado tiene origen, evidencia
`archivo:línea` y medida, y no queda ninguno sin verificar o sin destino
(hallazgo o Descartado).

## 8. Reporte

Escribí el **reporte de seguridad** en `docs/security/<slug>.md` (`<slug>`: el
pedido en kebab-case corto) con el formato de [formato.md](formato.md). En una
corrida por áreas, un archivo por área.

Visibilidad del repo (ADR-0002): `gh repo view --json isPrivate`. Si es
público, agregá `docs/security/` al `.gitignore` (si no está) y avisale al
usuario que el reporte queda solo en esta máquina. Si es privado o no hay
remote, el reporte se versiona como cualquier documento.

## 9. Cierre

Resumí al usuario los hallazgos críticos y altos, la ruta del reporte y qué
auditores participaron. Terminá con el próximo comando, tal cual:

```
/mattpocock-skills:to-spec
```
