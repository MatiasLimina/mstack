# Fuentes para elegir el tercer miembro del council

Referencia para el paso "buscar en la web priorizando estas fuentes" de `SKILL.md`, cuando el usuario no nombra el tercer miembro y hay que recomendarle un modelo gratis de OpenCode. No es un ranking: los modelos y los puntajes cambian por semana. Acá están las fuentes, qué mide cada una y cómo cruzarlas. Verificado el 2026-12-05; todo lo que dice "no pude confirmar" hay que mirarlo en vivo.

## 1. Cuáles son los modelos gratis hoy en OpenCode

La lista real es la que devuelve `orchestrator_capabilities`. La web solo confirma o da contexto. Un modelo que la web llama gratis pero que no aparece ahí no se puede usar.

- Fuente primaria: docs de OpenCode Zen, https://opencode.ai/docs/zen/. Tiene la tabla de precios con "Free" en input/output y la nota de que cada modelo gratis lo es "por tiempo limitado" (la lista cambia).
- Definición oficial: "free" es un modelo de `opencode` o `opencode-go` sin precio de input (https://opencode.ai/docs/models/). Para ocultarlos: `OPENCODE_DISABLE_FREE_MODELS=1`.
- Lista por API: `https://opencode.ai/inference/v1/models` (https://opencode.ai/docs/console/models/). La página no dice si ahí se distingue lo gratis: no pude confirmarlo. Usala para ver IDs; el precio miralo en la tabla de Zen.
- Formato de ID en OpenCode: `opencode/<model-id>` (https://opencode.ai/docs/console/models/).
- Retención de datos: la página de Zen detalla por modelo si los datos se guardan o se usan para entrenar. Algunos gratis loguean o entrenan con lo que mandás. Para diffs de repos privados, leé esa nota antes de recomendar y avisale al usuario.
- OpenRouter: los modelos `:free` son entradas separadas del catálogo, con sus propios límites y disponibilidad (https://openrouter.ai/docs/guides/routing/model-variants/free). Catálogo por API: `GET https://openrouter.ai/api/v1/models`, con filtros `supported_parameters`, `context`, `sort` y `q` (https://openrouter.ai/docs/api-reference/list-available-models). No hay filtro de categoría documentado. Lista curada de gratis ordenada por uso: https://openrouter.ai/collections/free-models (no tiene filtro de programación).
- El nombre de un modelo de Zen puede no existir fuera de OpenCode (hay modelos "alpha" o "stealth" según https://opencode.ai/docs/console/models/). Sin nombre público, ningún benchmark lo cubre: caso "sin datos de benchmark" (sección 5).

## 2. Fuentes aceptadas

Cobertura de gratis/open-weight: sí, parcial o no, con la evidencia que vi.

### Artificial Analysis — https://artificialanalysis.ai/leaderboards/models
- Mide: Intelligence Index v5.0.2. La categoría de código pesa 25% y combina FrontierCode-AA 2.0 (132 tareas de cambios en repos open source, tests más juez por rúbrica) y Terminal-Bench 4.1 (https://artificialanalysis.ai/methodology/intelligence-benchmarking). Además hay un Coding Agent Index (https://artificialanalysis.ai/methodology/coding-agents-benchmarking).
- Sirve para: comparación general y de código con ejecución verificable; filtro por open weights, tamaño, precio y razonamiento.
- Gratis/open-weight: parcial. Filtra por open weights y lista Tencent Hy4 entre los mejores abiertos; Zen tiene "Hy4 flash Free". No tiene filtro "gratis" documentado. El nombre exacto del modelo gratis puede no coincidir con la variante evaluada.
- Metodología: https://artificialanalysis.ai/methodology (ellos corren las evals, no son números del proveedor).
- Límites: FrontierCode no es público (no se puede auditar); el índice se re-pondera por versión, así que no compares puntajes entre versiones. No encontré calendario de actualización.

### Terminal-Bench — https://www.tbench.ai/leaderboard
- Mide: tasa de resolución en tareas de terminal (v4.1) con intervalos de confianza al 95%. Cada fila es modelo + agente.
- Sirve para: trabajo agéntico (editar, ejecutar, depurar). Útil si el tercer miembro va a actuar como agente, menos si solo opina.
- Gratis/open-weight: parcial. Aparecen familias GLM, Kimi, Qwen, DeepSeek y MiMo (hay un "MiMo-V2.6-Flash Free" en Zen), pero la página no marca cuáles son abiertos.
- Metodología: el harness es abierto (https://github.com/harbor-framework/harbor) y cómo correrlo está en https://www.tbench.ai/run; el repo de la v1 ahora es https://github.com/harbor-framework/terminal-bench-1. La página del leaderboard no describe cómo se miden tokens y costo; AA documenta su propia corrida de 4.1 (enlace de arriba).
- Límites: el mismo modelo cambia según el agente; compará filas con el mismo agente. Sin fecha de última actualización.

### Arena (ex LMArena) — https://arena.ai/leaderboard (lmarena.ai redirige acá)
- Mide: preferencia humana por votos en comparaciones a ciegas, con Bradley-Terry, control de estilo e intervalos de confianza al 95% (https://arena.ai/leaderboard/methodology). Leaderboards: Text, WebDev, Code Arena, Agent, Vision, entre otros.
- Sirve para: ideas y razonamiento abierto (Text), UI y web (WebDev: https://arena.ai/leaderboard/webdev, más de 1 millón de votos al 2026-12-04).
- Gratis/open-weight: parcial. Hay un filtro de licencia en WebDev, pero la página no muestra columna de licencia: usá el filtro. No pude confirmar que cada modelo gratis de Zen figure.
- Límites: son votos, no ejecución. Sesgo hacia respuestas largas o vistosas (el control de estilo lo mitiga, no lo elimina). La metodología no describe filtrado de votos. Un modelo con pocos votos tiene intervalo ancho: mirá el intervalo, no solo el rango.

### OpenRouter rankings — https://openrouter.ai/rankings
- Mide: tokens procesados por la API, semanal. No mide calidad.
- Sirve para: desempate y señal de estabilidad/adopción real; confirmar que un `:free` está en uso y no abandonado.
- Gratis/open-weight: sí. La lista incluye variantes `(free)`, por ejemplo "Nemotron 3 Ultra (free)" en el puesto 10.
- Metodología: no hay nota aparte; la descripción de la página es todo. No pude confirmar filtros por categoría (p. ej. programación) en la versión que leí.
- Límites: el uso se infla por ser gratis, por defaults de apps y por límites de tasa. Alto uso no implica buen modelo.

### Epoch AI Benchmarking Hub — https://epoch.ai/benchmarks
- Mide: 102 benchmarks y 436 modelos; corre ellos mismos los que administran (SWE-bench Verified, GPQA, MATH, etc.) y agrega leaderboards externos. Evaluaciones con Inspect (misma página).
- Sirve para: cruzar benchmarks en un solo lugar y ver el scaffold usado. SWE-bench Verified en https://epoch.ai/benchmarks/swe-bench-verified (484 de 500 tareas, Python, última nota 2026-03-06).
- Gratis/open-weight: parcial. Incluyen modelos de pesos descargables, pero la página no dice cuáles de los de Zen.
- Límites: solo corren los que pueden correr ellos; los modelos nuevos o raros tardan. Heredan los problemas de cada benchmark (ver SWE-bench).

### SWE-bench — https://www.swebench.com/
- Mide: resolución de issues reales de GitHub con tests. Listas: Verified, Multilingual, Multimodal, Lite, Full y una Bash Only (la vi referenciada en la página; la URL directa que probé dio 404, así que no pude abrirla).
- Sirve para: revisión y arreglo de código en Python (Multilingual para otros lenguajes, no pude leer su detalle).
- Gratis/open-weight: no pude confirmarlo; la página no lo indica.
- Metodología: paper https://arxiv.org/abs/2310.06770 y harness abierto en https://github.com/SWE-bench/SWE-bench.
- Límites graves: OpenAI dejó de reportar Verified el 2026-02-23 por contaminación (https://openai.com/index/why-we-no-longer-evaluate-swe-bench-verified/). Epoch estimó un 5-10% de tareas ambiguas (https://epoch.ai/benchmarks/swe-bench-verified). Un resultado alto en Verified es una señal débil; sirve para descartar modelos flojos, no para elegir entre buenos. La página principal no muestra fechas ni metodología en lo que pude leer. Usalo vía Epoch, que sí documenta el scaffold.

### LiveBench 2.0 — https://livebench.ai/ (repo https://github.com/LiveBench/LiveBench)
- Mide: tareas con resultado verificable, ahora como agentes en un sandbox Linux (datos, razonamiento, código, browser, diseño, investigación, agéntico largo). Los sets puntuados son privados para evitar contaminación (README del repo).
- Sirve para: razonamiento y código con baja contaminación; ideas con respuesta checkeable.
- Gratis/open-weight: no pude confirmarlo; la página no lo dice.
- Límites: no pude ver frecuencia de actualización ni fecha de 2.0. La v1 está congelada (paper https://arxiv.org/abs/2406.19314). Al ser privado, no se auditan las tareas.

### SWE-PolyBench — https://amazon-science.github.io/SWE-PolyBench/
- Mide: resolución de tareas a nivel repositorio en Java, JavaScript, TypeScript y Python (2.110 instancias, 21 repos), con resultados por lenguaje y por complejidad. Paper: https://arxiv.org/abs/2504.08703.
- Sirve para: "revisión de código en un lenguaje X" cuando X es uno de esos cuatro.
- Gratis/open-weight: parcial/no. Las entradas son agentes con modelos; la última que vi es de 2026-11-24, con Claude Opus 5.5. No vi modelos gratis de Zen.
- Límites: solo cuatro lenguajes; hay fechas inconsistentes entre entradas; son agentes completos, no solo modelos.

### Scale Labs leaderboards — https://labs.scale.com/leaderboard (scale.com/leaderboard redirige acá)
- Mide: SWE-Bench Pro V2 (Full y HARD), SWE Atlas (QnA, escritura de tests, refactor), MCP Atlas y otros. Mezclan datasets privados y abiertos.
- Sirve para: refactor, escribir tests y preguntas sobre repos; secundaria.
- Gratis/open-weight: no pude confirmarlo; la página no marca pesos abiertos (hay nombres que sugieren modelos abiertos, sin confirmación).
- Límites: no vi fechas de actualización. Solo incluyen un modelo la primera vez que la organización ve los prompts (regla de ellos), así que modelos viejos pueden no estar. Sobre SWE-Bench Pro: una búsqueda mostró un artículo de OpenAI que retiraría su recomendación porque ~30% de las tareas estarían rotas; no pude confirmarlo en la fuente primaria, tomalo como dato sin verificar.

## 3. Fuentes descartadas

- Aider polyglot (https://aider.chat/docs/leaderboards/): última actualización 2025-11-20 y los modelos más nuevos son de octubre de 2025. Hoy no cubre la generación vigente. 225 ejercicios de Exercism, seis lenguajes: útil como idea, pero estancada.
- LiveCodeBench (https://livecodebench.github.io/leaderboard.html): el último release es v6, problemas hasta abril de 2025 (https://github.com/LiveCodeBench/LiveCodeBench). El leaderboard no cargó al leerlo, así que no pude ver si hay modelos recientes. La idea de ventanas por fecha es buena, pero no hay datos vigentes verificables.
- Multi-SWE-bench (https://github.com/multi-swe-bench/multi-swe-bench): siete lenguajes (Java, TS, JS, Go, Rust, C, C++), pero el repo no enlaza ningún leaderboard y lo último fechado es de septiembre de 2025. Sitio https://multi-swe-bench.github.io/ no mostró contenido útil. Paper: https://arxiv.org/pdf/2504.02605.
- BigCodeBench (https://bigcode-bench.github.io/): sin fecha de actualización visible; ranking por greedy en pass@1 sobre tareas fijas y el propio sitio avisa que evitar contaminación depende del proveedor del modelo.
- Fiction.LiveBench: no pude abrir la página primaria; Epoch lo replica con datos de marzo de 2025 y sobre 36 preguntas de 30 historias (https://epoch.ai/benchmarks/fictionlivebench), y no dice si hay modelos abiertos. Muestra chica y fuente primaria no verificable.
- NoLiMa (https://github.com/adobe-research/NoLiMa): lo último es de 2025-07-17, sin leaderboard y con modelos de generaciones anteriores.
- RULER (https://github.com/NVIDIA/RULER): partes marcadas como deprecated y varios puntajes de la tabla los reportan los propios autores de cada modelo, no los mantenedores.
- Blogs, listas "top 10 modelos" y videos sin datos ni metodología pública: no se pueden auditar. Tampoco los resultados que el proveedor publica de su propio modelo sin reproducción independiente.
- Seguridad: no encontré un benchmark público de revisión de seguridad con metodología verificable y modelos abiertos. No lo investigué a fondo: queda como "sin datos de benchmark".

## 4. Cómo combinar fuentes cuando se contradicen

Aplicá las reglas en este orden y frená en la primera que decida.

1. Preferí la fuente que mide la tarea concreta sobre la general. Revisión de código en Go no se decide con un índice global.
2. Resultado verificable por ejecución (tests, verificadores) por encima de votos de preferencia. Terminal-Bench, AA y SWE-PolyBench pesan más que Arena para código. Arena pesa más para ideas, texto y UI.
3. Entre fuentes del mismo tipo, la más reciente y menos contaminada. SWE-bench Verified pierde contra LiveBench 2.0 o AA. Desconfiá de cualquier puntaje de una fuente sin fecha.
4. Mismo scaffold o agente para comparar. No compares una fila con Claude Code contra otra con mini-swe-agent.
5. Intervalo de confianza: si dos modelos se solapan en el intervalo, es empate y decide la regla siguiente.
6. Desempate con uso real de OpenRouter: señal de estabilidad y de que el endpoint gratis funciona, no de calidad.
7. Que sea gratis no es un criterio de calidad: si dos empatan, el que no guarda ni entrena con tus datos (nota de Zen) y tiene mejores límites.
8. Si ninguna fuente mide la tarea o el modelo no tiene nombre público: recomendá por ventana de contexto y especialidad declarada por el proveedor, y marcalo con la leyenda "sin datos de benchmark". No inventes un puntaje.
9. Cuando una afirmación solo aparece en un blog o en la ficha del propio proveedor, tratala como no verificada y decilo.

## 5. Mapa rápido tarea a fuentes

| Tarea | Mirá primero | Después |
| --- | --- | --- |
| Revisión de código en el lenguaje X | SWE-PolyBench si X es Java, JS, TS o Python; si no, Artificial Analysis (código) y Terminal-Bench | LiveBench 2.0 (código), Scale SWE Atlas, SWE-bench Multilingual (no leí su detalle) |
| Ideas o razonamiento abierto, sin código | Arena Text, Artificial Analysis (índice general) | LiveBench 2.0 (razonamiento), OpenRouter como desempate |
| Diff grande o contexto largo | Ventana de contexto del catálogo de OpenRouter (parámetro `context`) y de la ficha del modelo; Artificial Analysis para calidad general | Sin benchmark de contexto largo vigente que haya podido verificar: marcalo "sin datos de benchmark" |
| Seguridad | Ninguna fuente verificada: recomendá por Artificial Analysis y Terminal-Bench (tareas de seguridad dentro de las suyas, según su descripción) | Marcalo "sin datos de benchmark" |
| UI / web | Arena WebDev y Code Arena | Artificial Analysis (general) |
| Agente que ejecuta comandos | Terminal-Bench, Coding Agent Index de AA | Arena Agent |

## Qué no pude verificar

- Qué modelos de Zen figuran en cada leaderboard (los nombres no siempre coinciden).
- Si `/v1/models` de OpenCode distingue lo gratis.
- Metodología y fechas de SWE-bench (sitio principal), LiveBench 2.0 y Scale.
- Filtros por categoría de OpenRouter rankings y la existencia de un benchmark vigente de contexto largo o de seguridad.
- La supuesta retractación de OpenAI sobre SWE-bench Pro.
