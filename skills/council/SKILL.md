---
name: council
description: Convoca un consejo de tres modelos de distintos proveedores (Opus, Gemini y un tercero que nombra el usuario o, si no lo nombra, uno gratis de OpenCode que la skill recomienda) para revisar o dar feedback. Gemini es Carbon si revisa un cambio CRITICAL o de seguridad, y Neon para todo lo demás. Usala cuando el usuario diga "council".
---

<!-- Origen: tstack/skills/council (MIT, Theo Browne). Ver NOTICE.md.
     Cambios: miembros fijos Opus + Gemini, tercer miembro elegido por el
     usuario al invocarlo o recomendado entre los gratis de OpenCode; Gemini
     vía antigravity (Carbon para CRITICAL o seguridad, Neon para el resto). -->

# council

Antes de convocar, resolvé los comentarios pendientes del PR, arreglá los
problemas conocidos y corré los checks que correspondan. El consejo revisa la
implementación actualizada: no dejes arreglos conocidos para después de las
revisiones. Si el usuario quiere descartar la implementación y explorar ideas
nuevas, no arregles código que se va a tirar.

## Miembros

Tres delegados de tres proveedores distintos, todos con razonamiento alto:

1. `claudeAgent` / `claude-opus-5-5`, effort `high`
2. Gemini, según lo que se consulta:
   - Si el consejo revisa un cambio CRITICAL (label `governance:critical` en
     el ticket o la spec) o el tema es seguridad (auth, permisos, secretos,
     superficie de ataque): `antigravity` / `gemini-4-carbon`,
     `thought_level: high`.
   - Para todo lo demás, haya código que revisar o no: `antigravity` /
     `gemini-4-neon`, `thought_level: high`.
3. El modelo que el usuario nombra al invocarlo (por ejemplo,
   "council con GPT Sol") o, si no nombra ninguno, el modelo gratis de
   OpenCode que el usuario aceptó de tu recomendación, con su nivel de
   razonamiento más alto.

Es un solo asiento de Gemini, no dos. Un cambio sin label de governance cuenta
como HIGH (va Neon, salvo que el tema sea seguridad). Si la consulta mezcla un
cambio CRITICAL o de seguridad con otra cosa, va Carbon, salvo que la
implementación se vaya a descartar. Decidí cuál va antes de lanzar y no lo
cambies a mitad del consejo.

Si el usuario nombra el tercer miembro, usá ese, sin análisis ni
recomendación. Si no lo nombra, recomendale uno (ver "Recomendar el tercer
miembro") y esperá su OK antes de lanzar cualquier delegado, incluidos Opus y
Gemini. No arranques con dos.

- Gemini va siempre por `antigravity` (cuota del plan), nunca por `opencode`.
- Si el usuario nombra otros miembros, usá esos en el asiento que corresponda,
  incluido el de Gemini (por ejemplo, "council con Carbon y GPT Sol" sobre un
  diff MEDIUM). Reemplazar a Gemini no cubre el tercer asiento.
- Si un miembro no está disponible, reportalo. No lo sustituyas por otro
  (tampoco Carbon por Neon ni al revés).

## Recomendar el tercer miembro

Solo cuando el usuario no lo nombró. La recomendación cambia el tercer asiento;
Opus y el asiento de Gemini siguen como arriba.

1. **Analizá el pedido.** ¿Revisa código o explora ideas? ¿Qué lenguaje y
   stack? ¿Qué tamaño tiene el diff (`git diff --stat`)? ¿Qué dominio toca
   (seguridad, UI, datos, otro)?
2. **Listá los candidatos.** Llamá a `orchestrator_capabilities` con
   `search: "-free"` (los de OpenCode Zen, `opencode/...-free`) y con
   `search: ":free"` (los gratis de OpenRouter, `openrouter/...:free`). Los dos
   tipos aparecen bajo el proveedor `opencode` y son candidatos; ningún otro.
   Cada búsqueda trae pocos modelos: si la respuesta trae `omittedModels`,
   repetila sumando el proveedor del modelo (por ejemplo `":free nvidia"`,
   `":free qwen"`). Si después de tres búsquedas extra sigue omitiendo,
   seguí con los que tenés y decilo en la recomendación. Sacá los routers (por ejemplo
   `openrouter/openrouter/free`): no se sabe qué modelo contesta. Nunca
   recomiendes un modelo pago de OpenRouter ni uno que no esté en esa lista.
3. **Buscá en la web**, priorizando las fuentes, el mapa tarea → fuente y las
   reglas para cruzarlas de [fuentes.md](fuentes.md). Lo que solo dice un blog
   o el proveedor sobre su propio modelo cuenta como no verificado.
4. **Presentá la recomendación** y frená:
   - el modelo elegido (id de `orchestrator_capabilities`) y el motivo, con la
     fuente y el dato que lo sostienen; si el dato es de otra variante de la
     misma familia, nombrá la variante medida;
   - dos alternativas, cada una con su motivo en una línea;
   - si un candidato guarda o entrena con lo que le mandás y el diff es de un
     repo privado, decilo.

   Si las fuentes no dicen nada útil para la tarea o para esos modelos,
   recomendá igual por ventana de contexto y especialidad declarada, y escribí
   **sin datos de benchmark** al lado del modelo. No inventes puntajes.
5. **Esperá el OK.** El usuario puede aceptar, elegir una alternativa o nombrar
   otro. No lances ningún delegado antes.

## Lanzar

En T3 Code, llamá a `orchestrator_capabilities` para resolver los modelos y
después a `delegate_task`, un delegado por modelo, en paralelo. Fuera de T3
Code no hay ruta a Gemini ni al tercer proveedor: reportá el bloqueo en vez de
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
| GPT Sol | 7/10 | 9/10 |
```

Nombrá cada delegado por el modelo que realmente participó. Si un delegado no
da score, escribí `no score`. No lo inventes. Si el PR está
abierto, editá la descripción; no publiques un comentario. Si no hay PR, poné
los mismos resultados solo en la respuesta final.

## Alcance

No dejes que las revisiones repetidas agranden el alcance. Tu trabajo es pelear
para mantenerlo chico.
