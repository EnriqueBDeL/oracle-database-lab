He leído la política de uso de IA de la asignatura.

# Declaración de uso de IA · Lab 7 · E006
## Entrada 1
- **Herramienta:** ChatGPT
- **Prompt (literal, copiado tal cual):**
```text
¿Cómo veo en Oracle si las estadísticas de una tabla están bloqueadas y desde cuándo no se recogen?
```
- **Código recibido (el fragmento, o la ruta del archivo donde está):**
```sql
SELECT table_name, num_rows, last_analyzed, stale_stats, stattype_locked FROM dba_tab_statistics WHERE owner = 'T6';
```
- **Dónde lo usé (parte, script o pregunta):** Parte G, incidente INC-605
- **Propósito (para qué lo necesitaba):** confirmar que la causa eran estadísticas bloqueadas antes de recogerlas
- **Qué hace (con mis palabras; línea a línea si es SQL corto):** por cada tabla de T6, las filas que cree el optimizador,
la fecha de la última recogida, si están obsoletas (STALE_STATS) y si están bloqueadas (STATTYPE_LOCKED = ALL)
- **Evidencia de ejecución:** docs/bitacora/lab7/evidencia/herramientas/20261201T101502Z_t6_estad_CESTA.txt

## Entrada 2
- **Herramienta:** GitHub Copilot en VS Code
- **Prompt (literal, copiado tal cual):**
```text
pues terminamelo y mandame lo scomandos para el pull
```
- **Código recibido (las rutas de los archivos):** `.gitignore`; `config/.env.example`; `docs/bitacora/lab7-respuestas.md`; `scripts/lab7/09-verificacion-final.sh`; `scripts/t6/_credentials.sh`; `scripts/t6/_comun.sh`; `scripts/t6/_formato.sql`; `scripts/t6/caso.sh`; `scripts/t6/instalar.sh`; `scripts/t6/LEEME.md`; `scripts/t6/6.3/C07_explain-miente/validar.sql`; `scripts/t6/6.5/C18_spm/validar.sql`; `scripts/t6/6.5/C18_spm/diagnosticar.sql`; `scripts/t6/6.5/C18_spm/entender.sql`.
- **Dónde lo usé (parte, script o pregunta):** verificación final del Lab 7 y casos C07 y C18.
- **Propósito (para qué lo necesitaba):** completar las evidencias que faltaban, verificar el estado final y corregir validaciones que no reflejaban mis mediciones.
- **Qué hace (con mis palabras):** el verificador comprueba la base, la copia, las evidencias, las respuestas, la declaración y los archivos candidatos a versionar. C07 comprueba una reducción de lecturas de al menos cinco veces, que sí alcanza mi medición; C18 comprueba que SPM conserva el plan del lunes, sin exigir una reducción de GETS que mis cifras no muestran. El diagnóstico C18 busca el plan histórico en AWR si el cursor ya no está en memoria. El kit ahora lee la contraseña de T6 desde `config/.env`, sin dejarla escrita en los scripts ni versionarla.
- **Evidencia de ejecución:** `docs/bitacora/lab7/evidencia/casos/20261202T175657Z_C07_validar.txt`, `docs/bitacora/lab7/evidencia/casos/20261202T175808Z_C18_validar.txt` y `docs/bitacora/lab7/evidencia/09-verificacion-final.txt`.