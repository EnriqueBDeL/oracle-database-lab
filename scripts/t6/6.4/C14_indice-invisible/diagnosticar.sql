-- C14 · diagnosticar · el plan real del panel y el inventario de índices de PEDIDO: ¿falta un índice o sobra uno?
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
SET LINESIZE 170
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(
  (SELECT sql_id FROM v$sql WHERE sql_text LIKE 'SELECT /*+ t6_c14_panel */%' AND ROWNUM = 1), NULL, 'TYPICAL -NOTE -HINT_REPORT'));
COLUMN index_name FORMAT A20
COLUMN columnas FORMAT A40
SELECT i.index_name, LISTAGG(c.column_name, ', ') WITHIN GROUP (ORDER BY c.column_position) AS columnas, i.distinct_keys
  FROM dba_indexes i JOIN dba_ind_columns c ON c.index_owner = i.owner AND c.index_name = i.index_name
 WHERE i.owner = 'T6' AND i.table_name = 'PEDIDO' GROUP BY i.index_name, i.distinct_keys ORDER BY 1;
COLUMN column_name FORMAT A14
SELECT column_name, num_distinct, histogram FROM dba_tab_col_statistics
 WHERE owner = 'T6' AND table_name = 'PEDIDO' AND column_name IN ('ESTADO', 'CANAL', 'FECHA_PEDIDO');
PROMPT -- Lectura: el plan puede acceder por FECHA, pero filtra ESTADO y CANAL después. Ningún índice combina los tres.
PROMPT -- Sin histograma, la estimación de ESTADO no refleja bien su distribución. El índice compuesto se prueba aparte.
PROMPT -- Propuesta: indexar (estado, canal, fecha_pedido) y cubrir IMPORTE al final para evitar visitas a la tabla.
PROMPT -- Fíjate en E-Rows frente a A-Rows: sin histograma, la estimación de ESTADO es una media.
EXIT
