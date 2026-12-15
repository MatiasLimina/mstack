---
name: ui-polish
description: Revisa la UI ya implementada en la rama actual (o en las rutas que nombres), lista Observaciones priorizadas P0-P3 sin tocar el código y, después de que elegís, aplica el Pulido de las aprobadas con un único commit. Web, móvil y escritorio.
disable-model-invocation: true
---

<!-- Origen: pbakaus/impeccable @ 9196bd7 (Apache-2.0, Paul Bakaus): el flujo de skill/reference/audit.md
     (revisar sin arreglar, prioridades P0-P3) y de skill/reference/polish.md (refinar sin rediseñar).
     Ver NOTICE.md.
     Cambios: flujo propio en dos pasos con freno para que el usuario elija; sin binario, detector, hooks,
     PRODUCT.md ni DESIGN.md propios; el criterio de oficio sale de design-studio/references/ (oficio.md y
     movimiento.md), el gusto de docs/design/DESIGN.md y del Gusto personal, y la fidelidad del Diseño aprobado;
     tests y un único commit al final. -->

# ui-polish

Dos pasos sobre UI **ya implementada**: la **Revisión de UI** lista
Observaciones sin tocar el código, y el **Pulido** aplica solo las que el
usuario aprueba. Es un paso opcional después de `implement` en tickets de UI;
no forma parte del gate final.

No es `design-studio` (prototipos descartables antes de la spec) ni las skills
de diseño que critican mockups: esta lee y arregla el código de la app.

## Criterio

Cinco fuentes, en este orden de precedencia:

1. **`docs/design/DESIGN.md`**, si existe: las reglas de gusto del proyecto.
   Lo que una regla pide no es una Observación, aunque una fuente de abajo
   diga lo contrario. Si no existe, seguí sin él. Nunca lo crees ni lo
   edites: su dueño es `learn-taste`.
2. **El Gusto personal**, `~/.claude/design/gusto-personal.md`, si existe:
   las reglas de gusto del usuario para todos sus proyectos. Funciona como
   `DESIGN.md` un escalón más abajo: una regla del proyecto que lo contradice
   es una excepción de ese proyecto y gana. Solo lectura, igual que
   `DESIGN.md`; vive fuera del repo (ADR-0005), así que nunca entra al commit
   del Pulido.
3. **El Diseño aprobado** del alcance (paso 1, punto 5), si hay uno: la carpeta
   `docs/design/<slug>/` que cerró `design-studio`. Su `tokens.css` (no existe
   si el diseño es de medio imagen), la ficha de handoff de su `README.md`, el
   prototipo y las capturas PNG fijan cómo tiene que verse y comportarse la UI.
4. **[El checklist técnico](checklist.md)**: accesibilidad, performance,
   theming, responsive e integridad, con una sección por medio, y las reglas
   del Pulido.
5. **[El núcleo de oficio](../design-studio/references/oficio.md)** de
   `design-studio`: los clichés de la IA, los fundamentos de jerarquía y
   superficies, el piso de calidad WCAG AA, el microcopy y las cuatro
   pruebas. Su regla de precedencia se lee así: lo que piden las reglas de
   gusto (1 y 2) le gana a la lista de clichés. Si el alcance tiene
   animaciones o transiciones, sumá
   **[la guía de movimiento](../design-studio/references/movimiento.md)**:
   curvas, duraciones, interrupción y reducción de movimiento. Las demás
   guías de `design-studio` y sus Lentes quedan para el estudio.

Dos salvaguardas le ganan a ese orden:

- **El piso del checklist.** Las P0 y P1 de accesibilidad o de funcionalidad
  rota van siempre a la Revisión, aunque una fuente de arriba no las
  contemple: el prototipo del Diseño aprobado es descartable y pudo
  saltearlas.
- **Contradicciones a la vista.** Si una regla de gusto (1 o 2) contradice una
  decisión explícita del Diseño aprobado, no elijas en silencio: nombrala en
  el encabezado de la Revisión como pregunta al usuario, y no la conviertas en
  Observación hasta que conteste.

Usá estos términos con el usuario: Revisión de UI, Observación, Pulido,
Gusto personal y Diseño aprobado.

## 1. Alcance

1. **Archivos.** Con argumentos, revisá las rutas que nombró el usuario
   (archivos o carpetas), aunque la rama no las haya tocado. Sin argumentos,
   los archivos de UI que cambió la rama actual respecto de la default:

   ```bash
   base=$(git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null)          # la default del remote
   [ -n "$base" ] || base=$(git rev-parse --verify -q main >/dev/null && echo main || echo master)  # sin remote
   git diff --name-only --diff-filter=d "$(git merge-base "$base" HEAD)"   # commits de la rama + cambios sin commitear
   git ls-files --others --exclude-standard                 # archivos nuevos sin trackear
   ```

   Si `merge-base` falla (la default no es `main` ni `master` y no hay
   `origin/HEAD`), preguntale al usuario cuál es la rama base.

   De esa lista, quedate con la UI: componentes y pantallas (`.tsx`, `.jsx`,
   `.vue`, `.svelte`, `.astro`, `.html`, `.swift`, `.kt`, `.dart`), estilos
   (`.css`, `.scss`, `.sass`, `.less`) y archivos de tokens o tema. Dejá
   afuera tests, stories y lógica sin render.
2. **Medio.** Decidilo por el stack: `react-native` o `expo` en
   `package.json`, SwiftUI / UIKit, Compose o Flutter → **móvil**;
   `electron`, `@tauri-apps/*`, `nw` o WebView2 → **escritorio**; el resto →
   **web**. Un repo con dos medios usa cada sección del checklist sobre sus
   archivos.
3. **Imagen no.** Si el usuario pide revisar una imagen, un mockup o una
   captura sin código detrás, respondé: "ui-polish revisa UI implementada en
   código. Para una imagen o un mockup usá `/design-studio` o una skill de
   crítica de diseño." y terminá.
4. **Sin nada que revisar.** Si la lista de UI queda vacía, decilo (y que
   puede pasar rutas como argumento) y terminá.
5. **Diseño aprobado.** Los candidatos son las carpetas `docs/design/<slug>/`
   con `README.md`, fuera de `docs/design/taste/` (esos son lienzos sueltos,
   no diseños aprobados).
   - Ninguno: anotá "ninguno" para el encabezado y seguí sin él.
   - Uno: usalo.
   - Varios: emparejalo por la rama (el `<slug>` o el número de
     `<tipo>/<N>-<slug>` contra el nombre de la carpeta y su `README.md`) o
     por el alcance (las pantallas que describe el `README.md` contra los
     archivos del paso 1). Preguntale al usuario cuál aplica solo si quedan
     dos o más candidatos, o ninguno, con la misma evidencia.

## 2. Revisión de UI

Leé cada archivo del alcance completo y, si hace falta, los componentes,
tokens y vecinos que usa. Contrastalo con las cinco fuentes del Criterio. Si
la app se puede correr y tenés herramientas de navegador o simulador, mirala
renderizada; si no, revisá desde el código y decilo.

Con un Diseño aprobado, medí la **fidelidad**: el código contra su
`tokens.css`, su ficha de handoff (tipografía, breakpoints, estados, casos borde,
movimiento) y su prototipo; y, si la app está renderizada, cada vista contra
la captura PNG de su ancho. Cada desvío es una Observación de la misma lista:
tokens o tipografía cambiados, jerarquía o punto focal perdidos, el momento
firma ausente, estados que el handoff pide y faltan, o una regresión a los
clichés de la IA que el diseño evitaba. Van de P1 (se perdió lo que define al
diseño) a P3 (un detalle), nunca P0: lo bloqueante sale del checklist. Si la
implementación ignoró el concepto entero, no es una Observación: avisalo en la
línea `Desvío estructural` del encabezado, fuera de la lista que se elige. El
Pulido nunca lo aplica: rehacer la pantalla es rediseñar, otro pedido (por
ejemplo, volver a `/design-studio`).

Mostrá la Revisión de UI **en el chat** (nunca como archivo) con este formato:

```markdown
## Revisión de UI — <rama o rutas>

Medio: <web | móvil | escritorio>. DESIGN.md: <leído | no existe>.
Gusto personal: <leído | no existe>. Diseño aprobado: <docs/design/<slug>/ | ninguno>.
Archivos: <n> (<lista corta>).
Contradicciones: <regla de gusto vs. decisión del Diseño aprobado — ¿cuál vale?> (solo si hay)
Desvío estructural: <qué concepto del Diseño aprobado ignoró la implementación; el Pulido no lo rehace> (solo si hay)

1. **[P1] <título corto>** — `src/components/Form.tsx:42`
   Problema: <qué pasa y a quién afecta>.
   Arreglo: <el cambio concreto que harías>.
2. **[P2] ...**

Lo que está bien: <1-3 cosas que conviene conservar>.
```

Si el alcance incluye cambios sin commitear, avisalo arriba de la lista: el
Pulido va a pedir que se commiteen antes de empezar.

- Numeradas de corrido, ordenadas por prioridad y, dentro de cada una, por el
  orden de triage del checklist.
- Cada Observación con evidencia `archivo:línea` verificada leyendo el
  archivo. Sin falsos positivos: si no lo comprobaste, no va.
- Si el arreglo necesita un dato o una decisión de producto que no tenés (el
  texto de un `alt`, adónde se envía un formulario), escribí el arreglo como
  pregunta: "Arreglo: necesito tu decisión: <opciones>". Esa Observación se
  aplica solo si el usuario la elige y contesta la pregunta.
- Pocas P3.

## 3. Freno

**No edites nada antes de este punto.** Terminá la Revisión con:

> ¿Qué Observaciones aplico en el Pulido? Respondé "todas", los números
> (por ejemplo "1, 3, 4") o "ninguna".

Esperá la respuesta. Con "ninguna", terminá sin cambios. Si la respuesta
modifica una Observación ("la 2 pero sin cambiar el color"), aplicala con esa
modificación.

## 4. Pulido

1. **Árbol limpio.** Corré `git status --porcelain`. Si hay cambios sin
   commitear, frená y pedile al usuario que los commitee antes: el commit del
   Pulido tiene que tener solo el Pulido.
2. **Comando de tests.** Buscalo en `AGENTS.md` / `CLAUDE.md`, en los
   `scripts` de `package.json` (`test`), en `pyproject.toml`, `Makefile`,
   `Cargo.toml` o `go.mod`. Si lo encontrás, corrélo una vez antes de tocar
   nada y anotá qué tests ya fallaban: esos no cuentan como roturas tuyas. Una
   falla nueva es un test que pasaba en esa corrida inicial y ahora falla.
3. **Una Observación por vez**, en el orden de la Revisión, siguiendo las
   reglas de Pulido del checklist. Si al aplicarla el arreglo propuesto
   cambiaría un comportamiento que el usuario no aprobó, usá la variante que
   lo conserva y decilo en el resumen. Lo que ya quedó aplicado vive en el índice
   (staged); la Observación en curso, solo en el working tree. Después de
   cada una, corré los tests:
   - Sin fallas nuevas: `git add -A` y seguí con la próxima.
   - Con una falla nueva: revertí solo esa Observación con
     `git restore --worktree . && git clean -fd` (el árbol arrancó limpio, así
     que eso borra solo lo de esta Observación), anotá qué test rompió y
     seguí. No toques el test. Si fija la UI vieja (un snapshot, un texto
     exacto), decilo en el resumen y ofrecé aplicarla junto con el test
     actualizado.
   - Si no hay comando de tests, `git add -A`, seguí y anotalo para el
     resumen.
4. **Un único commit** en la rama actual, con lo que quedó en el índice. El
   número sale de la rama (`<tipo>/<N>-<slug>`):

   ```bash
   git commit -m "style: pulir UI (#N)"
   ```

   Si la rama no tiene número, `style: pulir UI`. Si no quedó nada aplicado,
   no commitees. Antes del commit confirmá que ni `docs/design/DESIGN.md` ni
   la carpeta del Diseño aprobado están entre los cambios del Pulido
   (`git diff --cached --name-only`); si están, sacalos con
   `git restore --staged --worktree <ruta>`.

## 5. Resumen

```markdown
## Pulido

- Aplicadas: 1, 3 (commit `<sha>`).
- Revertidas: 4 — rompía `<test>`.
- Descartadas por vos (las que no elegiste): 2.
- Tests: `<comando>` en verde | no encontré comando de tests: el Pulido no se verificó con tests.
```

Si una corrección del usuario durante la sesión vale como regla de gusto,
sugerí `/learn-taste` en una línea. Después del Pulido siguen
`verify-<proyecto>` y el gate final, como después de `implement`.
