# Skills por categoría en el repo e instalación plana

En el repositorio, todas las skills viven en dos niveles estrictos bajo `skills/<categoría>/<skill>/SKILL.md` (`workflow`, `design`, `security`, `foundation`), con nombres de skill únicos en todo el repo y un `README.md` opcional por categoría. Al sincronizar con `scripts/sync.ps1`, las skills se instalan planas en `~/.claude/skills/<skill>/` con copia byte a byte sin reescritura de contenido, porque Claude Code y Antigravity descubren skills en un único nivel. Todo recurso que una skill necesita en runtime vive dentro de su propia carpeta de skill; los enlaces relativos `../` solo se usan dentro de la misma categoría, y las referencias entre categorías distintas (como `design-studio` hacia `council`) citan la skill por nombre y ruta instalada en lugar de usar un enlace Markdown relativo que se rompería en el repo o al instalarse.

## Considered Options

- **Mantener `skills/` plano:** evita adaptar `sync.ps1`, `verify-mstack` y `NOTICE.md`, pero dificulta navegar y mantener áreas crecientes como `design` y `security`.
- **Reescribir enlaces `../../<categoría>/<skill>/` a `../<skill>/` en `sync.ps1`:** permitiría enlaces Markdown relativos entre categorías dentro del repo, pero rompe la copia byte a byte, complica la comparación de hashes (`Test-DirectoryEqual`) y hace diferir el código instalado del versionado.
- **Descubrimiento recursivo a profundidad libre:** tolera estructuras mixtas, pero puede sincronizar fixtures o subcarpetas accidentales y deja crecer el árbol sin contrato claro.

## Consequences

- `scripts/sync.ps1` aborta antes de tocar `~/.claude/skills/` si encuentra nombres duplicados entre categorías o un `SKILL.md` fuera del nivel 2.
- `verify-mstack` (`check-static.sh` y `selftest.sh`) valida la profundidad estricta, la unicidad de nombres y que no haya subcarpetas sin `SKILL.md` dentro de una categoría.
- Ninguna skill puede depender de archivos sueltos en `skills/<categoría>/` en runtime: solo se sincronizan las carpetas que contienen `SKILL.md`.
