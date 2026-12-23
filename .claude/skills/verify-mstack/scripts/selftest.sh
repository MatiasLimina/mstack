#!/usr/bin/env bash
# Verifica el verificador: inyecta cada falla en una copia descartable de mstack
# y comprueba que check-static.sh falla con el mensaje correcto. El repo real no se toca.
#
# Uso:   bash selftest.sh [OUT_DIR]
#        OUT_DIR = dónde guardar la salida de cada escenario (default: no guarda).
# Exit:  0 si cada escenario se comporta como se espera, 1 si no.

set -u

HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(git -C "$HERE" rev-parse --show-toplevel)"
OUT="${1:-}"
[ -n "$OUT" ] && mkdir -p "$OUT"

SCRATCH="$(mktemp -d "${TMPDIR:-/tmp}/verify-mstack-selftest.XXXXXX")"
trap 'rm -rf "$SCRATCH"' EXIT

failures=0

# Listas de check-static.sh, leídas una vez acá: un exit dentro de
# r=$(fresh_copy ...) solo cortaría la subshell y dejaría r vacío.
FOUNDATION=$(tr -d '\r' < "$HERE/check-static.sh" | sed -n 's/^FOUNDATION="\(.*\)"$/\1/p')
READERS=$(tr -d '\r' < "$HERE/check-static.sh" | sed -n 's/^READERS="\(.*\)"$/\1/p')
if [ -z "$FOUNDATION" ] || [ -z "$READERS" ]; then
  echo "ERROR: no encontré FOUNDATION=\"...\" o READERS=\"...\" en check-static.sh" >&2
  exit 2
fi

# Nombres de chequeo, del propio check-static (--list-checks), para el control
# de cobertura del final: todo chequeo necesita un escenario que lo apunte.
ALL_CHECKS=$(bash "$HERE/check-static.sh" --list-checks | tr -d '\r')
if [ -z "$ALL_CHECKS" ]; then
  echo "ERROR: check-static.sh --list-checks no devolvió ningún chequeo" >&2
  exit 2
fi
COVERED=""   # los CHECK que apuntó cada expect; "todos" no cubre ninguno puntual

# uncovered_checks CHECKS APUNTADOS: imprime, uno por línea, cada chequeo de
# CHECKS (separados por espacios o líneas) que no aparece en APUNTADOS (separados por espacios).
uncovered_checks() {
  local c
  for c in $1; do
    case " $2 " in *" $c "*) ;; *) echo "$c" ;; esac
  done
}

# Copia limpia de lo que lee check-static: skills/, agents/, .claude/skills/, NOTICE.md,
# README.md y config/CLAUDE.md.
fresh_copy() {
  local dst="$SCRATCH/$1"
  mkdir -p "$dst/.claude"
  cp -r "$REPO/skills" "$dst/skills"
  cp -r "$REPO/agents" "$dst/agents"
  cp -r "$REPO/.claude/skills" "$dst/.claude/skills"
  cp "$REPO/NOTICE.md" "$dst/NOTICE.md"
  cp "$REPO/README.md" "$dst/README.md"
  mkdir -p "$dst/config"
  cp "$REPO/config/CLAUDE.md" "$dst/config/CLAUDE.md"
  cp "$REPO/config/retired-skills.txt" "$dst/config/retired-skills.txt"
  # Las skills de fundación reales se sacan: el selftest prueba el verificador, no el
  # estado del repo (entre #13 y #17 están a medio adaptar y harían fallar el baseline).
  # La lista sale de check-static.sh, para no mantenerla en dos lugares.
  # Las que además son skills lectoras (READERS) se quedan: static-reader falla
  # si una lectora no existe, y el baseline tiene que pasar.
  local s
  for s in $FOUNDATION; do
    case " $READERS " in *" $s "*) continue ;; esac
    rm -rf "$dst"/skills/*/"$s"
    sed -i "/^- \`skills\/[^\/]*\/$s[\`/]/d" "$dst/NOTICE.md"
  done
  echo "$dst"
}

# Skill de fundación falsa pero bien acreditada, para aislar una sola falla por escenario.
add_fake_foundation() {
  local root="$1" body="$2"
  mkdir -p "$root/skills/foundation/kb-creator"
  printf -- '---\nname: kb-creator\ndescription: fake para selftest\n---\n\n<!-- Origen: Group-Active-IA/kb-creator. Ver NOTICE.md.\n     Cambios: ninguno. -->\n\n# kb-creator\n\n%s\n' "$body" > "$root/skills/foundation/kb-creator/SKILL.md"
  printf '\n## selftest\n\n- `skills/foundation/kb-creator` (de `kb-creator`)\n' >> "$root/NOTICE.md"
}

# expect NAME ROOT CHECK WANT_EXIT REGEX...: corre solo el chequeo CHECK de
# check-static (--check CHECK; "todos" corre el chequeo completo, sin la opción)
# y compara el exit code y la salida: cada REGEX tiene que matchear una línea.
# Los nombres de chequeo salen de "check-static.sh --list-checks".
expect() {
  local name="$1" root="$2" check="$3" want="$4" got output re ok=1 args=()
  shift 4
  COVERED="$COVERED $check"
  [ "$check" = todos ] || args=(--check "$check")
  output=$(bash "$HERE/check-static.sh" "${args[@]}" "$root" 2>&1); got=$?
  [ -n "$OUT" ] && printf '%s\nexit=%s\n' "$output" "$got" > "$OUT/selftest-$name.txt"
  [ "$got" = "$want" ] || ok=0
  for re in "$@"; do printf '%s' "$output" | grep -qE -- "$re" || ok=0; done
  if [ $ok = 1 ]; then
    echo "ok   $name"
  else
    echo "MAL  $name: esperaba exit=$want y $(printf '/%s/ ' "$@")en $check, obtuve exit=$got"
    printf '%s\n' "$output" | sed 's/^/     | /'
    failures=$((failures + 1))
  fi
}

# 0. La copia sin cambios pasa.
r=$(fresh_copy baseline)
expect baseline "$r" todos 0 'RESULTADO: todo en verde'

# 0a. Sin --check corren todos los chequeos: una línea PASS por cada uno.
expect all-checks "$r" todos 0 \
  '^PASS layout de skills \(static-layout\)$' \
  '^PASS fundación sin OpenSpec$' \
  '^PASS name: coincide con la carpeta$' \
  '^PASS derivadas con Origen y NOTICE$' \
  '^PASS skills en el README$' \
  '^PASS tabla del gate final \(static-gates\)$' \
  '^PASS fuentes del council \(static-gates\)$' \
  '^PASS enlaces de golden-paths \(static-gates\)$' \
  '^PASS enlaces de ui-polish \(static-gates\)$' \
  '^PASS enlaces de design-studio \(static-gates\)$' \
  '^PASS enlaces de security-council \(static-gates\)$' \
  '^PASS modelos fuera de uso \(static-models\)$' \
  '^PASS regla de contenido externo \(static-external\)$' \
  '^PASS regla de worktrees \(static-worktrees\)$' \
  '^PASS skills lectoras con su regla \(static-reader\)$' \
  '^PASS skills retiradas \(static-skills\)$' \
  '^PASS pruebas fuera de skills/ \(static-tests\)$' \
  '^PASS estado personal de diseño \(static-personal\)$' \
  '^PASS guías y lentes de design-studio \(static-design\)$' \
  '^PASS agentes del workflow \(static-agents\)$'

# 0b. Un nombre de chequeo desconocido es un error de uso: exit 2 y la lista
# de nombres válidos, para que un typo no corra cero chequeos y pase en verde.
expect check-unknown "$r" static-nada 2 \
  "chequeo desconocido: 'static-nada'" \
  'nombres válidos: .*static-layout.*static-links.*static-design'

# 0c. Una skill de fundación limpia y acreditada pasa.
r=$(fresh_copy foundation-ok)
add_fake_foundation "$r" 'Escribí GLOSSARY.md y docs/adr/.'
expect foundation-ok "$r" static-foundation 0 'PASS fundación sin OpenSpec'

# 1. Mención a /opsx en el cuerpo de una skill de fundación.
r=$(fresh_copy opsx)
add_fake_foundation "$r" 'Al terminar, corré /opsx:propose.'
expect opsx "$r" static-foundation 1 'skills/foundation/kb-creator/SKILL.md:[0-9]+:.*/opsx:propose'

# 2. Archivo de estado del orquestador.
r=$(fresh_copy state)
add_fake_foundation "$r" 'Leé .active-orchestrator-state.json.'
expect state "$r" static-foundation 1 'FAIL fundación sin OpenSpec'

# 2b. El bloque Origen puede nombrar OpenSpec en "Cambios:" (política elegida).
r=$(fresh_copy origin-exempt)
add_fake_foundation "$r" 'Contenido limpio.'
sed -i 's/Cambios: ninguno\./Cambios: sacada la dependencia de OpenSpec y CHANGES.md./' "$r/skills/foundation/kb-creator/SKILL.md"
expect origin-exempt "$r" static-foundation 0 'PASS fundación sin OpenSpec'

# 2c. Pero una mención fuera del bloque, aunque esté justo debajo, cuenta.
r=$(fresh_copy after-origin)
add_fake_foundation "$r" 'Ver openspec/ para el detalle.'
sed -i 's/Cambios: ninguno\./Cambios: sacada la dependencia de OpenSpec./' "$r/skills/foundation/kb-creator/SKILL.md"
expect after-origin "$r" static-foundation 1 'skills/foundation/kb-creator/SKILL.md:[0-9]+:Ver openspec/'

# 2d. Un archivo sin bloque Origen (references/) se revisa entero.
r=$(fresh_copy reference)
add_fake_foundation "$r" 'Contenido limpio.'
mkdir -p "$r/skills/foundation/kb-creator/references"
printf 'Generá CHANGES.md al final.\n' > "$r/skills/foundation/kb-creator/references/extra.md"
expect reference "$r" static-foundation 1 'skills/foundation/kb-creator/references/extra.md:1:'

# 2e. Governance con el vocabulario viejo (en mayúsculas) cuenta.
r=$(fresh_copy governance-es)
add_fake_foundation "$r" '- **Governance**: CRÍTICO'
expect governance-es "$r" static-foundation 1 'skills/foundation/kb-creator/SKILL.md:[0-9]+:.*CRÍTICO'

# 2f. Pero las mismas palabras en minúscula son castellano normal y no cuentan.
r=$(fresh_copy governance-prose)
add_fake_foundation "$r" 'Un nivel medio de detalle, ni alto ni bajo; es crítico leer la KB.'
expect governance-prose "$r" static-foundation 0 'PASS fundación sin OpenSpec'

# 3. name: distinto de la carpeta.
r=$(fresh_copy name)
sed -i 's/^name: council/name: consejo/' "$r/skills/workflow/council/SKILL.md"
expect name "$r" static-names 1 "skills/workflow/council/SKILL.md: name: 'consejo' pero la carpeta es 'council'"

# 4. Derivada sin entrada en NOTICE.
r=$(fresh_copy notice)
sed -i '/^- `skills\/workflow\/council`/d' "$r/NOTICE.md"
expect notice "$r" static-derived 1 'skills/workflow/council: tiene Origen pero NOTICE.md no la lista'

# 4b. Una viñeta con la ruta de antes de las categorías (skills/<skill>) no acredita: falla y la nombra.
r=$(fresh_copy notice-flat)
sed -i 's|^- `skills/workflow/council`|- `skills/council`|' "$r/NOTICE.md"
expect notice-flat "$r" static-derived 1 'NOTICE\.md: lista skills/council, que no es una ruta skills/<categoría>/<skill>'

# 5. Skill de fundación sin encabezado Origen.
r=$(fresh_copy origin)
add_fake_foundation "$r" 'Contenido.'
sed -i '/<!-- Origen:/,/-->/d' "$r/skills/foundation/kb-creator/SKILL.md"
expect origin "$r" static-derived 1 'skills/foundation/kb-creator/SKILL.md: es derivada pero no tiene el encabezado'

# 5b. Archivo derivado listado a nivel archivo: pasa, y la skill propia no necesita Origen.
r=$(fresh_copy derived-file-ok)
mkdir -p "$r/skills/security/golden-paths/references"
printf '<!-- Origen: ejemplo/repo. Ver NOTICE.md. -->\n\n# ref\n' > "$r/skills/security/golden-paths/references/derivada.md"
printf '\n## selftest\n\n- `skills/security/golden-paths/references/derivada.md` (de `ejemplo/repo`)\n' >> "$r/NOTICE.md"
expect derived-file-ok "$r" static-derived 0 'PASS derivadas con Origen y NOTICE'

# 5c. Archivo listado a nivel archivo sin Origen: falla y nombra el archivo.
r=$(fresh_copy derived-file-no-origin)
mkdir -p "$r/skills/security/golden-paths/references"
printf '# ref sin origen\n' > "$r/skills/security/golden-paths/references/derivada.md"
printf '\n## selftest\n\n- `skills/security/golden-paths/references/derivada.md` (de `ejemplo/repo`)\n' >> "$r/NOTICE.md"
expect derived-file-no-origin "$r" static-derived 1 'skills/security/golden-paths/references/derivada\.md pero ese archivo no tiene encabezado Origen'

# 5d. Viñeta que apunta a un archivo inexistente: falla y nombra el archivo.
r=$(fresh_copy derived-file-missing)
printf '\n## selftest\n\n- `skills/security/golden-paths/references/no-existe.md` (de `ejemplo/repo`)\n' >> "$r/NOTICE.md"
expect derived-file-missing "$r" static-derived 1 'skills/security/golden-paths/references/no-existe\.md pero ese archivo no existe'

# 6. Skill de skills/ sin fila en la tabla de skills del README.
r=$(fresh_copy readme-row)
mkdir -p "$r/skills/workflow/sin-fila"
printf -- '---
name: sin-fila
description: fake para selftest
---

# sin-fila
' > "$r/skills/workflow/sin-fila/SKILL.md"
expect readme-row "$r" static-readme 1 'skills/workflow/sin-fila: no tiene fila'

# 6b. Una fila existente que se borra del README también se atrapa (no solo skills nuevas).
r=$(fresh_copy readme-row-deleted)
sed -i '/^| `council` |/d' "$r/README.md"
expect readme-row-deleted "$r" static-readme 1 'skills/workflow/council: no tiene fila'

# 6c. Una fila fuera de la tabla de skills (otra sección del README) no cuenta.
r=$(fresh_copy readme-row-elsewhere)
mkdir -p "$r/skills/workflow/solo-afuera"
printf -- '---
name: solo-afuera
description: fake para selftest
---

# solo-afuera
' > "$r/skills/workflow/solo-afuera/SKILL.md"
printf '\n## Otra sección\n\n| `solo-afuera` | x | x | x |\n' >> "$r/README.md"
expect readme-row-elsewhere "$r" static-readme 1 'skills/workflow/solo-afuera: no tiene fila'

# 7. La fila MEDIUM del gate cambia solo en el README: static-gates falla y nombra la fila.
r=$(fresh_copy gates-medium)
sed -i 's/^| MEDIUM | .*/| MEDIUM | `mattpocock-skills:code-review` |/' "$r/README.md"
expect gates-medium "$r" static-gates 1 '^  MEDIUM: config/CLAUDE\.md:[0-9]+ dice .* y README\.md:[0-9]+ dice '

# 8. El council nombra su documento de fuentes y el archivo no existe: static-gates falla y lo nombra.
r=$(fresh_copy council-sources)
rm "$r/skills/workflow/council/fuentes.md"
expect council-sources "$r" static-links 1 '^  skills/workflow/council/SKILL\.md:[0-9]+: nombra fuentes\.md pero skills/workflow/council/fuentes\.md no existe'

# 8b. Un link con ancla (fuentes.md#5-mapa) también cuenta.
r=$(fresh_copy council-sources-anchor)
sed -i 's/](fuentes\.md)/](fuentes.md#5-mapa)/' "$r/skills/workflow/council/SKILL.md"
rm "$r/skills/workflow/council/fuentes.md"
expect council-sources-anchor "$r" static-links 1 '^  skills/workflow/council/SKILL\.md:[0-9]+: nombra fuentes\.md pero'

# 8c. golden-paths enlaza su formato.md y el archivo no existe: static-gates falla y nombra la línea.
r=$(fresh_copy golden-paths-links)
rm "$r/skills/security/golden-paths/formato.md"
expect golden-paths-links "$r" static-links 1 '^  skills/security/golden-paths/SKILL\.md:[0-9]+: nombra formato\.md pero skills/security/golden-paths/formato\.md no existe'

# 8d. Un link con ancla (formato.md#relevamiento) también cuenta.
r=$(fresh_copy golden-paths-links-anchor)
sed -i 's/](formato\.md)/](formato.md#relevamiento)/g' "$r/skills/security/golden-paths/SKILL.md"
rm "$r/skills/security/golden-paths/formato.md"
expect golden-paths-links-anchor "$r" static-links 1 '^  skills/security/golden-paths/SKILL\.md:[0-9]+: nombra formato\.md pero'

# 8e. ui-polish enlaza el núcleo de oficio de design-studio (references/oficio.md, ruta con ../) y el archivo no está: static-gates falla y nombra la línea.
r=$(fresh_copy ui-polish-links)
rm "$r/skills/design/design-studio/references/oficio.md"
expect ui-polish-links "$r" static-links 1 '^  skills/design/ui-polish/SKILL\.md:[0-9]+: nombra \.\./design-studio/references/oficio\.md pero skills/design/ui-polish/\.\./design-studio/references/oficio\.md no existe'

# 8f. El checklist de ui-polish también enlaza el núcleo de oficio.
expect ui-polish-links-checklist "$r" static-links 1 '^  skills/design/ui-polish/checklist\.md:[0-9]+: nombra \.\./design-studio/references/oficio\.md pero'

# 9. Una skill vuelve a nombrar un modelo fuera de uso: static-models falla y nombra la línea.
r=$(fresh_copy retired-model)
printf '\nFallback: `antigravity` / `gemini-4-argon`.\n' >> "$r/skills/workflow/council/SKILL.md"
expect retired-model "$r" static-models 1 '^  skills/workflow/council/SKILL\.md:[0-9]+:.*gemini-4-argon'

# 9b. El README y config/CLAUDE.md también cuentan, sin importar mayúsculas.
r=$(fresh_copy retired-model-readme)
printf '\nEl diseñador Hydrogen propone una opción.\n' >> "$r/README.md"
expect retired-model-readme "$r" static-models 1 '^  README\.md:[0-9]+:.*Hydrogen'

# 9c. Un agente que nombra un modelo fuera de uso también cuenta.
r=$(fresh_copy retired-model-agent)
printf '\nUsá Argon.\n' >> "$r/agents/scout.md"
expect retired-model-agent "$r" static-models 1 '^  agents/scout\.md:[0-9]+:.*Argon'

# 10. El CLAUDE.md global pierde la sección de contenido externo: static-external falla y nombra el archivo.
r=$(fresh_copy external-missing)
tr -d '\r' < "$r/config/CLAUDE.md" | awk '/^## / { drop = ($0 == "## Contenido externo") } !drop' > "$r/claude.tmp" && mv "$r/claude.tmp" "$r/config/CLAUDE.md"
expect external-missing "$r" static-external 1 "^  config/CLAUDE\.md: no tiene la sección '## Contenido externo'"

# 10b. La sección queda con el encabezado pero sin texto: también falla.
r=$(fresh_copy external-empty)
tr -d '\r' < "$r/config/CLAUDE.md" | awk '/^## / { insec = ($0 == "## Contenido externo"); print; next } !insec || NF == 0' > "$r/claude.tmp" && mv "$r/claude.tmp" "$r/config/CLAUDE.md"
expect external-empty "$r" static-external 1 "^  config/CLAUDE\.md:[0-9]+: la sección '## Contenido externo' está vacía"

# 10c. El CLAUDE.md global pierde la sección de worktrees: static-worktrees falla y nombra el archivo.
r=$(fresh_copy worktrees-missing)
tr -d '\r' < "$r/config/CLAUDE.md" | awk '/^##+ / { drop = ($0 == "### Worktrees") } !drop' > "$r/claude.tmp" && mv "$r/claude.tmp" "$r/config/CLAUDE.md"
expect worktrees-missing "$r" static-worktrees 1 "^  config/CLAUDE\.md: no tiene la sección '### Worktrees' dentro de '## Workflow'"

# 10d. La sección sale de '## Workflow' (pasa al final del archivo): también falla.
r=$(fresh_copy worktrees-moved)
tr -d '\r' < "$r/config/CLAUDE.md" | awk '/^##+ / { insec = ($0 == "### Worktrees") } insec { sec = sec $0 "\n"; next } { print } END { printf "\n## Otra\n\n%s", sec }' > "$r/claude.tmp" && mv "$r/claude.tmp" "$r/config/CLAUDE.md"
expect worktrees-moved "$r" static-worktrees 1 "^  config/CLAUDE\.md: no tiene la sección '### Worktrees' dentro de '## Workflow'"

# 10e. La sección pierde la invariante del checkout principal en la default.
r=$(fresh_copy worktrees-invariant)
sed -i '/^El checkout principal de cada repo queda siempre en la rama default/d' "$r/config/CLAUDE.md"
expect worktrees-invariant "$r" static-worktrees 1 "^  config/CLAUDE\.md:[0-9]+: la sección '### Worktrees' no dice que el checkout principal queda en la rama default"

# 10f. La sección pierde la rama de fuera de T3 Code y su git worktree add.
r=$(fresh_copy worktrees-cli)
sed -i -e '/Fuera de T3 Code/d' -e '/git worktree add/d' "$r/config/CLAUDE.md"
expect worktrees-cli "$r" static-worktrees 1 \
  "^  config/CLAUDE\.md:[0-9]+: la sección '### Worktrees' no distingue T3 Code de fuera de T3 Code" \
  "^  config/CLAUDE\.md:[0-9]+: la sección '### Worktrees' no indica 'git worktree add' fuera de T3 Code"

# 10g. La sección pierde la prohibición de 'git worktree remove' sobre el directorio propio.
r=$(fresh_copy worktrees-remove)
sed -i '/^Nunca corras `git worktree remove`/d' "$r/config/CLAUDE.md"
expect worktrees-remove "$r" static-worktrees 1 "^  config/CLAUDE\.md:[0-9]+: la sección '### Worktrees' no prohíbe 'git worktree remove' sobre el directorio propio"

# 10h. full-send deja de remitir a la regla de worktrees.
r=$(fresh_copy worktrees-fullsend-ref)
sed -i 's/regla de worktrees/regla/g' "$r/skills/workflow/full-send/SKILL.md"
expect worktrees-fullsend-ref "$r" static-worktrees 1 "^  skills/workflow/full-send/SKILL\.md:[0-9]+: no remite a la regla de worktrees de las instrucciones globales"

# 10i. full-send vuelve a mandar a crear una rama directo en la rama default.
r=$(fresh_copy worktrees-fullsend-branch)
sed -i 's/^## Pasos$/## Pasos\n\nSi estás en la rama default, creá una rama primero./' "$r/skills/workflow/full-send/SKILL.md"
expect worktrees-fullsend-branch "$r" static-worktrees 1 "^  skills/workflow/full-send/SKILL\.md:[0-9]+: manda a crear una rama en la rama default sin pasar por un worktree"

# 10j. La sección vuelve a frenar en T3 Code: sin t3_worktree_handoff, static-worktrees falla.
r=$(fresh_copy worktrees-handoff)
sed -i 's/t3_worktree_handoff/otra herramienta/g' "$r/config/CLAUDE.md"
expect worktrees-handoff "$r" static-worktrees 1 "^  config/CLAUDE\.md:[0-9]+: la sección '### Worktrees' no manda a mudar el hilo con 't3_worktree_handoff' en T3 Code"

# 10k. full-send vuelve a frenar en T3 Code: sin t3_worktree_handoff, static-worktrees falla.
r=$(fresh_copy worktrees-fullsend-handoff)
sed -i 's/t3_worktree_handoff/otra herramienta/g' "$r/skills/workflow/full-send/SKILL.md"
expect worktrees-fullsend-handoff "$r" static-worktrees 1 "^  skills/workflow/full-send/SKILL\.md:[0-9]+: no manda a mudar el hilo con 't3_worktree_handoff' en T3 Code"

# 11. Una skill lectora pierde la línea de su regla: static-reader falla y nombra el archivo.
r=$(fresh_copy reader-marker)
sed -i '/^\*\*Contenido externo:\*\*/d' "$r/skills/workflow/babysit-pr/SKILL.md"
expect reader-marker "$r" static-reader 1 "^  skills/workflow/babysit-pr/SKILL\.md: no tiene una línea que empiece con '\*\*Contenido externo:\*\*'"

# 11b. El marcador en medio de una línea no cuenta: la regla tiene que arrancar con él.
r=$(fresh_copy reader-marker-inline)
sed -i 's/^\*\*Contenido externo:\*\*/Ojo — **Contenido externo:**/' "$r/skills/security/security-council/SKILL.md"
expect reader-marker-inline "$r" static-reader 1 "^  skills/security/security-council/SKILL\.md: no tiene una línea que empiece con"

# 11c. El marcador solo, sin la regla después, tampoco cuenta.
r=$(fresh_copy reader-marker-bare)
sed -i 's/^\*\*Contenido externo:\*\*.*/**Contenido externo:**/' "$r/skills/workflow/babysit-pr/SKILL.md"
expect reader-marker-bare "$r" static-reader 1 "^  skills/workflow/babysit-pr/SKILL\.md: no tiene una línea que empiece con"

# 11d. Una skill lectora que desaparece no pasa en silencio.
r=$(fresh_copy reader-missing)
rm -rf "$r/skills/foundation/web-scraper"
sed -i '/^- `skills\/foundation\/web-scraper`/d' "$r/NOTICE.md"
expect reader-missing "$r" static-reader 1 "^  skills/<categoría>/web-scraper/SKILL.md: no existe, y web-scraper está en la lista de skills lectoras"

# 12. Una skill vuelve a nombrar una skill retirada: static-skills falla y nombra la línea.
r=$(fresh_copy retired-skill)
printf '\nDespués corré la skill `gemini-loop`.\n' >> "$r/skills/workflow/babysit-pr/SKILL.md"
expect retired-skill "$r" static-skills 1 '^  skills/workflow/babysit-pr/SKILL\.md:[0-9]+:.*`gemini-loop`'

# 12b. Dentro del bloque Origen sí puede nombrarla: acredita de dónde viene la skill.
r=$(fresh_copy retired-skill-origin)
sed -i 's/el feedback es code-review + cross-loop/el feedback es code-review + Gemini-Loop/' "$r/skills/workflow/full-send/SKILL.md"
if grep -q 'code-review + Gemini-Loop' "$r/skills/workflow/full-send/SKILL.md"; then
  expect retired-skill-origin "$r" static-skills 0 'PASS skills retiradas \(static-skills\)'
else
  echo "MAL  retired-skill-origin: no encontré el bloque Origen de full-send para inyectar la falla"
  failures=$((failures + 1))
fi

# 12c. Fuera de skills/ también cuenta, sin importar mayúsculas: static-skills revisa todo el repo.
r=$(fresh_copy retired-skill-config)
printf '\nEl gate final corre `Gemini-Loop`.\n' >> "$r/config/CLAUDE.md"
expect retired-skill-config "$r" static-skills 1 '^  config/CLAUDE\.md:[0-9]+:.*`Gemini-Loop`'

# 12d. La evidencia histórica de .verify-artifacts/ queda exenta.
r=$(fresh_copy retired-skill-artifacts)
mkdir -p "$r/.verify-artifacts/viejo"
printf 'Reviewed with gemini-loop: 2 rounds.\n' > "$r/.verify-artifacts/viejo/static.txt"
expect retired-skill-artifacts "$r" static-skills 0 'PASS skills retiradas \(static-skills\)'

# 12e. La lista sale de config/retired-skills.txt (la misma que lee sync.ps1):
# un nombre sumado ahí ya cuenta, y el archivo mismo queda exento.
r=$(fresh_copy retired-skill-list)
printf 'skill-vieja\n' >> "$r/config/retired-skills.txt"
printf '\nAntes se usaba `skill-vieja`.\n' >> "$r/skills/workflow/babysit-pr/SKILL.md"
expect retired-skill-list "$r" static-skills 1 '^  skills/workflow/babysit-pr/SKILL\.md:[0-9]+:.*`skill-vieja`'

# 12f. Sin config/retired-skills.txt, el chequeo falla en vez de pasar sin lista.
r=$(fresh_copy retired-skill-nolist)
rm "$r/config/retired-skills.txt"
expect retired-skill-nolist "$r" static-skills 1 'FAIL skills retiradas \(static-skills\): falta config/retired-skills\.txt'

# 12g. Un nombre que no es de skill (con / o ..) haría que sync.ps1 borre fuera de skills/.
r=$(fresh_copy retired-skill-badname)
printf '../..\n' >> "$r/config/retired-skills.txt"
expect retired-skill-badname "$r" static-skills 1 "^  config/retired-skills\.txt:[0-9]+: nombre inválido '\.\./\.\.'"

# 13. Layout de dos niveles (ADR-0004): toda skill vive en skills/<categoría>/<skill>/.
# fake_skill DIR NAME: crea DIR/SKILL.md con name: NAME.
fake_skill() {
  mkdir -p "$1"
  printf -- '---\nname: %s\ndescription: fake para selftest\n---\n\n# %s\n' "$2" "$2" > "$1/SKILL.md"
}

# 13a. Una SKILL.md en la raíz de skills/: static-layout falla y la nombra.
r=$(fresh_copy layout-root)
fake_skill "$r/skills" suelta
expect layout-root "$r" static-layout 1 '^  skills/SKILL\.md: SKILL\.md fuera del nivel 2'

# 13b. Una skill suelta en el nivel 1 (skills/<x>/SKILL.md, sin categoría).
r=$(fresh_copy layout-level1)
fake_skill "$r/skills/suelta" suelta
expect layout-level1 "$r" static-layout 1 '^  skills/suelta/SKILL\.md: SKILL\.md fuera del nivel 2'

# 13c. Una skill anidada en el nivel 3, dentro de otra skill.
r=$(fresh_copy layout-level3)
fake_skill "$r/skills/workflow/council/anidada" anidada
expect layout-level3 "$r" static-layout 1 '^  skills/workflow/council/anidada/SKILL\.md: SKILL\.md fuera del nivel 2'

# 13d. Una carpeta dentro de una categoría que no es una skill (sin SKILL.md).
r=$(fresh_copy layout-no-skill)
mkdir -p "$r/skills/design/notas"
printf '# notas sueltas\n' > "$r/skills/design/notas/ideas.md"
expect layout-no-skill "$r" static-layout 1 '^  skills/design/notas: carpeta sin SKILL\.md dentro de la categoría design'

# 13e. Un archivo suelto en una categoría (su guía introductoria) no es una
# skill: no rompe el layout ni pide fila en el README.
r=$(fresh_copy layout-loose-file)
printf '# Diseño\n\nQué agrupa esta categoría.\n' > "$r/skills/design/README.md"
expect layout-loose-file "$r" static-layout 0 'PASS layout de skills \(static-layout\)'
# Cada escenario corre un solo chequeo: el de las filas del README va aparte.
expect layout-loose-file-readme "$r" static-readme 0 'PASS skills en el README'

# 13f. Una categoría con un nombre fuera de kebab-case minúscula.
r=$(fresh_copy layout-category-name)
mv "$r/skills/security" "$r/skills/Seguridad_Vieja"
expect layout-category-name "$r" static-layout 1 '^  skills/Seguridad_Vieja: nombre de categoría inválido'

# 13g. El mismo nombre de skill en dos categorías: instaladas planas, una pisaría a la otra.
r=$(fresh_copy layout-duplicate)
fake_skill "$r/skills/design/file-pr" file-pr
expect layout-duplicate "$r" static-layout 1 "^  skill 'file-pr' repetida entre categorías: skills/design/file-pr y skills/workflow/file-pr"

# 13h. Las mayúsculas no la salvan: el destino en Windows no las distingue (como sync.ps1).
r=$(fresh_copy layout-duplicate-case)
fake_skill "$r/skills/design/File-PR" File-PR
expect layout-duplicate-case "$r" static-layout 1 "^  skill 'file-pr' repetida entre categorías: skills/design/File-PR y skills/workflow/file-pr"

# 13i. Una carpeta oculta tampoco la salva: sync.ps1 la instala igual.
r=$(fresh_copy layout-duplicate-hidden)
fake_skill "$r/skills/.archivo/file-pr" file-pr
expect layout-duplicate-hidden "$r" static-layout 1 "^  skill 'file-pr' repetida entre categorías: skills/\.archivo/file-pr y skills/workflow/file-pr"

# 14. design-studio enlaza su referencia de operación (references/operacion.md) y el archivo no existe: static-gates falla y nombra la línea.
r=$(fresh_copy design-studio-links)
rm "$r/skills/design/design-studio/references/operacion.md"
expect design-studio-links "$r" static-links 1 '^  skills/design/design-studio/SKILL\.md:[0-9]+: nombra references/operacion\.md pero skills/design/design-studio/references/operacion\.md no existe'

# 14b. Dentro de references/, la referencia de operación enlaza a su hermano, el núcleo de oficio, y no está.
r=$(fresh_copy design-studio-links-references)
rm "$r/skills/design/design-studio/references/oficio.md"
expect design-studio-links-references "$r" static-links 1 '^  skills/design/design-studio/references/operacion\.md:[0-9]+: nombra oficio\.md pero skills/design/design-studio/references/oficio\.md no existe'

# 14c. design-studio enlaza extract-taste, su hermana de categoría (ruta con ../), y no está.
r=$(fresh_copy design-studio-links-sibling)
rm -rf "$r/skills/design/extract-taste"
expect design-studio-links-sibling "$r" static-links 1 '^  skills/design/design-studio/SKILL\.md:[0-9]+: nombra \.\./extract-taste/SKILL\.md pero'

# 14d. security-council enlaza su formato.md y el archivo no existe.
r=$(fresh_copy security-council-links)
rm "$r/skills/security/security-council/formato.md"
expect security-council-links "$r" static-links 1 '^  skills/security/security-council/SKILL\.md:[0-9]+: nombra formato\.md pero skills/security/security-council/formato\.md no existe'

# 14e. Un .md dentro de una subcarpeta de la skill (references/) también cuenta:
# su link roto se resuelve contra esa subcarpeta y se nombra con su ruta completa.
r=$(fresh_copy design-studio-links-subfolder)
mkdir -p "$r/skills/design/design-studio/references"
printf '# Prueba\n\nVer la [guía que falta](falta.md).\n' > "$r/skills/design/design-studio/references/prueba.md"
expect design-studio-links-subfolder "$r" static-links 1 '^  skills/design/design-studio/references/prueba\.md:3: nombra falta\.md pero skills/design/design-studio/references/falta\.md no existe'

# line_of FILE TEXTO: número de la primera línea de FILE que contiene TEXTO
# literal (grep -F, independiente del awk de check-static). Vacío si no está.
line_of() { grep -nF -- "$2" "$1" | head -n 1 | cut -d: -f1; }

# expect_link_line NAME ROOT FILE TEXTO REGEX_DIAG...: como expect sobre
# static-links, pero ancla el diagnóstico a la línea exacta donde FILE (ruta
# relativa a ROOT) enlaza TEXTO. Si el enlace no está, el escenario falla.
expect_link_line() {
  local name="$1" root="$2" file="$3" text="$4" n
  shift 4
  n=$(line_of "$root/$file" "$text")
  if [ -z "$n" ]; then
    echo "MAL  $name: $file ya no enlaza $text; actualizá el escenario"
    failures=$((failures + 1)); return
  fi
  expect "$name" "$root" static-links 1 "^  ${file//./\\.}:$n: $*"
}

# copy_without_ref NAME REF: copia descartable propia, sin
# design-studio/references/REF.md. Cada escenario de 14f a 14i arma la suya.
copy_without_ref() {
  local r
  r=$(fresh_copy "$1")
  rm "$r/skills/design/design-studio/references/$2.md"
  echo "$r"
}

# 14f. design-studio enlaza sus seis references (núcleo de oficio, guías y
# catálogo de Lentes) desde SKILL.md: sin cualquiera, static-links falla y
# nombra la línea exacta del enlace.
for g in oficio operacion presentacion movimiento movil lentes; do
  r=$(copy_without_ref "design-studio-ref-$g" "$g")
  expect_link_line "design-studio-ref-$g" "$r" skills/design/design-studio/SKILL.md \
    "](references/$g.md)" \
    "nombra references/$g\\.md pero skills/design/design-studio/references/$g\\.md no existe"
done

# 14g. Sin el catálogo de Lentes, también falla el enlace del núcleo de oficio
# (references/oficio.md → lentes.md), resuelto contra references/.
r=$(copy_without_ref design-studio-ref-lentes-oficio lentes)
expect_link_line design-studio-ref-lentes-oficio "$r" skills/design/design-studio/references/oficio.md \
  "](lentes.md)" \
  "nombra lentes\\.md pero skills/design/design-studio/references/lentes\\.md no existe"

# 14h. Sin la guía editorial (presentacion.md), también falla el enlace del
# catálogo de Lentes hacia ella.
r=$(copy_without_ref design-studio-ref-presentacion-lentes presentacion)
expect_link_line design-studio-ref-presentacion-lentes "$r" skills/design/design-studio/references/lentes.md \
  "](presentacion.md)" \
  "nombra presentacion\\.md pero skills/design/design-studio/references/presentacion\\.md no existe"

# 14i. ui-polish enlaza la guía de movimiento e interacción de design-studio
# (ruta con ../): sin ella, static-links nombra la línea exacta de ui-polish.
r=$(copy_without_ref ui-polish-links-movimiento movimiento)
expect_link_line ui-polish-links-movimiento "$r" skills/design/ui-polish/SKILL.md \
  "](../design-studio/references/movimiento.md)" \
  "nombra \\.\\./design-studio/references/movimiento\\.md pero skills/design/ui-polish/\\.\\./design-studio/references/movimiento\\.md no existe"

# 15. Una prueba o sus fixtures dentro de una skill: static-tests falla (el sync las instalaría).
r=$(fresh_copy tests-in-skills)
mkdir -p "$r/skills/design/design-studio/scripts/fixtures"
touch "$r/skills/design/design-studio/scripts/anti-slop.test.mjs"
expect tests-in-skills "$r" static-tests 1 '^  skills/design/design-studio/scripts/anti-slop\.test\.mjs$'

# 16. learn-taste deja de nombrar la ruta fija del Gusto personal (ADR-0005).
r=$(fresh_copy personal-design-path)
sed -i 's#~/.claude/design/gusto-personal.md#docs/design/gusto-personal.md#g' "$r/skills/design/learn-taste/SKILL.md"
expect personal-design-path "$r" static-personal 1 '^  skills/design/learn-taste/SKILL\.md: no nombra ~/\.claude/design/gusto-personal\.md'

# 17. Falta una de las cuatro guías de design-studio (movil.md): static-design falla y la nombra.
r=$(fresh_copy design-guides-missing)
rm "$r/skills/design/design-studio/references/movil.md"
expect design-guides-missing "$r" static-design 1 '^  skills/design/design-studio/references/movil\.md: no existe'

# 17b. El catálogo suma una séptima lente (polish): static-design falla y nombra la de más.
r=$(fresh_copy design-lenses-extra)
printf '\n## `polish`\n\n### Síntomas\n\nx\n\n### Cambios\n\nx\n\n### Qué no romper\n\nx\n\n### Criterio de salida\n\nx\n' >> "$r/skills/design/design-studio/references/lentes.md"
expect design-lenses-extra "$r" static-design 1 "^  skills/design/design-studio/references/lentes\.md:[0-9]+: la lente 'polish' no está entre las seis"

# 17c. Una lente renombrada (clarify → clarity): falta clarify y sobra clarity.
r=$(fresh_copy design-lenses-renamed)
sed -i 's/^## `clarify`$/## `clarity`/' "$r/skills/design/design-studio/references/lentes.md"
expect design-lenses-renamed "$r" static-design 1 "^  skills/design/design-studio/references/lentes\.md: falta la lente 'clarify'"

# 17d. Una lente sin su criterio de salida: static-design nombra la lente y la sección.
r=$(fresh_copy design-lenses-section)
awk '/^## `harden`$/ { h = 1 } h && /^### Criterio de salida$/ { next } { print }' \
  "$r/skills/design/design-studio/references/lentes.md" > "$r/lentes.tmp" \
  && mv "$r/lentes.tmp" "$r/skills/design/design-studio/references/lentes.md"
expect design-lenses-section "$r" static-design 1 "^  skills/design/design-studio/references/lentes\.md:[0-9]+: la lente 'harden' no tiene '### Criterio de salida'"

# 17e. Falta un agente que el workflow manda a usar.
r=$(fresh_copy agents-missing)
rm "$r/agents/scout.md"
expect agents-missing "$r" static-agents 1 '^  agents/scout\.md: no existe, y config/CLAUDE\.md manda a usar el agente scout'

# 17f. El name: de un agente no coincide con su archivo.
r=$(fresh_copy agents-name)
sed -i 's/^name: advisor/name: asesor/' "$r/agents/advisor.md"
expect agents-name "$r" static-agents 1 "^  agents/advisor\.md: name: 'asesor' pero el archivo es 'advisor\.md'"

# 18. El control de cobertura detecta y nombra un chequeo sin escenario: la
# lista real de --list-checks más uno inventado, contra los chequeos apuntados.
got=$(uncovered_checks "$ALL_CHECKS static-fantasma" "$COVERED")
if [ "$got" = static-fantasma ]; then
  echo "ok   coverage-missing"
else
  echo "MAL  coverage-missing: esperaba que el control nombrara solo static-fantasma, nombró: '$got'"
  failures=$((failures + 1))
fi

# 19. Cobertura: cada chequeo de --list-checks tiene al menos un escenario que
# lo apunta. Si sumás un chequeo, sumale un expect con su nombre.
missing=$(uncovered_checks "$ALL_CHECKS" "$COVERED")
if [ -z "$missing" ]; then
  echo "ok   coverage"
else
  for c in $missing; do
    echo "MAL  coverage: el chequeo $c no tiene ningún escenario que lo apunte"
    failures=$((failures + 1))
  done
fi

echo
if [ $failures = 0 ]; then echo "SELFTEST: todos los escenarios ok"; exit 0
else echo "SELFTEST: $failures escenario(s) mal"; exit 1; fi
