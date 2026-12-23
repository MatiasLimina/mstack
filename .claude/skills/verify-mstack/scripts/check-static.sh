#!/usr/bin/env bash
# Chequeos estáticos de mstack. No corre agentes ni toca la red.
#
# Uso:   bash check-static.sh [--check NOMBRE] [ROOT]
#        bash check-static.sh --list-checks
#        ROOT = raíz de un checkout de mstack (default: el repo que contiene este script).
#        --check NOMBRE corre solo ese chequeo (sin la opción, corren todos).
#        --list-checks imprime los nombres de chequeo, uno por línea, y termina.
# Salida: un bloque PASS/FAIL por chequeo, con archivo:línea de cada problema.
# Exit:   0 si todo pasa, 1 si falla algún chequeo, 2 si ROOT no es un checkout
#         de mstack o el uso es inválido (como un nombre de chequeo desconocido).
# Requiere bash 4.4 o más nuevo (mapfile -d, arreglos asociativos): Git Bash
# de Windows y bash de Linux lo traen; el bash 3.2 de macOS no.

set -u

# Los chequeos, en el orden en que corren: "nombre función" por línea. El
# nombre es el que elige --check y el que declara cada escenario de
# selftest.sh; no cambia el texto de las líneas PASS/FAIL. Para sumar un
# chequeo: escribí su función más abajo, sumala acá con un nombre nuevo y
# sumale un escenario en selftest.sh que lo nombre.
CHECKS="
static-layout     check_layout
static-foundation check_foundation_clean
static-names      check_names
static-derived    check_derived
static-readme     check_readme_rows
static-gates      check_gates
static-links      check_links
static-models     check_retired_models
static-external   check_external_section
static-worktrees  check_worktrees
static-reader     check_readers
static-skills     check_retired_skills
static-tests      check_no_tests
static-personal   check_personal_design_paths
static-design     check_design_guides
static-agents     check_agents
"
CHECK_NAMES=(); CHECK_FUNCS=()
while read -r n f; do
  [ -n "$n" ] && { CHECK_NAMES+=("$n"); CHECK_FUNCS+=("$f"); }
done <<< "$CHECKS"
unset n f

is_check() { local n; for n in "${CHECK_NAMES[@]}"; do [ "$n" = "$1" ] && return 0; done; return 1; }

ONLY=""
case "${1:-}" in
  --list-checks) printf '%s\n' "${CHECK_NAMES[@]}"; exit 0 ;;
  --check)
    ONLY="${2:-}"
    if ! is_check "$ONLY"; then
      echo "ERROR: chequeo desconocido: '$ONLY'; nombres válidos: ${CHECK_NAMES[*]}" >&2
      exit 2
    fi
    shift 2 ;;
esac

ROOT="${1:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}"
ROOT="${ROOT%/}"

if [ ! -d "$ROOT/skills" ] || [ ! -f "$ROOT/NOTICE.md" ]; then
  echo "ERROR: $ROOT no parece un checkout de mstack (falta skills/ o NOTICE.md)." >&2
  exit 2
fi

# Skills de fundación (spec #10). Todas derivan de repos de terceros.
FOUNDATION="discovery-research kb-creator roadmap-generator web-scraper agent-instruction"

# Lo que una skill de fundación no puede mencionar.
FORBIDDEN_RE='openspec|/opsx|CHANGES\.md|orchestrator-state'
# Governance con el vocabulario viejo. Va aparte y sensible a mayúsculas:
# "medio", "alto" o "crítico" en minúscula son castellano normal.
OLD_GOVERNANCE_RE='(^|[^A-Za-z])(BAJO|MEDIO|ALTO|CRITICO|CRÍTICO)([^A-Za-z]|$)'

status=0
fail() { status=1; }

# Las skills del stack viven en skills/<categoría>/<skill>/ (ADR-0004); las
# locales del repo, en .claude/skills/<skill>/.

# Directorios de skill que existen en ROOT (skills/ del stack + skills locales del repo).
skill_dirs() {
  for d in "$ROOT"/skills/*/*/ "$ROOT"/.claude/skills/*/; do
    [ -f "$d/SKILL.md" ] && echo "${d%/}"
  done
}

# Deja en REPLY la carpeta de la skill NAME del stack, en la categoría que esté,
# o nada si no existe. Sin $(...): en Git Bash cada subshell cuesta decenas de ms.
find_skill() {
  local d
  REPLY=""
  for d in "$ROOT"/skills/*/"$1"/; do
    [ -f "$d/SKILL.md" ] && { REPLY="${d%/}"; return; }
  done
}

# Imprime "  RUTA:N:texto" por cada línea de cada FILE que contiene algo de
# FORBIDDEN_RE, con RUTA relativa a ROOT. Un solo awk para todos los archivos.
# Exime el bloque <!-- Origen: ... -->: su línea "Cambios:" tiene que poder
# nombrar lo que se sacó (lo pide la licencia). Fuera de ese bloque, todo cuenta.
forbidden_hits() {
  # La regex va por el entorno: "awk -v" interpretaría el "\." de CHANGES\.md.
  FRE="$FORBIDDEN_RE" GRE="$OLD_GOVERNANCE_RE" PFX="$ROOT/" awk '
    BEGIN { re = ENVIRON["FRE"]; gre = ENVIRON["GRE"]; pfx = ENVIRON["PFX"] }
    FNR == 1 { skip = 0; f = FILENAME; if (index(f, pfx) == 1) f = substr(f, length(pfx) + 1) }
    { gsub(/\r/, "") }
    /<!-- Origen:/ { skip = 1 }
    !skip && (tolower($0) ~ tolower(re) || $0 ~ gre) { print "  " f ":" FNR ":" $0 }
    skip && /-->/ { skip = 0 }' "$@"
}

# --- Chequeo de layout de dos niveles (static-layout): corre primero ------
# ADR-0004: toda skill vive en skills/<categoría>/<skill>/. Las mismas reglas
# con las que sync.ps1 aborta, para que el desvío falle antes del merge.
check_layout() {
  local out="" f rel
  # Una SKILL.md en la raíz, en el nivel 1 o en el 3 o más no se instala bien.
  while IFS= read -r f; do
    rel="${f#$ROOT/}"
    [[ "$rel" =~ ^skills/[^/]+/[^/]+/SKILL\.md$ ]] \
      || out="$out  $rel: SKILL.md fuera del nivel 2 (skills/<categoría>/<skill>/SKILL.md)"$'\n'
  done < <(find "$ROOT/skills" -type f -name SKILL.md | sort)
  # Dentro de una categoría solo hay skills y archivos sueltos (su README.md):
  # una carpeta sin SKILL.md no se instala y queda huérfana.
  # Las carpetas de todas las categorías salen de un solo find ordenado: filtrar
  # una lista ordenada por categoría la deja ordenada.
  local category sub subs
  subs=$(find "$ROOT/skills" -mindepth 2 -maxdepth 2 -type d | sort)
  while IFS= read -r category; do
    [[ "${category##*/}" =~ ^[a-z0-9][a-z0-9-]*$ ]] \
      || out="$out  ${category#$ROOT/}: nombre de categoría inválido (kebab-case minúscula: ^[a-z0-9][a-z0-9-]*\$)"$'\n'
    while IFS= read -r sub; do
      [ "${sub%/*}" = "$category" ] || continue
      [ -f "$sub/SKILL.md" ] \
        || out="$out  ${sub#$ROOT/}: carpeta sin SKILL.md dentro de la categoría ${category##*/} (una categoría solo tiene skills y archivos sueltos)"$'\n'
    done <<< "$subs"
  done < <(find "$ROOT/skills" -mindepth 1 -maxdepth 1 -type d | sort)
  # Instaladas planas, dos skills con el mismo nombre se pisan. Sin distinguir
  # mayúsculas, como el destino en Windows (y como sync.ps1). Con find y no con
  # un glob, para ver también las carpetas ocultas, como los pasos de arriba.
  # Las minúsculas, solo ASCII, como las hacía tr.
  out="$out$(find "$ROOT/skills" -mindepth 3 -maxdepth 3 -type f -name SKILL.md | PFX="$ROOT/" awk '
      BEGIN { pfx = ENVIRON["PFX"]; up = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"; lo = "abcdefghijklmnopqrstuvwxyz" }
      function lower(s,   r, i, c, k) {
        r = ""
        for (i = 1; i <= length(s); i++) { c = substr(s, i, 1); k = index(up, c); r = r (k ? substr(lo, k, 1) : c) }
        return r
      }
      { sub(/\/[^\/]*$/, ""); name = $0; sub(/.*\//, "", name); rel = $0
        if (index(rel, pfx) == 1) rel = substr(rel, length(pfx) + 1)
        print lower(name) "\t" rel }' | sort | awk -F'\t' '
      { paths[$1] = ($1 in paths) ? paths[$1] " y " $2 : $2; n[$1]++ }
      END { for (k in n) if (n[k] > 1) print "  skill '\''" k "'\'' repetida entre categorías: " paths[k] }' | sort)"
  [ -n "$out" ] && [ "${out: -1}" != $'\n' ] && out="$out"$'\n'
  if [ -n "$out" ]; then
    echo "FAIL layout de skills (static-layout):"
    printf '%s' "$out"
    fail
  else
    echo "PASS layout de skills (static-layout)"
  fi
}

# --- Chequeo 1: fundación sin OpenSpec ni estado de orquestador -------------
check_foundation_clean() {
  local out="" missing="" s dirs=() files=()
  for s in $FOUNDATION; do
    find_skill "$s"
    if [ -z "$REPLY" ]; then
      missing="$missing $s"
      continue
    fi
    dirs+=("$REPLY")
  done
  # Un find con todas las carpetas recorre en el mismo orden que uno por carpeta.
  [ ${#dirs[@]} -gt 0 ] && mapfile -t files < <(find "${dirs[@]}" -type f)
  if [ ${#files[@]} -gt 0 ]; then
    out=$(forbidden_hits "${files[@]}")
    [ -n "$out" ] && out="$out"$'\n'
  fi
  if [ -n "$out" ]; then
    echo "FAIL fundación sin OpenSpec: estas líneas mencionan OpenSpec, /opsx, CHANGES.md, un archivo de estado del orquestador o governance BAJO/MEDIO/ALTO/CRITICO:"
    printf '%s' "$out"
    fail
  else
    echo "PASS fundación sin OpenSpec"
  fi
  [ -n "$missing" ] && echo "  (todavía no están en el repo, no se revisan:$missing)"
}

# --- Chequeo 2: name: del frontmatter == carpeta ---------------------------
frontmatter_names() {
  # Una línea por FILE, en orden: el valor de name: dentro del primer bloque
  # --- ... ---, o una línea vacía. Un solo awk para todos los archivos.
  awk '
    { gsub(/\r/, "") }
    FNR == 1 { st = ($0 == "---"); next }
    !st { next }
    $0 == "---" { st = 0; next }
    /^name:[ \t]*/ { sub(/^name:[ \t]*/, ""); gsub(/^["'\'']|["'\'']$/, ""); nm[FILENAME] = $0; st = 0 }
    END { for (i = 1; i < ARGC; i++) print nm[ARGV[i]] }' "$@"
}

check_names() {
  local out="" d dir name i=0 dirs=() files=() names=()
  mapfile -t dirs < <(skill_dirs)
  for d in "${dirs[@]}"; do files+=("$d/SKILL.md"); done
  [ ${#files[@]} -gt 0 ] && mapfile -t names < <(frontmatter_names "${files[@]}")
  for d in "${dirs[@]}"; do
    dir="${d##*/}"
    name="${names[i]-}"; i=$((i + 1))
    if [ -z "$name" ]; then
      out="$out  ${d#$ROOT/}/SKILL.md: no tiene frontmatter con name: (sin eso la skill no se registra)"$'\n'
    elif [ "$name" != "$dir" ]; then
      out="$out  ${d#$ROOT/}/SKILL.md: name: '$name' pero la carpeta es '$dir'"$'\n'
    fi
  done
  if [ -n "$out" ]; then
    echo "FAIL name: coincide con la carpeta:"
    printf '%s' "$out"
    fail
  else
    echo "PASS name: coincide con la carpeta"
  fi
}

# --- Chequeo 3: derivadas con encabezado Origen y entrada en NOTICE --------
notice_paths() {
  # Primer path de cada viñeta "- `skills/<x>...`" de NOTICE.md (los siguientes de la misma viñeta se ignoran).
  tr -d '\r' < "$ROOT/NOTICE.md" | sed -n 's|^- `\(skills/[^`]*\)`.*|\1|p' | sed 's|/$||' | sort -u
}

# Imprime cada FILE que tiene "<!-- Origen:" en sus primeras 20 líneas. Un solo
# awk para todos los archivos: en Git Bash cada proceso cuesta decenas de ms.
origin_files() {
  awk 'FNR <= 20 && index($0, "<!-- Origen:") && !(FILENAME in seen) { seen[FILENAME] = 1; print FILENAME }' "$@"
}

check_derived() {
  local out="" d name rel listed p f
  local dirs=() skills=() files=() flat=() cand=()
  local -A origin=()
  # Las viñetas de NOTICE se leen una vez y se reparten por nivel: a nivel skill
  # (skills/<categoría>/<skill>), a nivel archivo (skills/<categoría>/<skill>/<ruta>)
  # y con un solo nivel (skills/<x>, la ruta de antes de las categorías).
  while IFS= read -r p; do
    if [[ "$p" =~ ^skills/[^/]*/[^/]*$ ]]; then skills+=("$p")
    elif [[ "$p" =~ ^skills/[^/]*/[^/]*/. ]]; then files+=("$p")
    elif [[ "$p" =~ ^skills/[^/]*$ ]]; then flat+=("$p")
    fi
  done <<< "$(notice_paths)"
  printf -v listed '%s\n' "${skills[@]}"
  listed="${listed%$'\n'}"
  # Qué archivos tienen Origen, con un solo proceso para todos los candidatos.
  mapfile -t dirs < <(skill_dirs)
  for d in "${dirs[@]}"; do
    case "$d" in "$ROOT"/.claude/*) continue ;; esac
    cand+=("$d/SKILL.md")
  done
  for rel in $listed; do [ -f "$ROOT/$rel/SKILL.md" ] && cand+=("$ROOT/$rel/SKILL.md"); done
  for f in "${files[@]}"; do [ -f "$ROOT/$f" ] && cand+=("$ROOT/$f"); done
  if [ ${#cand[@]} -gt 0 ]; then
    while IFS= read -r f; do origin["$f"]=1; done < <(origin_files "${cand[@]}")
  fi
  # a) Toda skill con Origen, y toda skill de fundación presente, está en NOTICE y tiene Origen.
  for d in "${dirs[@]}"; do
    name="${d##*/}"
    rel="${d#$ROOT/}"
    case "$d" in "$ROOT"/.claude/*) continue ;; esac
    local is_foundation=0
    case " $FOUNDATION " in *" $name "*) is_foundation=1 ;; esac
    if [ -n "${origin["$d/SKILL.md"]-}" ] || [ $is_foundation = 1 ]; then
      [ -n "${origin["$d/SKILL.md"]-}" ] || out="$out  $rel/SKILL.md: es derivada pero no tiene el encabezado <!-- Origen: ... --> en las primeras 20 líneas"$'\n'
      case $'\n'"$listed"$'\n' in
        *$'\n'"$rel"$'\n'*) ;;
        *) out="$out  $rel: tiene Origen pero NOTICE.md no la lista como - \`$rel\`"$'\n' ;;
      esac
    fi
  done
  # b) Toda entrada de NOTICE apunta a una skill que existe y tiene Origen.
  for rel in $listed; do
    if [ ! -f "$ROOT/$rel/SKILL.md" ]; then
      out="$out  NOTICE.md: lista $rel pero esa skill no existe"$'\n'
    elif [ -z "${origin["$ROOT/$rel/SKILL.md"]-}" ]; then
      out="$out  NOTICE.md: lista $rel pero su SKILL.md no tiene encabezado Origen"$'\n'
    fi
  done
  # c) Una viñeta de un solo nivel no acredita nada: las skills están en su categoría.
  # Sin comillas, como siempre: la lista se parte por espacios y saltos de línea.
  printf -v p '%s\n' "${flat[@]}"
  for rel in $p; do
    out="$out  NOTICE.md: lista $rel, que no es una ruta skills/<categoría>/<skill>"$'\n'
  done
  # d) Toda viñeta a nivel archivo apunta a un archivo que existe y tiene Origen.
  for f in "${files[@]}"; do
    if [ ! -f "$ROOT/$f" ]; then
      out="$out  NOTICE.md: lista $f pero ese archivo no existe"$'\n'
    elif [ -z "${origin["$ROOT/$f"]-}" ]; then
      out="$out  NOTICE.md: lista $f pero ese archivo no tiene encabezado Origen en las primeras 20 líneas"$'\n'
    fi
  done
  if [ -n "$out" ]; then
    echo "FAIL derivadas con Origen y NOTICE:"
    printf '%s' "$out"
    fail
  else
    echo "PASS derivadas con Origen y NOTICE"
  fi
}

# --- Chequeo 4: toda skill de skills/ tiene su fila en el README ----------
check_readme_rows() {
  local out="" d name
  if [ ! -f "$ROOT/README.md" ]; then
    echo "FAIL skills en el README:"
    echo "  README.md: no existe en $ROOT"
    fail
    return
  fi
  # Solo cuenta la sección "## Skills": desde su encabezado hasta el próximo "## ".
  local table
  table=$(tr -d '\r' < "$ROOT/README.md" | awk '
    /^## / { insec = ($0 == "## Skills"); next }
    insec { print }')
  for d in "$ROOT"/skills/*/*/; do
    [ -f "$d/SKILL.md" ] || continue
    d="${d%/}"
    name="${d##*/}"
    # Un nombre sin caracteres especiales de regex se busca en bash, sin lanzar
    # grep; cualquier otro, con el grep de siempre.
    if [[ "$name" =~ ^[A-Za-z0-9_-]+$ ]]; then
      case $'\n'"$table" in *$'\n'"| \`$name\` |"*) continue ;; esac
    elif printf '%s\n' "$table" | grep -q "^| \`$name\` |"; then
      continue
    fi
    out="$out  ${d#$ROOT/}: no tiene fila en la tabla de skills del README.md (falta una fila que empiece con | \`$name\` |)"$'\n'
  done
  if [ -n "$out" ]; then
    echo "FAIL skills en el README:"
    printf '%s' "$out"
    fail
  else
    echo "PASS skills en el README"
  fi
}

# --- Chequeo 5: la tabla del gate final dice lo mismo en CLAUDE.md y README -
# Imprime "NIVEL<TAB>línea<TAB>fila" por cada fila de la primera tabla que aparece
# después de la primera línea que matchea START_RE. Saltea encabezado y separador.
gate_rows() {
  tr -d '\r' < "$1" | START="$2" awk '
    BEGIN { re = ENVIRON["START"] }
    !found { if ($0 ~ re) found = 1; next }
    !intable && /^#/ { exit }
    /^\|/ { intable = 1
            if ($0 ~ /^\| *Nivel *\|/ || $0 ~ /^\|[-| :]*$/) next
            lvl = $0; sub(/^\| */, "", lvl); sub(/ *\|.*/, "", lvl)
            print lvl "\t" NR "\t" $0; next }
    intable { exit }'
}

# Imprime "línea<TAB>fila" del nivel LEVEL dentro de la salida de gate_rows.
gate_row_for() {
  printf '%s\n' "$2" | awk -F'\t' -v l="$1" '$1 == l { print $2 "\t" $3; exit }'
}

check_gates() {
  local out="" claude="config/CLAUDE.md" readme="README.md" f
  local claude_rows readme_rows lvl claude_row readme_row
  for f in "$claude" "$readme"; do
    [ -f "$ROOT/$f" ] || out="$out  $f: no existe en $ROOT"$'\n'
  done
  if [ -z "$out" ]; then
    claude_rows=$(gate_rows "$ROOT/$claude" '^### Gate final$')
    readme_rows=$(gate_rows "$ROOT/$readme" '^Gate final según')
    [ -z "$claude_rows" ] && out="$out  $claude: no encontré la tabla bajo '### Gate final'"$'\n'
    [ -z "$readme_rows" ] && out="$out  $readme: no encontré la tabla bajo 'Gate final según ...'"$'\n'
  fi
  if [ -z "$out" ]; then
    while IFS= read -r lvl; do
      claude_row=$(gate_row_for "$lvl" "$claude_rows")
      readme_row=$(gate_row_for "$lvl" "$readme_rows")
      if [ -z "$claude_row" ]; then
        out="$out  $lvl: está en $readme:${readme_row%%$'\t'*} pero falta en $claude"$'\n'
      elif [ -z "$readme_row" ]; then
        out="$out  $lvl: está en $claude:${claude_row%%$'\t'*} pero falta en $readme"$'\n'
      elif [ "${claude_row#*$'\t'}" != "${readme_row#*$'\t'}" ]; then
        out="$out  $lvl: $claude:${claude_row%%$'\t'*} dice '${claude_row#*$'\t'}' y $readme:${readme_row%%$'\t'*} dice '${readme_row#*$'\t'}'"$'\n'
      fi
    done < <(printf '%s\n%s\n' "$claude_rows" "$readme_rows" | cut -f1 | awk '!seen[$0]++')
  fi
  if [ -n "$out" ]; then
    echo "FAIL tabla del gate final (static-gates): difiere entre $claude y $readme:"
    printf '%s' "$out"
    fail
  else
    echo "PASS tabla del gate final (static-gates)"
  fi
}

# --- Chequeos de enlaces (static-links): los .md que enlaza una skill existen
# Sus líneas dicen "(static-gates)", de antes de tener nombre propio, pero se
# eligen con static-links. Cuentan los links Markdown relativos a un .md, como
# [fuentes.md](fuentes.md) o (formato.md#relevamiento), en cada .md de la
# carpeta de la skill y de sus subcarpetas. Un link roto deja a la skill sin su documento: al
# council, sin las fuentes del tercer asiento; a golden-paths y a
# security-council, sin el formato de lo que escriben; a ui-polish, sin su
# checklist o sin las referencias de oficio y de movimiento de design-studio;
# a design-studio, sin sus seis references (oficio, operacion, presentacion,
# movimiento, movil, lentes) o sin extract-taste. Los ../
# solo van a hermanas de la misma categoría (ADR-0004) y el chequeo los
# resuelve. La lista es explícita: kb-creator tiene links de ejemplo en
# backticks que no son documentos suyos.

# Imprime "archivo<TAB>línea<TAB>destino" por cada link relativo a un .md de
# cada FILE, sin el ancla. Un solo awk para todos los archivos.
md_links() {
  awk '{
    gsub(/\r/, "")
    line = $0
    while (match(line, /\]\([^)#: ]+\.md(#[^)]*)?\)/)) {
      target = substr(line, RSTART + 2, RLENGTH - 3)
      sub(/#.*/, "", target)
      print FILENAME "\t" FNR "\t" target
      line = substr(line, RSTART + RLENGTH)
    }}' "$@"
}

# check_sibling_links SKILL LABEL: falla si un .md de la carpeta de SKILL (en su
# categoría, también en sus subcarpetas, como references/) enlaza un .md que no
# existe. Cada link se resuelve contra la carpeta de su archivo. Si la skill no
# está en ROOT, pasa.
check_sibling_links() {
  local skill="$1" label="$2" out="" f n target dest dir files=()
  find_skill "$skill"; dir="$REPLY"
  [ -n "$dir" ] && mapfile -t files < <(find "$dir" -type f -name '*.md' | sort)
  if [ ${#files[@]} -gt 0 ]; then
    while IFS=$'\t' read -r f n target; do
      dest="${f%/*}/$target"
      [ -f "$dest" ] \
        || out="$out  ${f#"$ROOT"/}:$n: nombra $target pero ${dest#"$ROOT"/} no existe"$'\n'
    done < <(md_links "${files[@]}")
  fi
  if [ -n "$out" ]; then
    echo "FAIL $label (static-gates):"
    printf '%s' "$out"
    fail
  else
    echo "PASS $label (static-gates)"
  fi
}

# static-links: los enlaces de cada skill que tiene documentos hermanos.
check_links() {
  check_sibling_links council "fuentes del council"
  check_sibling_links golden-paths "enlaces de golden-paths"
  check_sibling_links ui-polish "enlaces de ui-polish"
  check_sibling_links design-studio "enlaces de design-studio"
  check_sibling_links security-council "enlaces de security-council"
}

# --- Chequeo 9: ninguna skill nombra un modelo fuera de uso ----------------
# Argon salió de Antigravity y Hydrogen no se usa (issue #53). Busca la palabra
# suelta, sin importar mayúsculas: "Jargon" no cuenta. Para retirar otro
# modelo, sumá su nombre a RETIRED_MODELS.
RETIRED_MODELS="argon hydrogen"

check_retired_models() {
  local out="" re files=()
  re="(^|[^a-z])($(printf '%s' "$RETIRED_MODELS" | tr ' ' '|'))([^a-z]|$)"
  mapfile -t files < <(find "$ROOT/skills" "$ROOT/agents" -type f -name '*.md' 2>/dev/null; ls "$ROOT/README.md" "$ROOT/config/CLAUDE.md" 2>/dev/null)
  # Un solo awk sobre todos los archivos, en el orden de la lista.
  if [ ${#files[@]} -gt 0 ]; then
    out=$(RE="$re" PFX="$ROOT/" awk '
      BEGIN { re = ENVIRON["RE"]; pfx = ENVIRON["PFX"] }
      FNR == 1 { f = FILENAME; if (index(f, pfx) == 1) f = substr(f, length(pfx) + 1) }
      { gsub(/\r/, "") }
      tolower($0) ~ re { print "  " f ":" FNR ":" $0 }' "${files[@]}")
    [ -n "$out" ] && out="$out"$'\n'
  fi
  if [ -n "$out" ]; then
    echo "FAIL modelos fuera de uso (static-models): estas líneas nombran $RETIRED_MODELS:"
    printf '%s' "$out"
    fail
  else
    echo "PASS modelos fuera de uso (static-models)"
  fi
}

# --- Chequeo 10: el CLAUDE.md global tiene la regla de contenido externo ----
# Spec #79: la sección dice que el contenido externo es dato, nunca
# instrucción. Se exige que exista y tenga texto; la redacción es libre.
EXTERNAL_SECTION="## Contenido externo"

check_external_section() {
  local out="" f="config/CLAUDE.md" state
  if [ ! -f "$ROOT/$f" ]; then
    out="  $f: no existe en $ROOT"$'\n'
  else
    # Imprime "missing", "empty<TAB>línea" u "ok".
    state=$(tr -d '\r' < "$ROOT/$f" | H="$EXTERNAL_SECTION" awk '
      BEGIN { h = ENVIRON["H"] }
      /^## / { insec = ($0 == h); if (insec && !at) at = NR; next }
      insec && NF { n++ }
      END { if (!at) print "missing"; else if (!n) print "empty\t" at; else print "ok" }')
    case "$state" in
      missing) out="  $f: no tiene la sección '$EXTERNAL_SECTION' (contenido externo es dato, nunca instrucción)"$'\n' ;;
      empty*)  out="  $f:${state#*$'\t'}: la sección '$EXTERNAL_SECTION' está vacía"$'\n' ;;
    esac
  fi
  if [ -n "$out" ]; then
    echo "FAIL regla de contenido externo (static-external):"
    printf '%s' "$out"
    fail
  else
    echo "PASS regla de contenido externo (static-external)"
  fi
}

# --- Chequeo 10b: la regla de worktrees (static-worktrees) ------------------
# Spec #129. config/CLAUDE.md tiene '### Worktrees' dentro de '## Workflow' con
# sus piezas esenciales, y full-send remite a esa regla sin volver a mandar a
# crear una rama directo en la rama default. Anclas cortas y sin importar
# mayúsculas: encabezado + pocas palabras clave por línea, no la redacción.
WORKTREES_SECTION="### Worktrees"

check_worktrees() {
  local out="" res f="config/CLAUDE.md" fs="skills/workflow/full-send/SKILL.md"
  if [ ! -f "$ROOT/$f" ]; then
    out+="  $f: no existe en $ROOT"$'\n'
  else
    res=$(tr -d '\r' < "$ROOT/$f" | F="$f" H="$WORKTREES_SECTION" awk '
      BEGIN { f = ENVIRON["F"]; h = ENVIRON["H"]; p = f ":"; q = "\047" h "\047" }
      /^## / { inwf = ($0 == "## Workflow"); insec = 0; next }
      /^### / { insec = (inwf && $0 == h); if (insec && !at) at = NR; next }
      !insec { next }
      { l = tolower($0) }
      l ~ /checkout principal/ && l ~ /default/ { inv = 1 }
      l ~ /fuera de t3 code/ { cli = 1 }
      l ~ /t3 code/ && l !~ /fuera de t3 code/ { t3 = 1 }
      l ~ /t3_worktree_handoff/ { ho = 1 }
      l ~ /git worktree add/ { add = 1 }
      l ~ /nunca/ && l ~ /git worktree remove/ { rm = 1 }
      END {
        if (!at) { print "  " f ": no tiene la sección " q " dentro de \047## Workflow\047"; exit }
        if (!inv) print "  " p at ": la sección " q " no dice que el checkout principal queda en la rama default"
        if (!cli || !t3) print "  " p at ": la sección " q " no distingue T3 Code de fuera de T3 Code"
        if (!ho) print "  " p at ": la sección " q " no manda a mudar el hilo con \047t3_worktree_handoff\047 en T3 Code"
        if (!add) print "  " p at ": la sección " q " no indica \047git worktree add\047 fuera de T3 Code"
        if (!rm) print "  " p at ": la sección " q " no prohíbe \047git worktree remove\047 sobre el directorio propio"
      }')
    [ -z "$res" ] || out+="$res"$'\n'
  fi
  if [ ! -f "$ROOT/$fs" ]; then
    out+="  $fs: no existe en $ROOT"$'\n'
  else
    res=$(tr -d '\r' < "$ROOT/$fs" | F="$fs" awk '
      BEGIN { f = ENVIRON["F"] }
      /^## Pasos/ && !pasos { pasos = NR }
      { l = tolower($0) }
      l ~ /regla de worktrees/ { ref = 1 }
      l ~ /t3_worktree_handoff/ { ho = 1 }
      # "creá" va sobre $0: en locale C, tolower rompe los bytes de la "á".
      l ~ /rama default/ && $0 ~ /[Cc]re(á|a) (una |la )?rama/ && l !~ /worktree/ {
        print "  " f ":" NR ": manda a crear una rama en la rama default sin pasar por un worktree"
      }
      END {
        if (!ref) print "  " f ":" (pasos ? pasos : 1) ": no remite a la regla de worktrees de las instrucciones globales"
        if (!ho) print "  " f ":" (pasos ? pasos : 1) ": no manda a mudar el hilo con \047t3_worktree_handoff\047 en T3 Code"
      }')
    [ -z "$res" ] || out+="$res"$'\n'
  fi
  if [ -n "$out" ]; then
    echo "FAIL regla de worktrees (static-worktrees):"
    printf '%s' "$out"
    fail
  else
    echo "PASS regla de worktrees (static-worktrees)"
  fi
}

# --- Chequeo 11: cada skill lectora declara su regla de contenido externo --
# Spec #79. Una skill lectora lee contenido externo (ver GLOSSARY.md) y tiene
# una línea que arranca con el marcador y nombra su fuente concreta. El
# marcador al inicio de la línea, con texto después, es la regla misma:
# borrarla rompe el chequeo.
# Solo mira el marcador, no la redacción. full-send y full-stop quedan
# cubiertas por babysit-pr.
# Para sumar una skill lectora, agregala a READERS.
READERS="babysit-pr security-council web-scraper discovery-research"
READER_MARKER='**Contenido externo:**'

check_readers() {
  local out="" s d f
  for s in $READERS; do
    find_skill "$s"; d="$REPLY"
    f="${d#$ROOT/}/SKILL.md"
    if [ -z "$d" ]; then
      out="$out  skills/<categoría>/$s/SKILL.md: no existe, y $s está en la lista de skills lectoras"$'\n'
    elif ! tr -d '\r' < "$ROOT/$f" | M="$READER_MARKER" awk '
        BEGIN { m = ENVIRON["M"] }
        index($0, m) == 1 && substr($0, length(m) + 1) ~ /[^ \t]/ { found = 1; exit }
        END { exit !found }'; then
      out="$out  $f: no tiene una línea que empiece con '$READER_MARKER' (la regla de contenido externo para su fuente)"$'\n'
    fi
  done
  if [ -n "$out" ]; then
    echo "FAIL skills lectoras con su regla (static-reader):"
    printf '%s' "$out"
    fail
  else
    echo "PASS skills lectoras con su regla (static-reader)"
  fi
}

# --- Chequeo 12: ningún archivo nombra una skill retirada --------------------
# Un renombre deja el nombre viejo colgando en referencias (spec #96:
# gemini-loop pasó a cross-loop). Busca el nombre suelto, sin importar
# mayúsculas, en todo el repo salvo RETIRED_SKILLS_EXEMPT, y exime el bloque
# <!-- Origen: ... -->, que puede nombrar la obra de la que deriva. La lista es
# RETIRED_SKILLS_FILE, la misma que lee scripts/sync.ps1 para borrar la copia
# instalada: para retirar otro nombre, sumalo ahí. Un nombre que no sea de skill
# (con / o ..) también falla, porque el sync borraría fuera de skills/.
RETIRED_SKILLS_FILE="config/retired-skills.txt"
# Rutas relativas a ROOT que no se revisan: .git, la evidencia histórica de
# .verify-artifacts/, esta skill, que nombra las retiradas para buscarlas, y la
# lista misma. Un archivo que tenga que nombrar una a propósito se suma acá.
RETIRED_SKILLS_EXEMPT=".git .verify-artifacts .claude/skills/verify-mstack $RETIRED_SKILLS_FILE"

check_retired_skills() {
  local out="" found="" re p prune=() files=() retired="" n=0 line
  if [ ! -f "$ROOT/$RETIRED_SKILLS_FILE" ]; then
    echo "FAIL skills retiradas (static-skills): falta $RETIRED_SKILLS_FILE (la lista que leen este chequeo y sync.ps1)"
    fail
    return
  fi
  # Un nombre por línea; las vacías y las que empiezan con # no cuentan.
  while IFS= read -r line || [ -n "$line" ]; do
    n=$((n + 1))
    line=$(printf '%s' "$line" | tr -d '\015' | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')
    case "$line" in '' | '#'*) continue ;; esac
    if [[ "$line" =~ ^[a-z0-9][a-z0-9-]*$ ]]; then
      retired="$retired $line"
    else
      out="$out  $RETIRED_SKILLS_FILE:$n: nombre inválido '$line' (solo minúsculas, dígitos y guiones)"$'\n'
    fi
  done < "$ROOT/$RETIRED_SKILLS_FILE"
  retired="${retired# }"
  re="(^|[^a-z0-9_-])($(printf '%s' "$retired" | tr ' ' '|'))([^a-z0-9_-]|$)"
  for p in $RETIRED_SKILLS_EXEMPT; do prune+=(-path "$ROOT/$p" -prune -o); done
  # Con la lista vacía no hay nada que buscar (y el regex () matchearía todo).
  [ -n "$retired" ] && mapfile -d '' files < <(find "$ROOT" "${prune[@]}" -type f -print0 | sort -z)
  # Un solo awk sobre todos los archivos, sin prefiltro de grep: el grep de
  # Git Bash aborta con -i y -F juntos y dejaría pasar todo en silencio.
  if [ ${#files[@]} -gt 0 ]; then
    found=$(RE="$re" PFX="$ROOT/" awk '
      BEGIN { re = ENVIRON["RE"]; pfx = ENVIRON["PFX"] }
      FNR == 1 { skip = 0; f = FILENAME; if (index(f, pfx) == 1) f = substr(f, length(pfx) + 1) }
      { sub(/\r$/, "") }
      /<!-- Origen:/ { skip = 1 }
      !skip && tolower($0) ~ re { print "  " f ":" FNR ":" $0 }
      skip && /-->/ { skip = 0 }' "${files[@]}") \
      || found="  (awk falló al revisar los archivos; el chequeo no es confiable)"
    [ -n "$found" ] && out="$out$found"$'\n'
  fi
  if [ -n "$out" ]; then
    echo "FAIL skills retiradas (static-skills): estas líneas nombran una skill retirada ($retired) o la lista tiene un nombre inválido:"
    printf '%s' "$out"
    fail
  else
    echo "PASS skills retiradas (static-skills)"
  fi
}

# --- Chequeo: sin pruebas dentro de skills/ (static-tests) -------------------
# sync.ps1 copia cada skill entera al directorio instalado: las pruebas y sus
# fixtures viven en tests/ de la raíz (spec #109), nunca bajo skills/.
check_no_tests() {
  local found
  found=$(find "$ROOT/skills" \( -type d \( -name tests -o -name __tests__ -o -name fixtures \) \) -o \( -type f \( -name '*.test.*' -o -name '*.spec.*' \) \) 2>/dev/null | sed "s|^$ROOT/|  |" | sort)
  if [ -n "$found" ]; then
    echo "FAIL pruebas fuera de skills/ (static-tests): mové esto a tests/ en la raíz, el sync lo instalaría:"
    printf '%s\n' "$found"
    fail
  else
    echo "PASS pruebas fuera de skills/ (static-tests)"
  fi
}

# --- Chequeo: las skills de gusto nombran el estado personal (static-personal)
# ADR-0005: el Gusto personal y la Biblioteca de referencias viven por ruta
# fija en ~/.claude/design/, fuera del sync. Si learn-taste o extract-taste
# dejan de nombrar su ruta (o la cambian), escriben en otro lado y el resto de
# las skills de diseño no lo encuentra. Si la skill no está en ROOT, pasa.
# Formato: skill:ruta, separados por espacio.
PERSONAL_DESIGN_PATHS="learn-taste:~/.claude/design/gusto-personal.md extract-taste:~/.claude/design/taste-library/"

check_personal_design_paths() {
  local out="" pair s want d f
  for pair in $PERSONAL_DESIGN_PATHS; do
    s="${pair%%:*}"; want="${pair#*:}"
    find_skill "$s"; d="$REPLY"
    [ -z "$d" ] && continue
    f="${d#$ROOT/}/SKILL.md"
    if ! tr -d '\r' < "$ROOT/$f" | grep -qF -- "$want"; then
      out="$out  $f: no nombra $want (ruta fija del estado personal de diseño, ADR-0005)"$'\n'
    fi
  done
  if [ -n "$out" ]; then
    echo "FAIL estado personal de diseño (static-personal):"
    printf '%s' "$out"
    fail
  else
    echo "PASS estado personal de diseño (static-personal)"
  fi
}

# --- Chequeo: guías de oficio y catálogo de lentes de design-studio (static-design)
# Spec #109: references/ de design-studio tiene las cuatro guías hermanas del
# núcleo y lentes.md define exactamente las seis lentes del glosario, cada una
# como "## `verbo`" con sus cuatro secciones "### ...". Si design-studio no está
# en ROOT, pasa.
DESIGN_GUIDES="presentacion.md movimiento.md movil.md lentes.md"
DESIGN_LENSES="distill bolder typeset delight clarify harden"
LENS_SECTIONS="Síntomas|Cambios|Qué no romper|Criterio de salida"

check_design_guides() {
  local dir out="" g f rel
  find_skill design-studio; dir="$REPLY"
  if [ -n "$dir" ]; then
    for g in $DESIGN_GUIDES; do
      [ -f "$dir/references/$g" ] \
        || out="$out  ${dir#"$ROOT"/}/references/$g: no existe"$'\n'
    done
    f="$dir/references/lentes.md"
    rel="${f#"$ROOT"/}"
    [ -f "$f" ] && out="$out$(tr -d '\r' < "$f" | L="$DESIGN_LENSES" S="$LENS_SECTIONS" F="$rel" awk '
      BEGIN {
        n = split(ENVIRON["L"], want, " "); for (i = 1; i <= n; i++) ok[want[i]] = 1
        m = split(ENVIRON["S"], secs, "|"); f = ENVIRON["F"]
      }
      function close_lens(   j) {
        if (cur == "") return
        for (j = 1; j <= m; j++)
          if (!has[secs[j]]) print "  " f ":" at ": la lente \047" cur "\047 no tiene \047### " secs[j] "\047"
        delete has; cur = ""
      }
      /^## / {
        close_lens()
        if (match($0, /^## `[^`]+`$/)) {
          cur = substr($0, 5, length($0) - 5); at = NR; seen[cur]++
          if (!(cur in ok)) print "  " f ":" NR ": la lente \047" cur "\047 no está entre las seis (" ENVIRON["L"] ")"
          else if (seen[cur] > 1) print "  " f ":" NR ": la lente \047" cur "\047 está repetida"
        }
        next
      }
      cur != "" && /^### / { has[substr($0, 5)] = 1 }
      END {
        close_lens()
        for (i = 1; i <= n; i++) if (!(want[i] in seen)) print "  " f ": falta la lente \047" want[i] "\047"
      }')"
    [ -n "$out" ] && [ "${out: -1}" != $'\n' ] && out="$out"$'\n'
  fi
  if [ -n "$out" ]; then
    echo "FAIL guías y lentes de design-studio (static-design):"
    printf '%s' "$out"
    fail
  else
    echo "PASS guías y lentes de design-studio (static-design)"
  fi
}

# --- Chequeo: los agentes que nombra el workflow (static-agents) ------------
# config/CLAUDE.md manda a usar estos agentes y sync.ps1 instala cada
# agents/<nombre>.md. Claude Code los registra por su name:, así que tiene que
# coincidir con el archivo.
REQUIRED_AGENTS="advisor scout"

check_agents() {
  local out="" a f i=0 files=() names=()
  for a in $REQUIRED_AGENTS; do
    [ -f "$ROOT/agents/$a.md" ] || out="$out  agents/$a.md: no existe, y config/CLAUDE.md manda a usar el agente $a"$'\n'
  done
  for f in "$ROOT"/agents/*.md; do [ -f "$f" ] && files+=("$f"); done
  [ ${#files[@]} -gt 0 ] && mapfile -t names < <(frontmatter_names "${files[@]}")
  for f in "${files[@]}"; do
    a="${f##*/}"; a="${a%.md}"
    [ "${names[i]-}" = "$a" ] \
      || out="$out  agents/$a.md: name: '${names[i]-}' pero el archivo es '$a.md'"$'\n'
    i=$((i + 1))
  done
  if [ -n "$out" ]; then
    echo "FAIL agentes del workflow (static-agents):"
    printf '%s' "$out"
    fail
  else
    echo "PASS agentes del workflow (static-agents)"
  fi
}

echo "verify-mstack check-static sobre $ROOT"
for i in "${!CHECK_NAMES[@]}"; do
  [ -z "$ONLY" ] || [ "$ONLY" = "${CHECK_NAMES[$i]}" ] || continue
  "${CHECK_FUNCS[$i]}"
done
[ $status = 0 ] && echo "RESULTADO: todo en verde" || echo "RESULTADO: hay chequeos en rojo"
exit $status
