<!-- Origen: anthropics/skills, skills/frontend-design @ 41bbe19 (Apache-2.0, Anthropic) y las cuatro pruebas de
     Dammyjay93/interface-design, .claude/skills/interface-design/SKILL.md @ 2f9be32 (MIT, Damola Akinleye). Ver NOTICE.md.
     Cambios: destilado y traducido al español; se quitan las secciones de redacción de interfaz y de memoria de
     sesión; se agrega la regla de precedencia del brief del estudio y el formato de las dos pasadas. -->

# Referencia de oficio

Guía de los diseñadores y de la crítica de [design-studio](SKILL.md). Frena los
clichés visuales de la IA: las salidas por defecto que aparecen sin importar el
tema. Se usa en el paso 4 (plan en dos pasadas) y en el paso 5 (crítica).

## Regla de precedencia

**Lo que el brief pide explícitamente le gana a esta lista.** Si el brief o la
dirección del diseñador piden uno de estos rasgos con sus palabras (por ejemplo,
"fondo crema con serif y acento terracota"), se hace tal cual y no se marca. La
lista solo aplica a los ejes que el brief deja libres: no gastes esa libertad en
un default.

## Partí del tema

Antes de elegir nada, definí el tema concreto: qué es el producto, quién lo usa y
cuál es su trabajo principal. Si el brief no lo dice, proponelo y dejalo escrito
en el plan. Las decisiones distintivas salen del rubro, los materiales y el
vocabulario del tema, no de un estilo genérico: un juguete para chicas de 8 a 11
años y un tablero para analistas financieros no se parecen en nada. Armá el diseño
con el contenido real del brief, no con texto de relleno genérico.

## Clichés de la IA

Cinco familias que aparecen por defecto. Todas son legítimas para algún brief;
son defaults, no decisiones.

1. **Crema y terracota**: fondo crema cálido (cerca de `#F4F1EA`), serif display de alto contraste y acento terracota o arcilla (cerca de `#D97757`).
2. **Negro con un solo acento**: fondo casi negro con un único acento verde ácido o bermellón.
3. **Diario**: layout de periódico con filetes finos, `border-radius` cero y columnas densas.
4. **Kit SaaS de tarjetas**: el contenido cortado en tarjetas idénticas, un mismo radio en todo sin importar la jerarquía, la misma sombra gris suave bajo cada una y degradados como decoración.
5. **Accesorios de plantilla**: aparecen sin importar el tema.
   - Etiqueta en MAYÚSCULAS con tracking amplio sobre cada título.
   - Metadatos unidos con puntos medios (`A · B · C`).
   - Rótulos del tipo `PALABRA — fragmento` con guion largo espaciado.
   - Un casi negro teñido (`#0B0B0B`, `#111`) en lugar del negro.
   - Una tipografía monoespaciada para cada dato chico.
   - Una `→` al final de cada enlace y botón.

También son tells de página generada:

- Resaltar una sola palabra de un título (en cursiva, negrita o de otro color).
- Etiquetas de tipografía innecesarias sobre el contenido.
- Marcadores numerados (`01 / 02 / 03`) cuando el contenido no es una secuencia.
- Un hero con un número grande, una etiqueta chica, estadísticas de apoyo y un acento en degradado.
- Entradas con fade y slide-up en cada sección, y transiciones de hover en cada tarjeta.

## Plan en dos pasadas

Cada diseñador trabaja en dos pasadas y no escribe código hasta cerrar la primera.

**Pasada 1 — plan.** Un plan corto y compacto, escrito antes de construir:

- **Color**: la paleta base en 4 a 6 valores hex con nombre.
- **Tipografía**: las tipografías y el rol de cada una. Una familia o dos; si son dos, claramente distintas. Líneas de menos de 80 caracteres.
- **Layout**: el concepto en una frase por opción y un wireframe en ASCII para comparar. Incluí la alineación (izquierda, centrado, justificado).
- **Principios**: qué hace única a esta propuesta.

**Revisión.** Contrastá el plan con la lista de clichés y con el brief. Si una parte
es lo que producirías para cualquier pedido parecido (probalo: imaginá otro brief
similar y fijate si llegás al mismo lugar), cambiala. Anotá qué cambiaste y por
qué. Un cliché que el brief pidió explícitamente se queda.

**Pasada 2 — construcción.** Recién con el plan revisado, escribí el código y
seguilo. Cuidá la especificidad de los selectores CSS: clases por tipo (`.section`)
y por elemento (`.cta`) se pisan entre sí, sobre todo en el espaciado entre
secciones.

## Piso de calidad

Se cumple sin anunciarlo:

- Responsive hasta el ancho de teléfono.
- Foco de teclado visible.
- Movimiento reducido respetado (`prefers-reduced-motion`).
- Contraste suficiente y una paleta armónica.
- Movimiento sin acción del usuario solo para llamar la atención: un único momento orquestado rinde más que efectos sueltos. El que responde a una acción (abrir, expandir, confirmar) es bienvenido.
- Gastá la audacia en un solo lugar: un elemento memorable y todo lo demás sereno. Sacá la decoración que no sirve al brief.

## Las cuatro pruebas

Corrélas sobre tu resultado antes de entregarlo; si alguna falla, iterá.

- **Swap**: cambiá tu tipografía por la de siempre y tu layout por una plantilla estándar. Si nada se siente distinto, ahí usaste el default.
- **Squint**: entrecerrá los ojos. La jerarquía tiene que seguir legible (qué está sobre qué, dónde se dividen las secciones) y nada debe saltar con dureza.
- **Signature**: señalá cinco elementos concretos donde aparezca tu firma. "La sensación general" no cuenta.
- **Token**: leé tus variables CSS en voz alta. ¿Pertenecen al mundo de este producto o podrían ser de cualquier proyecto?
