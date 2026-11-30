# security-council corre en una sesión Neon, no con Neon como delegado

`security-council` exige que la sesión que la invoca corra en Gemini Neon; si no, se frena y pide cambiar el modelo. `design-studio` resuelve lo mismo con Neon como líder delegado, pero acá lo que se busca de Neon es cómo se comunica con el usuario (la parada, las preguntas, la síntesis y el reporte), y un delegado no conversa con el usuario. Como un delegado no puede lanzar otros delegados, el orquestador tiene que ser la sesión misma.

## Considered Options

- **Neon como líder delegado** (patrón de `design-studio`): no obliga a cambiar de modelo, pero deja la conversación con el usuario en manos de un modelo que no es el elegido.
