# Seguridad

Auditoría de seguridad y blindaje de los flujos críticos de un proyecto. Las
dos skills las invocás vos y dejan su resultado en disco, listo para entrar al
workflow con `to-spec`.

| Skill | Para qué |
|---|---|
| [`security-council`](security-council/SKILL.md) | Opus y Gemini Carbon auditan en paralelo, con Gemini Neon de orquestador; el reporte queda en `docs/security/`. Formato del reporte: [`security-council/formato.md`](security-council/formato.md). |
| [`golden-paths`](golden-paths/SKILL.md) | Registra los flujos críticos de un repo con sus archivos dueños y deja un plan de blindaje en `docs/golden-paths/`. Formato: [`golden-paths/formato.md`](golden-paths/formato.md). |

Por qué `security-council` corre en Neon y por qué su reporte puede quedar
fuera de git: [ADR-0001](../../docs/adr/0001-security-council-corre-en-neon.md)
y [ADR-0002](../../docs/adr/0002-reporte-de-seguridad-local-en-repos-publicos.md).

Este archivo es solo para navegar el repo: el sync no lo instala.
