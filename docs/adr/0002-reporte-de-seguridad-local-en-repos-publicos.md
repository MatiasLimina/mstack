# En un repo público, el reporte de seguridad queda local e ignorado por git

`security-council` escribe su reporte en `docs/security/<slug>.md`. Si el repo es público (`gh repo view`), agrega `docs/security/` al `.gitignore` y avisa, porque un reporte con vulnerabilidades reales, `archivo:línea` y medidas pendientes, publicado, es una guía de ataque. En un repo privado o sin remote el reporte se versiona como cualquier otro documento.

## Consequences

- Los arreglos de un repo público se publican como issues sin el detalle explotable, o por un GitHub Security Advisory privado.
- El reporte no sobrevive a un clon nuevo: vive solo en la máquina donde se corrió.
