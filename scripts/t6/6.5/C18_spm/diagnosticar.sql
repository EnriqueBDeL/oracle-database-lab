-- C18 · diagnosticar · ¿qué cambió? El plan de hoy, el del lunes (en AWR) y la historia de las estadísticas
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
SET LINESIZE 160 SERVEROUTPUT OFF
PROMPT == ¿Sigue el cursor en memoria? Si no, el plan histórico se consulta en AWR ==
SELECT CASE WHEN COUNT(*) = 0 THEN 'Cursor no está en V$SQL; se consultan los planes históricos de AWR'
            ELSE 'Cursor(s) disponible(s) en V$SQL: ' || COUNT(*) END AS estado
  FROM v$sql WHERE sql_text LIKE 'SELECT /* t6_c18_pendientes */%' AND parsing_schema_name = 'T6_APP';
SELECT sql_id, child_number, plan_hash_value
  FROM v$sql WHERE sql_text LIKE 'SELECT /* t6_c18_pendientes */%' AND parsing_schema_name = 'T6_APP'
 ORDER BY last_active_time DESC FETCH FIRST 5 ROWS ONLY;
PROMPT == Los planes históricos que AWR conoce de este SQL ==
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_WORKLOAD_REPOSITORY(
  sql_id => (SELECT MAX(sql_id) FROM awr_pdb_sqltext
              WHERE DBMS_LOB.SUBSTR(sql_text, 50, 1) LIKE 'SELECT /* t6_c18_pendientes */%'),
  format => 'BASIC +ROWS +COST', awr_location => 'AWR_PDB'));
PROMPT == Lo que cambió: el histograma de ESTADO ha desaparecido en la recogida nocturna ==
COLUMN column_name FORMAT A12
SELECT column_name, num_distinct, histogram, TO_CHAR(last_analyzed, 'HH24:MI:SS') AS analizada
  FROM dba_tab_col_statistics WHERE owner = 'T6' AND table_name = 'PEDIDO' AND column_name = 'ESTADO';
SELECT TO_CHAR(stats_update_time, 'YYYY-MM-DD HH24:MI:SS') AS recogidas FROM dba_tab_stats_history
 WHERE owner = 'T6' AND table_name = 'PEDIDO' ORDER BY stats_update_time DESC FETCH FIRST 3 ROWS ONLY;
PROMPT -- Lectura: sin histograma, ESTADO = 'P' se estima en 1/4 de la tabla (250 000) y el optimizador prefiere
PROMPT -- recorrerla entera. Con histograma sabe que son 20 000 y usa el índice. Arreglar las estadísticas es una
PROMPT -- solución (C13); SPM es la otra: que el plan probado no se pierda aunque el entorno vuelva a cambiar.
EXIT
