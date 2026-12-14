---
name: learn-taste
description: Convierte las correcciones de diseño de una sesión en reglas, con su motivo, en docs/design/DESIGN.md del proyecto o, si el gusto vale para todos tus proyectos, en tu gusto personal global (~/.claude/design/gusto-personal.md). Propone cada regla con su destino y escribe solo las que aprobás.
disable-model-invocation: true
---

<!-- Origen: emilkowalski/skills, skills/learn-taste @ 0f2e23b (MIT, Emil Kowalski). Ver NOTICE.md.
     Cambios: traducida al español; destinos docs/design/DESIGN.md (por defecto) y
     ~/.claude/design/gusto-personal.md (gusto personal global, ADR-0005) con la
     misma estructura de secciones (se quitan los destinos "skill del proyecto" y
     "chequeo de lint, test o restricción de tokens");
     solo la invoca el usuario (disable-model-invocation, como el original). -->

# Aprender gusto

Cada corrección del usuario es gusto que el agente no tenía. Si no queda escrita, la próxima sesión comete el mismo error y el usuario lo corrige otra vez. Esta skill encuentra esas correcciones, convierte cada una en una regla con su motivo y la escribe donde la va a leer el próximo agente.

Hace UNA sola cosa: escribir reglas. Nunca cambia código de componentes y nunca agrega una regla que el usuario no expresó.

## Reglas duras

1. **Solo el gusto del usuario.** Toda regla se rastrea hasta algo que el usuario dijo, editó o confirmó. Nunca agregues una regla porque parezca una buena práctica: eso es tu gusto, y tu gusto es justo lo que el usuario estaba corrigiendo.
2. **Nunca inventes un motivo.** Si el usuario no dio ninguno, proponé uno marcado como *inferido* y conseguí su confirmación antes de escribir. Un motivo equivocado es peor que ninguno: el próximo agente extiende el razonamiento a casos donde no aplica.
3. **Proponé y frená.** Presentá todos los candidatos y escribí solo lo que el usuario apruebe. Una regla equivocada se repite en cada sesión futura, igual que el error.
4. **Escribí para un agente que no estuvo acá.** Nada de "como hablamos" ni "la tarjeta de antes". Nombrá la clase de componente, el valor, el token, el archivo.
5. **El proyecto primero.** Toda regla va por defecto a las reglas del proyecto. El gusto personal global se propone solo si el usuario dijo que la regla vale en todos sus proyectos, o si lo pide al aprobar. Nunca crees ni edites `~/.claude/design/gusto-personal.md` sin su aprobación explícita de ese destino.

## Destinos y precedencia

| Destino | Archivo | Cuándo |
| --- | --- | --- |
| Reglas del proyecto | `docs/design/DESIGN.md` del repo actual | Siempre, salvo que el usuario elija el global |
| Gusto personal | `~/.claude/design/gusto-personal.md` | El usuario expresó alcance transversal ("en todos mis proyectos", "siempre que diseñe") o lo pide en la parada |

Los dos archivos usan las mismas siete secciones y el mismo formato de entrada (Fase 4). El global vive fuera de cualquier repo y fuera de `~/.claude/skills/`, así que el sync de `mstack` nunca lo pisa (ADR-0005); su respaldo entre máquinas corre por cuenta del usuario.

Cuando dos fuentes de gusto se contradicen, gana la primera de esta lista:

1. El brief explícito del pedido.
2. Las reglas del proyecto (`docs/design/DESIGN.md`).
3. El gusto personal (`~/.claude/design/gusto-personal.md`).
4. Los lienzos de referencia (`docs/design/taste/<fuente>/` o la biblioteca personal).
5. Los módulos de oficio de `design-studio`.

Por eso una regla del proyecto que contradice al gusto personal no es un error: es una excepción de ese proyecto. Escribila en `docs/design/DESIGN.md` y dejá el global como está.

## Flujo

### Fase 1: Juntar las correcciones

Leé la conversación actual desde el primer turno. Si el usuario nombra sesiones anteriores y podés leer sus transcripciones (Claude Code las guarda como JSONL en `~/.claude/projects/<proyecto>/`), leelas también.

Las correcciones explícitas son la minoría. Buscá las cinco señales:

| Señal | Ejemplo | Qué te dice |
| --- | --- | --- |
| Corrección explícita | "No, sombra semitransparente, no un borde" | La regla, a menudo con el motivo |
| Edición silenciosa | El usuario cambió `duration: 400` por `200` en un archivo que escribiste | Tu valor por defecto estaba mal y el suyo es la regla. Se detecta por avisos de que un archivo cambió fuera de tus ediciones, o comparando el archivo con lo último que escribiste |
| Empujón repetido | "Más chico." → "Todavía grande." → "Ok" | Tu valor por defecto estaba errado por la distancia total. Registrá dónde terminó, no los pasos |
| Reversión o rechazo | "Deshacé eso", elegir la variante B sobre la A, borrar algo que agregaste | Qué no hacer. Suele faltar el motivo, así que va a las preguntas de la Fase 3 |
| Elección no obvia confirmada | "Sí, dejá el ícono fuera del botón" | Una elección que un agente nuevo podría no repetir. Registrala solo si un agente nuevo haría plausiblemente otra cosa |

De cada una, anotá las palabras exactas del usuario (o el diff), lo que habías hecho, lo que quería en cambio y el motivo que dio, si lo dio.

Descartá lo que no es gusto: bugs funcionales, contenido propio de una pantalla ("el título tiene que decir Precios") y correcciones a tu comprensión de la tarea.

**Criterio de cierre:** leíste todos los turnos y cada corrección figura con su cita o su diff.

### Fase 2: Filtrar

Pasá cada corrección por este árbol:

```
¿Un agente nuevo que arma OTRO componente en este repo cometería el mismo error?
├── No (algo puntual: el color de esta campaña, el layout de esta página) → Descartada
└── Sí
    ├── ¿Ya la cubre una regla existente? Mirá docs/design/DESIGN.md, CLAUDE.md / AGENTS.md
    │   y ~/.claude/design/gusto-personal.md (si existe).
    │   ├── Sí, y dice lo mismo → La regla falló. Reescribila más estricta
    │   │   (un número, un token, "nunca") en el archivo donde está, en vez de agregar un duplicado.
    │   ├── Sí, y se contradice → Conflicto. Mostrá ambas, con su archivo; el usuario elige.
    │   │   Si la existente es global y la corrección vale solo acá, ofrecé la excepción
    │   │   en el proyecto (ver precedencia) en lugar de cambiar el global.
    │   └── No → seguí
    └── ¿El usuario dijo que aplica en todos sus proyectos, no solo acá?
        ├── Sí → candidata a destino global (gusto personal). Igual se propone y se frena.
        └── No → destino del proyecto.
```

**Criterio de cierre:** cada corrección de la Fase 1 termina como Descartada, Reescritura, Conflicto o una regla para generalizar, y cada regla tiene destino: proyecto o global.

### Fase 3: Generalizar y encontrar el motivo

Elegí el nivel más angosto que habría evitado el error en el próximo componente, distinto del actual:

| Nivel | Ejemplo | Veredicto |
| --- | --- | --- |
| Instancia | "La tarjeta de precios lleva sombra, no borde" | Demasiado angosto: solo protege esta tarjeta |
| Clase | "Las superficies elevadas (tarjetas, popovers, menús) se separan del fondo con `shadow-raised`, nunca con un borde sólido" | Escribí esta |
| Universal | "Nunca uses bordes" | Demasiado amplio: rompe inputs, divisores, tablas |

Si la misma corrección apareció en dos o más componentes distintos, es evidencia a favor del nivel de clase. Si dos niveles parecen correctos, preguntá.

Escribí la regla estricta: valores y nombres de tokens de este código, "siempre" o "nunca", sin "preferí" ni "intentá". Usá una redacción más blanda solo cuando el usuario lo planteó como una preferencia.

Después, el motivo. Usá el del usuario, con sus palabras, si lo dio. Si no, escribí tu mejor candidato, marcalo *inferido* y ponelo en las preguntas para el usuario.

**Autoprueba antes de proponer:** leé solo la regla y su motivo, e imaginá la tarea original. ¿Un agente que no sabe nada más produciría lo que el usuario quería? Si todavía puede producir la versión equivocada, la regla es demasiado vaga: agregá el valor, el token o la excepción.

**Criterio de cierre:** cada regla que queda tiene un nivel y un motivo marcado como del usuario o *inferido*.

### Fase 4: Ubicarla en su archivo

El destino es `docs/design/DESIGN.md` del repo o, si la regla es global, `~/.claude/design/gusto-personal.md`. En los dos, bajo la sección que corresponda: Superficies · Color · Tipografía · Espaciado y layout · Movimiento · Interacción · Texto. Si el archivo, su carpeta o la sección no existen, se crean en la Fase 6, solo si el usuario aprobó ese destino.

Una regla global no nombra tokens, archivos ni componentes de un repo: tiene que servir en un proyecto que todavía no existe. Escribila con valores y clases genéricas ("las superficies elevadas se separan con una sombra semitransparente, nunca con un borde sólido"). Si solo se puede escribir con un token del repo, es del proyecto.

Aunque una violación se pueda detectar buscando en el código (un valor prohibido, un hex crudo en vez de un token), la regla va igual como una línea en su archivo. Esta skill no genera chequeos, tests ni restricciones de tokens.

**Asegurate de que se lea.** Un DESIGN.md que ningún agente carga no cambia nada. Si ni `CLAUDE.md` ni `AGENTS.md` lo apuntan, proponé agregar esta línea a cualquiera de los dos que use el proyecto: `Antes de construir o cambiar UI, leé docs/design/DESIGN.md.` El gusto personal no necesita esa línea: las skills de diseño lo leen por su ruta fija.

Formato de cada entrada:

```md
## Superficies

- **Las superficies elevadas (tarjetas, popovers, menús) usan `shadow-raised`, nunca un borde sólido.**
  Por qué: un borde sólido hace que una superficie elevada se vea plana y pesada; una sombra semitransparente la separa del fondo y se adapta a los dos temas.
  <!-- 2026-11-12: "no, sombra semitransparente, no un borde" -->
```

El comentario guarda la fecha y las palabras del usuario. Cuando una corrección posterior se contradice, muestra qué regla es más nueva y qué dijo realmente el usuario.

### Fase 5: Informar y frenar

Presentá el informe de abajo y frená.

### Fase 6: Escribir lo aprobado

Escribí solo los ítems aprobados, cada uno en el destino aprobado. Mostrá el diff resultante de cada archivo que tocaste. Si `~/.claude/design/` no existe y el usuario aprobó una regla global, creá la carpeta y el archivo con un título `# Gusto personal` y solo las secciones que se usan. No toques código de componentes: si una regla nueva choca con código existente, reportalo y que el usuario decida.

## Formato de salida obligatorio

### Reglas a agregar

| # | Dijiste | Regla | Por qué | Destino | Sección |
| --- | --- | --- | --- | --- | --- |
| 1 | "no, sombra semitransparente, no un borde" | Las superficies elevadas usan `shadow-raised`, nunca un borde sólido | Los bordes sólidos se ven planos y pesados; las sombras se adaptan a los dos temas | **Proyecto** · `docs/design/DESIGN.md` | Superficies |
| 2 | Cambió `duration: 400` → `200` en `Dropdown.tsx` | Los dropdowns se abren en 200ms | *inferido:* 400ms se sentía lento en una superficie que se abre muchas veces al día | **Proyecto** · `docs/design/DESIGN.md` | Movimiento |
| 3 | "nunca más texto centrado en párrafos, en ningún proyecto" | Los párrafos de más de una línea van alineados a la izquierda, nunca centrados | Un párrafo centrado se lee a saltos | **Global** · `~/.claude/design/gusto-personal.md` | Texto |

Si una fila va al global, decí por qué en una línea debajo de la tabla, con la cita del usuario que pide el alcance transversal.

### Necesito tu respuesta

Cada motivo *inferido* y cada nivel de generalización ambiguo. Una línea por ítem, con tu recomendación.

### Conflictos

La regla existente, la corrección nueva y cuál conservarías.

### Descartadas

Una línea por corrección descartada y por qué, para que el usuario pueda revertirlo.

Cerrá con: "Decí `escribí todo` o `escribí 1, 3` (para cambiar un destino: `escribí 2 en global` o `escribí 3 en proyecto`), y respondé las preguntas de arriba."

Si la sesión no tuvo correcciones de gusto, decilo en una línea. Es un buen resultado, no un fallo.

## Variantes de invocación

| Invocación | Comportamiento |
| --- | --- |
| `/learn-taste` | Sesión actual, flujo completo, frena en el informe |
| `/learn-taste <sesiones>` | Lee también las transcripciones de las sesiones nombradas o de las N más recientes |
| `escribí todo` / `escribí 1, 3` | Escribe los ítems aprobados del último informe, cada uno en su destino |
| `escribí 2 en global` / `escribí 3 en proyecto` | Escribe esos ítems cambiando su destino. Antes de escribir una regla en el global, reescribila sin tokens ni archivos del repo (Fase 4) y mostrala |
| `/learn-taste prune` | Lee `docs/design/DESIGN.md` y propone fusionar duplicados, resolver contradicciones y endurecer reglas vagas. Misma regla de proponer y frenar |
| `/learn-taste prune global` | Lo mismo sobre `~/.claude/design/gusto-personal.md`: además marca las reglas que nombran tokens o archivos de un repo y propone pasarlas a ese proyecto. Propone y frena; no toca el archivo sin aprobación |
