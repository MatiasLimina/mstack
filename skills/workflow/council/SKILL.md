---
name: council
description: Convoca un consejo de dos modelos de distintos proveedores (Opus y Gemini), más un tercero solo si el usuario lo nombra, para revisar o dar feedback. Gemini es Carbon si revisa un cambio CRITICAL o de seguridad, y Neon para todo lo demás. Usala cuando el usuario diga "council".
---

<!-- Origen: tstack/skills/council (MIT, Theo Browne). Ver NOTICE.md.
     Cambios: dos miembros fijos, Opus + Gemini, y un tercero solo si el
     usuario lo nombra; Gemini vía antigravity (Carbon para CRITICAL o
     seguridad, Neon para el resto). -->

# council

Antes de convocar, resolvé los comentarios pendientes del PR, arreglá los
problemas conocidos y corré los checks que correspondan. El consejo revisa la
implementación actualizada: no dejes arreglos conocidos para después de las
revisiones. Si el usuario quiere descartar la implementación y explorar ideas
nuevas, no arregles código que se va a tirar.

## Miembros

Dos delegados de proveedores distintos, los dos con razonamiento alto:

1. `claudeAgent` / `claude-opus-5-6`, effort `high`
2. Gemini, según lo que se consulta:
   - Si el consejo revisa un cambio CRITICAL (label `governance:critical` en
     el ticket o la spec) o el tema es seguridad (auth, permisos, secretos,
     superficie de ataque): `antigravity` / `gemini-4-carbon`,
     `thought_level: high`.
   - Para todo lo demás, haya código que revisar o no: `antigravity` /
     `gemini-4-neon`, `thought_level: high`.

Si el usuario nombra un modelo más ("council con GPT Sol", o el override
`council — tercer miembro: <proveedor>/<modelo>` del `CLAUDE.md` global), se
suma como tercer miembro con su nivel de razonamiento más alto. Si no nombra
ninguno, lanzá los dos directo, sin ofrecer un tercero ni esperar un OK.

Es un solo asiento de Gemini, no dos. Un cambio sin label de governance cuenta
como HIGH (va Neon, salvo que el tema sea seguridad). Si la consulta mezcla un
cambio CRITICAL o de seguridad con otra cosa, va Carbon, salvo que la
implementación se vaya a descartar. Decidí cuál va antes de lanzar y no lo
cambies a mitad del consejo.

- Gemini va siempre por `antigravity` (cuota del plan), nunca por `opencode`.
- Si el usuario pide cambiar a Opus o a Gemini, usá lo que nombra en ese
  asiento (por ejemplo, "council con Carbon" sobre un diff MEDIUM reemplaza a
  Neon, no suma un tercero).
- Si un miembro no está disponible, reportalo. No lo sustituyas por otro
  (tampoco Carbon por Neon ni al revés).

## Lanzar

En T3 Code, llamá a `orchestrator_capabilities` para resolver los modelos y
después a `delegate_task`, un delegado por modelo, en paralelo. Fuera de T3
Code no hay ruta a Gemini: reportá el bloqueo en vez de
correr un consejo incompleto.

Pasale a cada delegado el pedido y el contexto relevante (rutas y alcance del
`git diff`, no archivos pegados). Para revisión o feedback, su trabajo es de
solo lectura. Juntá las respuestas y resumí los hallazgos útiles, los
desacuerdos y los próximos pasos recomendados.

No esperes sin hacer nada. Cuando llega un resultado, contrastá sus hallazgos
con el código en ese momento y decidí qué arreglar mientras los demás siguen
corriendo. No edites archivos mientras un delegado todavía revisa el mismo
checkout. Si el usuario marca un delegado como no bloqueante, no lo esperes:
un resultado tardío cuenta como feedback y su score no se registra.

## Rondas y score

En una revisión de código, pedile a cada delegado un score sobre 10. Cada
pasada completa de revisión es una ronda. Una revisión nueva después de los
arreglos arranca otra ronda.

Si estás de acuerdo con sus recomendaciones, hacé los cambios y pedí una
revisión nueva. Seguí así hasta que todos los delegados estén conformes.

## Reporte

Si el trabajo termina en un PR, poné los resultados en la descripción, antes de
la línea de modelo y harness del final:

```markdown
## Council review

Rounds: 2

| Delegate | Round 1 | Round 2 |
| --- | --- | --- |
| Claude Opus | 7/10 | 9/10 |
| Gemini Carbon | 8/10 | 10/10 |
```

Nombrá cada delegado por el modelo que realmente participó. Si un delegado no
da score, escribí `no score`. No lo inventes. Si el PR está
abierto, editá la descripción; no publiques un comentario. Si no hay PR, poné
los mismos resultados solo en la respuesta final.

## Alcance

No dejes que las revisiones repetidas agranden el alcance. Tu trabajo es pelear
para mantenerlo chico.
