# Formato del hallazgo y del reporte de seguridad

Referencia de `security-council`: el brief de los auditores (paso 6) y el
reporte (paso 8) usan estos formatos.

## Hallazgo

```markdown
#### <título>

- **Severidad**: crítica | alta | media | baja
- **Origen**: consenso | solo Opus | solo Carbon | orquestador
- **Evidencia**: `archivo:línea` (una o varias); en una Consulta sin código, el
  punto de integración o la restricción del stack que la motiva
- **Medida propuesta**: <qué hacer, concreto>
- **Esfuerzo**: bajo | medio | alto   <!-- solo en Consulta -->
```

- En una Auditoría, la severidad es el impacto de la vulnerabilidad.
- En una Consulta, cada hallazgo es una medida y la severidad es el riesgo de
  no tomarla.
- Con severidad en disputa: `Severidad: alta (Opus: alta, Carbon: media)`.
- Un auditor entrega sus hallazgos con este formato, sin el campo Origen (lo
  asigna el orquestador al sintetizar).
- `orquestador` es el origen de las contradicciones entre doc y código que
  detecta el paso 2.

## Reporte

```markdown
# Reporte de seguridad: <tema>

- **Modo**: Auditoría | Consulta
- **Stack**: <detectado>
- **Alcance**: <sistema o área, cantidad de archivos>
- **Auditores**: <modelos que participaron de verdad; si falló uno, decirlo>

## Hallazgos

### Crítica
...
### Alta
...
### Media
...
### Baja
...

## Descartados

- <título>: <auditor que lo propuso> | <motivo de la refutación, con evidencia>

## Escáneres

- Corridos: <nombre>: <resumen de la salida>
- Faltantes (recomendación): <nombre>: <qué cubriría>
```

Los niveles sin hallazgos se omiten. Sin descartados, la sección dice "Ninguno".
