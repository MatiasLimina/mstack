---
name: cross-loop
description: Revisa un cambio en loop con un revisor de otro proveedor que el del hilo (hilo Claude → Gemini: Neon en cambios normales, Carbon en los CRITICAL; cualquier otro hilo → Opus) hasta que los dos agentes estén de acuerdo. Usala cuando el usuario diga "cross loop", o cuando full-send / full-stop pidan el paso de feedback.
---

<!-- Origen: tstack/skills/sol-loop (MIT, Theo Browne). Ver NOTICE.md.
     Cambios: el revisor es de otro proveedor que el del hilo, en vez de GPT Sol
     (hilo Claude → Gemini vía antigravity, Carbon en los CRITICAL; otro hilo → Opus
     vía claudeAgent); un solo revisor por caso, sin fallback. -->

# cross-loop

Workflow para hacer un cambio más correcto antes (o a veces después) de abrir
el PR: un revisor de otro proveedor que el del hilo lo revisa en loop.

Hacé los cambios mínimos para conformar al revisor. Cuidado con el scope creep
y no tengas miedo de discutirle.

## Revisor

El revisor sale del proveedor del hilo (el modelo en que corrés vos) y de si
el cambio es arriesgado (ver Presupuesto). Lo decidís una sola vez, en el
paso 1, y no cambia a mitad del loop.

| Proveedor del hilo | Cambio normal (MEDIUM / HIGH) | Arriesgado (CRITICAL) |
|---|---|---|
| Claude (cualquier modelo: Opus, Sonnet, Haiku, Fable) | `antigravity` / `gemini-4-neon`, `thought_level` `medium` en MEDIUM y `high` en HIGH | `antigravity` / `gemini-4-carbon`, `thought_level: high` |
| Cualquier otro (Gemini, GPT, OpenCode…) | `claudeAgent` / `claude-opus-5-5`, effort `medium` en MEDIUM y `high` en HIGH | `claudeAgent` / `claude-opus-5-5`, effort `high` |

Reglas:

- Un solo modelo por caso, sin fallback. Si el revisor elegido no está
  disponible, da error o no responde, reportá el bloqueo. No lo sustituyas por
  otro modelo.
- Gemini va siempre por `antigravity` (cuota del plan), nunca por `opencode`.

### Override

La línea "Revisor de `cross-loop`" de "Preferencias mstack" en el `CLAUDE.md`
global puede pisar la tabla de arriba. Si dice "ninguno" o no está, rige el
default. Si tiene una tabla `Hilo (proveedor) | Revisor normal | Revisor CRITICAL`:

- Aplicá solo la fila del proveedor del hilo, con el mismo nombre de familia
  que va en la línea de detección (Claude, Gemini, GPT…). Sin fila, rige el
  default.
- Revisor CRITICAL si el cambio es arriesgado (ver Presupuesto), Revisor
  normal si no. Cada celda es `<proveedor T3>/<modelo>`; un `—` deja el
  default en esa columna, y la línea de detección dice `(default)`.
- Conservá el effort del nivel: `medium` en MEDIUM, `high` en HIGH y en
  arriesgado, en la opción que ofrezca ese proveedor T3 (`thought_level` en
  `antigravity`, effort en `claudeAgent`).
- La familia del modelo decide el proveedor del revisor (`claude-*` → Claude,
  `gemini-*` → Gemini), sea cual sea la ruta T3. Si coincide con el del hilo,
  respetalo igual y marcalo en la línea de detección (paso 1).

## Presupuesto

- Default: 3 rondas en total. La ronda 1 es completa. Las siguientes revisan
  solo el código cambiado y los hallazgos abiertos.
- El nivel es el más alto de governance del cambio: el label
  `governance:<nivel>` del ticket (o de los tickets de la spec). Sin label
  cuenta como HIGH. Sin ticket, usá la tabla de governance del `CLAUDE.md`.
- HIGH: revisor de cambio normal con `thought_level` / effort `high` y tope
  de 5 rondas, mientras siga abierto un blocker o should con evidencia.
- Arriesgado: el cambio es CRITICAL, o el usuario lo pide (por ejemplo
  "revisalo como CRITICAL"). Ahí usás el revisor de la columna Arriesgado y el
  tope pasa a 5 rondas, con la misma condición. Decidí si es arriesgado en el
  paso 1 y anotalo en el brief. No lo cambies a mitad del loop.
- Cortá antes si una ronda devuelve solo nits. Los nits rechazados y los
  arreglos de solo comentarios, docs o formato no abren una ronda nueva.

Siempre:

- Un solo revisor. El revisor no puede iniciar subagentes ni otros revisores.
- Llevá un ledger: id, severidad, resultado, uso si se informa. Nunca lo
  inventes.

## 1. Alcance

Detectá el hilo: el modelo en que corrés y su proveedor, según lo que te dice
tu propio contexto (el prompt de sistema suele nombrar el modelo). Si no podés
determinarlo, frená y preguntale al usuario en qué modelo corre el hilo. No
adivines el revisor.

Corré `git status --short`. No hagas stash, no descartes ni incluyas cambios
ajenos. Limitá la revisión a los paths del cambio si se separan limpio. Si no,
frená y preguntá.

Encontrá la base después de `git fetch origin`:

- PR: `gh pr view <n> --json baseRefName,headRefOid`. Hacé checkout de la rama
  solo si está limpia. Confirmá que `HEAD` es el head del PR, o que está
  adelante solo por este cambio. Base: `git merge-base HEAD origin/<baseRefName>`.
- Local: `git merge-base HEAD origin/<rama-default>`. Sin remoto: una base que
  nombre el usuario, o `HEAD` solo para cambios sin commitear.

El cambio es de la base al working tree en esos paths, con los archivos sin
trackear. Usá un mismo comando de diff en todas las rondas. Escribí la
intención y lo que queda fuera de alcance en 1-2 oraciones. Decidí si el
cambio es arriesgado (ver Presupuesto) y, con eso y el proveedor del hilo,
elegí el revisor de la tabla, o del override si hay una celda para este caso.
Escribí la línea de detección:

`Hilo: <modelo> (<proveedor>) → revisor: <modelo> (<default | override>)`

Con un revisor del mismo proveedor que el hilo, agregá ` ⚠ mismo proveedor`
al final. Por ejemplo: `Hilo: claude-opus-5-5 (Claude) → revisor: gemini-4-neon (default)`
o `Hilo: gemini-4-neon (Gemini) → revisor: gemini-4-carbon (override) ⚠ mismo proveedor`.
Esa misma línea va en el brief y en el reporte, y sus modelos en la línea del
PR (paso 5).

Corré los checks que cubren el cambio. No mandes código que este cambio
rompe. Anotá en el brief los checks que faltan o que ya fallaban antes.

## 2. Lanzar el revisor

En T3 Code, llamá a `orchestrator_capabilities` una vez y confirmá que el
proveedor y el modelo del revisor elegido existen. Si no, reportá el bloqueo.
Usá `delegate_task` en cada ronda, tanto para Gemini como para Opus
(`role: "review"`, `mode: "async"`, con el `thought_level` o el effort de la
tabla en `target.options`). Guardá el `taskId`. Un `clientRequestId`
nuevo por ronda. `childThreadId` es almacenamiento, no el destino siguiente.
No uses `t3_thread_send`, `create_threads` ni `t3_thread_launch` para revisar.

Fuera de T3 Code no hay ruta al revisor: reportá el bloqueo y sugerí el agente
`advisor` como alternativa. No lo corras sin que el usuario acepte.

No edites archivos del alcance mientras el revisor trabaja. Esperá el aviso.
No hagas polling ni lances un segundo revisor. Timeout, error o falta de
respuesta no es aprobación: cancelá, verificá que paró y reportá el bloqueo
con el ledger. No cambies de revisor.

Brief de la ronda 1 (los hijos de T3 no tienen historial):

```
Review only. Do not edit, commit, push, comment on PRs, or start subagents.
Repo: <abs path> Base: <sha> Intent: <intent> Out of scope: <scope> Checks: <results>
Risk: <normal | risky: reason>
Reviewer: <línea de detección>
See: git diff <base> [-- <paths>]; git status --short (read untracked).
Read surrounding code. Find bugs, broken callers, mismatch with intent.
Skip style unless it hides a bug. Hold to the smallest change. Flag code,
tests, or guards the intent does not need. Other paths, rare cases, small
perf, extra compat: nits.
blocker = intended case wrong. should = real bug callers will hit, in intent. nit = rest.
Reply:
VERDICT: APPROVE or CHANGES
S1 [blocker|should|nit] <file>:<line> <claim>. Fix: <suggestion> (stable ids)
```

## 3. Responder los hallazgos

Verificá vos cada hallazgo y su severidad. Otro path, un caso raro o un costo
chico es un nit, venga con la etiqueta que venga.

- De acuerdo: el arreglo más chico. Preferí borrar o acotar antes que agregar
  un lock, cache, helper u opción. Arreglá el caso que pasó. Agregá un test
  enfocado que falle sin el arreglo, si la intención lo necesita.
- En desacuerdo: decí por qué, con evidencia (archivo:línea, test, output).
- Fuera de alcance o nit: rechazalo en una línea. Listalo como pendiente.

Actualizá el ledger. Volvé a correr los checks y `git diff --shortstat <base>`.
Si la revisión agrandó el diff, recortá primero. No aceptes cosas solo para
terminar el loop.

## 4. Ronda siguiente

Arrancá una solo si queda presupuesto y hay un blocker o should abierto, cambió
código de comportamiento, o la aprobación no cubre el diff de comportamiento
actual. Usá un `delegate_task` nuevo. Mandá el brief de la ronda 1, el ledger
(`fixed:` / `disagree:` / `declined:` + evidencia), el mismo diff base y el
cambio desde la ronda anterior. Pedile al revisor: solo ids abiertos y código
cambiado. Que marque cada id viejo como `resolved` o `still open: <motivo>`.

## 5. Cortar y entregar

De acuerdo: `APPROVE` sobre el diff de comportamiento actual, sin blocker ni
should abiertos, y sin dudas propias. Trabado: un ítem sigue en disputa después
de dos respuestas, o se acabó el presupuesto. Mostrá las dos posturas en 2-3
líneas cada una. Decide el usuario. Terminar el presupuesto no es aprobación.

No pushees durante el loop. Pusheá después del acuerdo solo si el usuario pidió
pushear, entregar o actualizar el PR. Si pusheás a un PR, agregá arriba de la
línea de modelo:

`Reviewed with cross-loop: <N> rounds, thread <modelo del hilo>, reviewer <modelo del revisor>. Verdict: approved`

Reporte: la línea de detección, si el cambio fue arriesgado y por qué, rondas, qué
cambió por la revisión, tamaño del diff antes/después, hallazgos arreglados y rechazados con motivo, uso si se informa
(si no, decilo), si pusheaste o no.
