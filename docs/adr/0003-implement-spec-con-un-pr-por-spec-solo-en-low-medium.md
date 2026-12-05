# implement-spec con un PR por spec, solo cuando toda la spec es LOW/MEDIUM

La regla del workflow es un PR por ticket. La excepción: cuando todos los tickets de una spec son LOW o MEDIUM, la spec se implementa con `mattpocock-skills:implement-spec`, que paraleliza los tickets desbloqueados en worktrees y deja un único PR por spec con el gate corrido una vez sobre la rama integrada. Si algún ticket es HIGH o CRITICAL, la spec sigue por ticket con `implement`, para que lo crítico no quede diluido en un PR grande con un solo gate. El nivel de una spec es el más alto de sus tickets, según su label `governance:*`; un ticket sin label cuenta como HIGH.

## Considered Options

- **`implement-spec` siempre**: máximo paralelismo, pero un cambio crítico entraría en un PR grande y frenaría el merge de toda la spec.
- **Wrapper propio que paraleliza y abre un PR por ticket**: conserva PRs chicos, pero hay que construirlo y mantenerlo, y los tickets dependientes esperan a que se mergee su bloqueante.

## Consequences

- Los PRs de specs LOW/MEDIUM cierran la spec y todos sus tickets juntos, así que son más grandes de revisar.
- El turno libre solo toma specs LOW/MEDIUM: depende de que los tickets tengan su label de governance.
