# Generación centralizada de assets visuales en el orquestador de design-studio

Cuando un diseño web, móvil o de escritorio requiere fotografía editorial, texturas o ilustraciones complejas, Neon declara hasta 2–3 assets opcionales en el brief (compartidos entre las tres direcciones o uno por dirección) y la sesión orquestadora los genera antes del paso 4 vía `image-generator` (directo si corre en Antigravity, o mediante un delegado puntual a `antigravity` si corre en Claude Code, respetando primero el override `design-studio — imágenes:`), copiándolos a `assets/` dentro de cada subcarpeta de diseñador. Así los tres diseñadores trabajan con las mismas capacidades visuales y la misma ruta relativa `assets/<archivo>.png` sin reescritura en el cierre, dejando SVG solo para íconos y geometría limpia.

## Considered Options

- **Que cada diseñador genere sus propias imágenes en el paso 4:** inviable por asimetría de proveedores (los diseñadores que no son Gemini no tienen `image-generator`, y los delegados no pueden lanzar otros delegados), lo que dejaría a Neon con ventaja artificial frente a los otros dos.
- **Dos pasadas con generación a demanda (diseñadores piden prompts → orquestador genera → diseñadores integran):** agrega una ronda completa de espera antes de ver el primer borrador y duplica la latencia del estudio.
- **No cablear generación de imágenes y resolver todo con SVG/CSS:** obliga a los modelos a dibujar arte complejo en SVG crudo, una de las señales más evidentes de salida genérica de IA.

## Consequences

- El brief de Neon (paso 2) incorpora una sección opcional de assets (máx. 3 por corrida) visible en la parada del paso 3.
- Si en Ronda 2 de **Estudio profundo** o en Retoques (paso 7) el usuario pide regenerar o cambiar una imagen, el orquestador genera el asset nuevo antes de relanzar al diseñador.
- Al cerrar un **Diseño aprobado** (paso 8), se copian a `docs/design/<slug>/assets/` únicamente los archivos referenciados por la opción ganadora.
- Si `image-generator` falla o no está disponible (y no hay override), la sesión avisa antes del paso 4 y continúa con CSS/SVG sin abortar.
