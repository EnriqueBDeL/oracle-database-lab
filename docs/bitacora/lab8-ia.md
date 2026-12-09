He leído la política de uso de IA de la asignatura.

# Declaración de uso de IA · Lab 8 · E006

## Entrada 1
- **Herramienta:** GitHub Copilot en VS Code
- **Prompt (literal, copiado tal cual):**
```text
Creame:

docs/bitacora/lab8-ia.md y docs/plantillas/IA.md
```
- **Código recibido (el fragmento, o la ruta del archivo donde está):** `docs/plantillas/IA.md` y `docs/bitacora/lab8-ia.md`
- **Dónde lo usé (parte, script o pregunta):** preparación de la declaración de IA del Lab 8 y de una plantilla reutilizable.
- **Propósito (para qué lo necesitaba):** crear los dos documentos iniciales solicitados para el laboratorio.
- **Qué hace (con mis palabras):** Me ayudó a entender qué documentos debía crear y para qué servía cada uno: uno para declarar el uso de IA y otro como plantilla.
- **Evidencia de ejecución:** No aplica: son documentos Markdown y no contienen código ejecutable. Los archivos creados son `docs/plantillas/IA.md` y `docs/bitacora/lab8-ia.md`.

## Entrada 2
- **Herramienta:** GitHub Copilot en VS Code
- **Prompt (literal, copiado tal cual):**
```text
Toma esto en cuenta para futuras consultas:

Como en el Lab 7, cada evidencia lleva tu código de la lista de clase (E y tres dígitos, por ejemplo E017; no la
matrícula ni las iniciales). Lo escribes una vez en config/.env (variable ESTUDIANTE, desde el Lab 6) y los
scripts lo estampan solos de dos formas:
• En el prompt de SQL*Plus y de SQLcl (E017 SYS@FREE>, con la hora delante por SET TIME ON), mediante
login.sql en la raíz del repositorio y glogin.sql dentro del contenedor.
• En una cabecera de dos líneas al principio de cada evidencia (casos/, herramientas/ e incidentes/), que se
lee de la propia base:
Cabecera de evidencia (ejemplo)
== EVIDENCIA alumno=E017 hora=2026-11-20T09:14:02Z origen=t8/C01_entender
== EVIDENCIA contenedor=c93fa264a545 dbid=1514744796 arranque=2026-11-20T09:02:41 scn=4420110

En mi caso soy ESTUDIANTE="E006"
```
- **Código recibido (el fragmento, o la ruta del archivo donde está):** No aplica; fue una indicación de formato, no se recibió código.
- **Dónde lo usé (parte, script o pregunta):** configuración del código de alumno y preparación de evidencias del Lab 8.
- **Propósito (para qué lo necesitaba):** mantener el formato del código y de las cabeceras consistente en futuras evidencias.
- **Qué hace (con mis palabras):** Me ayudó a recordar que debía usar el código E006 y a reconocer dónde aparece: en el prompt y en la cabecera de las evidencias.
- **Evidencia de ejecución:** No aplica; fue una indicación de formato y no se recibió código ejecutable.

## Entrada 3
- **Herramienta:** GitHub Copilot en VS Code
- **Prompt (literal, copiado tal cual):**
```text
Toma esto en cuenta tambien para futuras consultas:

Todos los casos se ejecutan igual: caso8 Cnn <fase>, en orden (diap. 4). Cada fase deja su salida en
scripts/t8/salidas/ y su evidencia, con tu cabecera, en docs/bitacora/lab8/evidencia/casos/
```
- **Código recibido (el fragmento, o la ruta del archivo donde está):** No aplica; fue una indicación de flujo y rutas, no se recibió código.
- **Dónde lo usé (parte, script o pregunta):** ejecución de casos y organización de sus resultados del Lab 8.
- **Propósito (para qué lo necesitaba):** conservar el orden de ejecución y separar las salidas de las evidencias entregables.
- **Qué hace (con mis palabras):** Me ayudó a recordar el orden de ejecución de las fases y por dónde localizar las salidas y evidencias.
- **Evidencia de ejecución:** No aplica; fue una indicación de flujo y no se recibió código ejecutable.

## Entrada 4
- **Herramienta:** GitHub Copilot en VS Code
- **Prompt (literal, copiado tal cual):**
```text
haz:

docs/bitacora/lab8-ia.md empieza por «He leído la política de uso de IA de la asignatura.» Déjalo con «No
he usado IA.» o añade una entrada completa por cada uso (sección «Uso de IA en este laboratorio»).
• docs/bitacora/lab8-respuestas.md tiene las preguntas de cada caso ★, de tus dos incidentes y la reflexión.
No borres los títulos: la verificación final comprueba que están.
• scripts/t8/salidas/ ya está en .gitignore (lo añade instalar.sh). Lo que se entrega es la evidencia de
docs/bitacora/lab8/evidencia/.
```
- **Código recibido (el fragmento, o la ruta del archivo donde está):** `docs/bitacora/lab8-respuestas.md` y la regla `scripts/t8/salidas/` de `.gitignore`.
- **Dónde lo usé (parte, script o pregunta):** preparación de la declaración IA, respuestas y rutas de entrega del Lab 8.
- **Propósito (para qué lo necesitaba):** crear el esqueleto de respuestas con sus títulos y evitar versionar las salidas generadas.
- **Qué hace (con mis palabras):** Me ayudó a entender qué debía contener la bitácora y las respuestas, y a mantener separadas las rutas de salida y de evidencia.
- **Evidencia de ejecución:** No aplica: son cambios de documentación y configuración de Git, no código ejecutable. Archivos: `docs/bitacora/lab8-respuestas.md` y `.gitignore`.

## Entrada 5
- **Herramienta:** GitHub Copilot en VS Code
- **Prompt (literal, copiado tal cual):**
```text
rellename esto diciendo que me ayduaste a entender que hacer, recordar por dodne ir, correccion de eerorres, formateo de comandos que no tenian caracteres correctos y ayudarme a entedrer que hacer y como poder hacer.
```
- **Código recibido (el fragmento, o la ruta del archivo donde está):** No aplica: esta entrada describe tutoría y ayuda con comandos; no se añadió código generado por IA a los scripts.
- **Dónde lo usé (parte, script o pregunta):** Partes B y C del Lab 8 y casos de ampliación C07, C08, C10 y C11: orientación sobre las fases, diagnóstico de resultados y corrección y formato de comandos.
- **Propósito (para qué lo necesitaba):** Saber cómo avanzar en los casos, resolver errores de comandos y comprender qué hacer y cómo realizarlo.
- **Qué hace (con mis palabras):** Me ayudó a entender qué debía hacer, recordar por dónde ir, corregir errores, dar formato a comandos con caracteres incorrectos y comprender cómo realizar los pasos.
- **Evidencia de ejecución:** Evidencias de los casos en `docs/bitacora/lab8/evidencia/casos/`, incluidas `20261203T170208Z_C05_entender.txt`, `20261203T170335Z_C06_validar.txt`, `20261203T170443Z_C12_validar.txt`, `20261203T170511Z_C15_validar.txt`, `20261203T171356Z_C07_validar.txt`, `20261203T171406Z_C08_validar.txt`, `20261203T171433Z_C10_validar.txt` y `20261203T171455Z_C11_validar.txt`.

## Entrada 6
- **Herramienta:** GitHub Copilot en VS Code
- **Prompt (literal, fragmento relevante):**
```text
puedes editarme [lab8-ia.md] y poner que te pedi ayuda dese github para arreglar un PR que mostraba:

Merge remote-tracking branch 'origin/main' into conc/8-concurrencia
# Conflicts:
#	.gitignore
#	config/.env.example
#	docs/bitacora/lab7-ia.md
#	docs/bitacora/lab7-respuestas.md
#	scripts/lab7/09-verificacion-final.sh
#	... (también aparecían varios archivos de scripts/lab7 y scripts/t6)
```
- **Código recibido (el fragmento, o la ruta del archivo donde está):** El mensaje de GitHub con los conflictos del PR #22 y el resultado del merge.
- **Dónde lo usé (parte, script o pregunta):** Gestión del PR del Lab 8 en GitHub y actualización local de la rama `main`.
- **Propósito (para qué lo necesitaba):** Entender qué significaban los conflictos que impedían integrar mi rama con `main` y dejar constancia de la ayuda recibida.
- **Qué hace (con mis palabras):** En esta conversación, Copilot me explicó por qué aparecían conflictos y me orientó para actualizar `main`; su intento de preparar un espacio de trabajo local falló. La resolución efectiva la realizó Copilot SWE Agent, como explico en la entrada 7.
- **Evidencia de ejecución:** PR #22, el error de preparación del espacio de trabajo (`Could not reset index file to revision 'HEAD'`) y las salidas de Git compartidas en la conversación.

## Entrada 7
- **Herramienta:** GitHub Copilot SWE Agent
- **Prompt (literal, fragmento relevante):**
```text
Resolve the merge conflicts in this pull request
```
- **Código recibido (el fragmento, o la ruta del archivo donde está):** La rama del PR #22 (`conc/8-concurrencia`) y los conflictos al integrar `origin/main`, entre ellos `.gitignore`, `config/.env.example`, archivos de Lab 7 y scripts de `scripts/t6`.
- **Dónde lo usé (parte, script o pregunta):** Parte E del Lab 8, para hacer integrable el PR #22 con `main`.
- **Propósito (para qué lo necesitaba):** El PR estaba bloqueado porque Git no podía combinar automáticamente cambios de ambas ramas en varios archivos. Necesitaba incorporar la versión actual de `main` sin perder el trabajo del Lab 8 y dejar el PR listo para revisión.
- **Qué hace (con mis palabras):** Copilot SWE Agent comparó las versiones de ambas ramas, resolvió los conflictos conservando los cambios de las dos, comprobó que no quedaran marcadores de conflicto y pasó comprobaciones de sintaxis de shell. Después creó y publicó el merge commit `03ff362`. No pudo ejecutar las comprobaciones que requerían la base de datos y los backups, así que las verifiqué aparte con el script final.
- **Evidencia de ejecución:** Registro de la tarea de resolución del PR #22 y commit `03ff362`. El commit incluye `Co-authored-by: copilot-swe-agent[bot]`.
