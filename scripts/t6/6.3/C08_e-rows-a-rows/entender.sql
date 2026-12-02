-- C08 · entender · ¿cuántos clientes hay de verdad, y cuántos cree el optimizador? (la pregunta que hay que hacerse)
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
SET ECHO OFF
PROMPT == La realidad ==
SELECT COUNT(*) AS clientes_reales FROM t6.cliente WHERE ciudad = 'Ciudad42' AND comunidad = 'COM09';
SELECT MAX(n) AS max_comunidades_por_ciudad FROM (SELECT ciudad, COUNT(DISTINCT comunidad) n FROM t6.cliente GROUP BY ciudad);
PROMPT == Lo que sabe el optimizador de cada columna POR SEPARADO ==
SELECT column_name, num_distinct, histogram FROM dba_tab_col_statistics
 WHERE owner = 'T6' AND table_name = 'CLIENTE' AND column_name IN ('CIUDAD', 'COMUNIDAD');
SELECT t.num_rows, ROUND(t.num_rows / c.num_distinct / m.num_distinct, 1) AS estimacion_independiente
  FROM dba_tables t
  JOIN dba_tab_col_statistics c ON c.owner = t.owner AND c.table_name = t.table_name AND c.column_name = 'CIUDAD'
  JOIN dba_tab_col_statistics m ON m.owner = t.owner AND m.table_name = t.table_name AND m.column_name = 'COMUNIDAD'
 WHERE t.owner = 'T6' AND t.table_name = 'CLIENTE';
PROMPT -- Lectura: por independencia se estiman unos 6 clientes; son 99. El error está en suponer que las columnas son independientes.
EXIT
