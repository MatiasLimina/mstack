# mstack

Stack personal de skills para agentes: el workflow, las skills que lo componen y los roles de los modelos que participan.

## Workflow

**Turno libre**:
Corrida que el usuario lanza antes de ausentarse para que los agentes trabajen solos durante ese tiempo muerto, gastando la cuota de Claude y de Gemini.
_Avoid_: nightly, cron

**Turno nocturno**:
Variante del turno libre que corre en la nube de madrugada, con la PC apagada y solo con Claude; lo que necesita a Gemini queda pendiente para el próximo turno libre.
_Avoid_: turno libre (para esta variante), job en la nube

**Ensayo**:
Corrida del turno libre que solo informa lo que haría, sin abrir PRs, implementar ni comentar.
_Avoid_: dry run, simulación

**Repos permitidos**:
Lista de repos donde el turno libre y el turno nocturno pueden abrir PRs sin preguntar.
_Avoid_: whitelist, repos del turno

## security-council

**Auditoría**:
Pedido de `security-council` que busca vulnerabilidades que ya existen en un sistema o en un área de él.
_Avoid_: escaneo, review de seguridad

**Consulta**:
Pedido de `security-council` que propone medidas de seguridad para un tema puntual, exista o no el código.
_Avoid_: asesoría, recomendación

**Auditor**:
Modelo fuerte de `security-council` que lee el código por sí mismo y produce hallazgos.
_Avoid_: revisor, delegado de seguridad

**Mapa de superficie de ataque**:
Inventario de rutas y líneas donde el sistema expone entradas, autentica, maneja secretos o configura seguridad, sin conclusiones.
_Avoid_: resumen del repo, análisis previo

**Hallazgo**:
Problema de seguridad o medida faltante, con severidad, evidencia (`archivo:línea`) y medida propuesta.
_Avoid_: issue, finding, alerta

**Consenso**:
Hallazgo que los dos auditores encontraron por separado.
_Avoid_: coincidencia, acuerdo

**Descartado**:
Hallazgo de un solo auditor que el orquestador refutó contra el código; queda en el reporte con el motivo.
_Avoid_: falso positivo, eliminado

**Área**:
Porción del sistema que se audita por separado cuando el mapa es demasiado grande para una sola auditoría.
_Avoid_: módulo, sección, chunk

**Reporte de seguridad**:
Documento final de `security-council` con los hallazgos priorizados por severidad.
_Avoid_: informe, auditoría (como documento)

**Orquestador**:
Sesión Gemini Neon que conduce `security-council`: arma el mapa, lanza a los auditores, sintetiza los hallazgos y escribe el reporte. No tiene override (ADR-0001).
_Avoid_: líder, coordinador, delegado
