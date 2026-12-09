# Laboratorio 8 · Respuestas · E006

<!-- Responde con tus medidas y cita la evidencia propia. No uses cifras de referencia.
     Escribe con tus palabras; la guía prohíbe texto generado por IA en respuestas y postmortems. -->

## Parte B · C13 · El pago se pierde por una comisión
1. Antes del pago, las cuentas 501, 502 y 503 tenían 1000, 1000 y 0; al validar quedaron en 900, 1100 y 0, con la comisión pendiente.
   `ROLLBACK TO SAVEPOINT` deshizo solo lo posterior al punto; la consulta mostró que la transacción seguía abierta (`2.33.874`).
   Evidencia: `20261203T164807Z_C13_entender.txt`, `20261203T164826Z_C13_diagnosticar.txt` y `20261203T164836Z_C13_validar.txt`.
2. S2 ya estaba esperando a S1 y siguió esperando después del `ROLLBACK TO`; S3, que llegó después, pudo bloquear la cuenta 502 inmediatamente.
   El `UPDATE` tenía bloqueo TM `RX(3)`: `SHARE NOWAIT` falló con `ORA-00054`, mientras `ROW SHARE NOWAIT` fue compatible.
   Evidencia: `20261203T164826Z_C13_diagnosticar.txt`.

## Parte B · C01 · La transferencia de Ana no termina
1. El bloqueador era SID 217, acción `pantalla-ana`, estado `INACTIVE` durante 30 s; tres sesiones esperaban con `enq: TX - row lock contention`.
   Las tres pedían el bloqueo TX en modo `X(6)` que retenía SID 217 sobre la fila de la cuenta 1.
   Evidencia: `20261203T164916Z_C01_diagnosticar.txt`.
2. Cambiar el aislamiento o reiniciar solo una sesión que espera no libera el bloqueo de SID 217; reiniciar la instancia sería disruptivo y no evitaría que se repita.
   Se configuró `MAX_IDLE_BLOCKER_TIME=5` minutos para terminar bloqueadores inactivos; la verificación dejó cero esperas y confirmó el parámetro.
   Evidencia: `20261203T164916Z_C01_diagnosticar.txt` y `20261203T164926Z_C01_validar.txt`.

## Parte B · C02 · El lote nocturno falla con ORA-00060
1. SID 222 retenía `TX-00080016-0000030F-CE1992F3-00000000` y esperaba `TX-00050010-0000031B-CE1992F3-00000000`.
   SID 45 retenía el segundo recurso y esperaba el primero, formando el ciclo; el lote registró `ORA-00060` en L1 y L2 terminó.
   Evidencia: `20261203T165006Z_C02_diagnosticar.txt` y `20261203T165001Z_C02_entender.txt`.
2. Oracle deshizo solo la sentencia víctima, no toda la transacción; por eso quedó una transferencia sin ejecutar aunque la suma siguió en 2000.
   Corregí el procedimiento para bloquear ambas cuentas en orden fijo con `FOR UPDATE ORDER BY`; el lote terminó sin deadlock y los saldos quedaron 1010 y 990.
   Evidencia: `20261203T165024Z_C02_observar.txt` y `20261203T165021Z_C02_validar.txt`.

## Parte B · C03 · La baja de una cuenta «se queda pensando»
1. El `DELETE` esperaba en `enq: TX - row lock contention` y solicitaba `S(4)`; `ROW_WAIT_OBJ#` identificó la tabla hija `MOVIMIENTO`.
   El bloqueador era la sesión de cafetería (SID 61), que insertaba un movimiento para otra cuenta; faltaba índice en la FK `MOVIMIENTO.ID_CUENTA`.
   Evidencia: `20261203T165048Z_C03_diagnosticar.txt`.
2. Antes del índice, el `DELETE` seguía esperando a los 6 s; después de crear `IX_MOV_CUENTA`, terminó en `0,00 s`.
   Lo creé `ONLINE` para permitir DML mientras se construía; la creación tardó `0,64 s`.
   Evidencia: `20261203T165038Z_C03_entender.txt`, `20261203T165055Z_C03_solucionar.txt` y `20261203T165105Z_C03_validar.txt`.

## Parte B · C04 · Tres ingresos de 100 y el saldo solo sube 100
1. El saldo inicial era 1000; con tres ingresos de 100 se esperaba 1300, pero quedó en 1100, sin errores ni sesiones esperando.
   Cada sesión leyó 1000, calculó 1100 y escribió ese valor absoluto; las escrituras posteriores sobrescribieron los ingresos anteriores.
   Evidencia: `20261203T165121Z_C04_entender.txt` y `20261203T165124Z_C04_diagnosticar.txt`.
2. `SELECT ... FOR UPDATE` serializa la lectura y la actualización; `UPDATE saldo = saldo + :importe` hace la suma dentro de la base.
   El control optimista compara una versión y reintenta si cambió; la validación logró 1300 sin errores, aunque las operaciones se serializaron durante unos 3 s.
   Evidencia: `20261203T165135Z_C04_validar.txt`.

## Parte B · C09 · El cambio de esquema falla con ORA-00054
1. La sesión bloqueadora era SID 19 (`MODULE=L8-C09`, `ACTION=cobros`), `INACTIVE` hacía 4 s y retenía `PAGO_PENDIENTE` en modo `RX(3)`.
   `DDL_LOCK_TIMEOUT` estaba en 0, así que el `ALTER TABLE` falló de inmediato con `ORA-00054`.
   Evidencia: `20261203T165151Z_C09_diagnosticar.txt` y `20261203T165146Z_C09_entender.txt`.
2. `SKIP LOCKED` devolvió los pagos 3, 4, 5 y 6 (importes 30, 40, 50 y 60); el pago bloqueado se omitió.
   Con `DDL_LOCK_TIMEOUT=60`, el DDL esperó 5,09 s hasta que terminó el cobro. `NOWAIT` falla al instante, `WAIT n` espera por el bloqueo y `SKIP LOCKED` salta las filas ocupadas.
   Evidencia: `20261203T165159Z_C09_solucionar.txt` y `20261203T165201Z_C09_observar.txt`.

## Parte B · C14 · El cuadre de Auditoría no cuadra
1. En `READ COMMITTED`, cada sentencia obtiene una foto nueva y el informe mostró una diferencia de 500; en `SERIALIZABLE`, ambas lecturas conservaron la foto inicial y la diferencia fue 0.
   `READ ONLY` también conserva una foto para toda la transacción, pero además impide escribir.
   Evidencia: `20261203T165207Z_C14_entender.txt`, `20261203T165212Z_C14_diagnosticar.txt` y `20261203T165217Z_C14_validar.txt`.
2. El `UPDATE` dentro de `READ ONLY` falló con `ORA-01456`. Una transacción larga necesita que se conserve más undo para sus lecturas consistentes.
   Si ese undo se reutiliza antes de terminar la consulta, puede aparecer `ORA-01555`; en la prueba el `UNDO_RETENTION` era 900 s.
   Evidencia: `20261203T165212Z_C14_diagnosticar.txt` y `20261203T170209Z_C05_diagnosticar.txt`.

## Parte C · C05 · El informe de cierre falla con ORA-01555
1. El undo era `UNDO_L8`, de 10 MB, sin autoextensión, con `UNDO_RETENTION=900`. El informe falló tras 20,14 s, después de leer una fila.
   `V$UNDOSTAT` registró `MAXQUERYLEN=0` y `SSOLDERRCNT=1`.
   Evidencia: `20261203T170209Z_C05_diagnosticar.txt` y `20261203T170208Z_C05_entender.txt`.
2. El error lo sufrió el lector: necesitaba reconstruir la imagen consistente del inicio de la consulta. Los lotes lo provocaron al modificar y confirmar filas, permitiendo reutilizar el undo requerido.
   `RETENTION GUARANTEE` conserva el undo no expirado para proteger lectores, pero puede dejar sin espacio a escritores y causar `ORA-30036`.
   Evidencia: `20261203T170208Z_C05_entender.txt` y `20261203T170209Z_C05_diagnosticar.txt`.

## Parte C · C06 · La carga masiva falla con ORA-30036
1. Cuando falló, el undo era fijo de 10 MB y no tenía autoextensión; la sentencia recibió `ORA-30036` a los 0,63 s.
   En la validación, la transacción completa utilizó `USED_UBLK=5651`, equivalentes a 44,1 MB.
   Evidencia: `20261203T170331Z_C06_diagnosticar.txt`, `20261203T170326Z_C06_entender.txt` y `20261203T170335Z_C06_validar.txt`.
2. Con `COMMIT` por lotes, cada lote confirmado ya no se deshace si falla uno posterior; la carga deja de ser atómica como una sola transacción.
   Lo aceptaría si el proceso admite resultados parciales y puede reanudarse sin duplicar ni perder datos; además, los commits más frecuentes pueden perjudicar a lectores largos.
   Evidencia: `20261203T170326Z_C06_entender.txt`.

## Parte C · C12 · La base se cae con SHUTDOWN ABORT
1. Tras arrancar, la cuenta 1 quedó en 1111 porque el cambio estaba confirmado; la cuenta 2 volvió a 1000 porque su cambio a 2222 no se confirmó.
   El alert log indicó `Shutting down Oracle instance (abort)` e `Instance terminated by USER`; al arrancar registró `Completed crash recovery`.
   Evidencia: `20261203T170426Z_C12_diagnosticar.txt`, `20261203T170439Z_C12_solucionar.txt` y `20261203T170443Z_C12_validar.txt`.
2. El roll forward reaplicó redo (el alert log registró `Completed redo application of 50.55MB`); después, el undo deshizo la transacción pendiente.
   No hizo falta restaurar porque fue una caída de instancia y los ficheros de la base seguían disponibles; bastó `STARTUP` para la recuperación automática.
   Evidencia: `20261203T170439Z_C12_solucionar.txt` y `20261203T170443Z_C12_validar.txt`.

## Parte C · C15 · Borrado por error: flashback y undo
1. El SCN anotado fue `7544790`: antes del borrado había 20 movimientos, después quedaron 0 y `AS OF SCN` volvió a mostrar 20.
   Se podían consultar mientras el undo del borrado siguiera disponible; `UNDO_RETENTION` era 900 s (15 min), un objetivo y no una garantía si el espacio se reutilizaba.
   Evidencia: `20261203T170501Z_C15_provocar.txt`, `20261203T170505Z_C15_diagnosticar.txt` y `20261203T170511Z_C15_validar.txt`.
2. La carga temporal generó 124 776 bytes de redo con `TEMP_UNDO_ENABLED=FALSE` y 280 bytes con `TRUE`.
   Al cambiar a `UNDO_L8B`, los 10 segmentos de `UNDOTBS1` quedaron `OFFLINE` y los 10 de `UNDO_L8B`, `ONLINE`.
   Evidencia: `20261203T170505Z_C15_diagnosticar.txt`.

## Parte D · Incidente 1 · INC-802
- **Síntoma y medidas propias:** Las transferencias cruzadas entre las cuentas 2012 y 2013 provocaban `ORA-00060`. Antes de arreglarlo, la verificación registró un deadlock, tres errores en el lote y un saldo de 1020 en la cuenta 2012, aunque debía ser 1010. Está documentado en `20261209T172902Z_INC-802_verificar.txt`.
- **Pasos del playbook PB-8 seguidos:** En el paso 0 clasifiqué el síntoma como interbloqueo y seguí el apartado B. Usé `t8 alert 30 ORA-00060` y `t8 interbloqueo` para localizar el grafo y las sesiones implicadas.
- **Causa raíz:** Las dos sesiones bloqueaban primero una cuenta y después la otra, pero en orden contrario. Las sesiones 20 y 176 tenían bloqueos TX exclusivos cruzados y cada una esperaba la fila retenida por la otra; así se formó el ciclo del deadlock.
- **Órdenes exactas del arreglo y por qué:** Reemplacé `U8.TRANSFERIR_LOTE` para bloquear las filas de ambas cuentas en orden ascendente de `id_cuenta` (`SELECT ... ORDER BY id_cuenta FOR UPDATE`) antes de actualizar los saldos, manteniendo el `COMMIT` del procedimiento. El orden común evita que las dos sesiones adquieran los bloqueos en sentidos opuestos.
- **Verificación y archivo de evidencia con todo OK:** La verificación final no encontró `ORA-00060` ni otros errores y el saldo de la cuenta 2012 quedó en 1010. Evidencia: `20261209T172954Z_INC-802_verificar.txt`.
- **Prevención y su coste:** Mantendría un orden global de bloqueo en todas las transferencias y volvería a probar operaciones concurrentes. Esto puede hacer que alguna sesión espere, pero evita el ciclo; si aparece un deadlock, también hay que revisar la lógica y no limitarse a reintentar la operación.

## Parte D · Incidente 2 · INC-805
- **Síntoma y medidas propias:** La carga masiva fallaba con `ORA-30036`: el undo de la PDB era un tablespace fijo de 10 MB, sin autoextensión, y con `UNDO_RETENTION=900`. La verificación previa confirmó que la carga no cabía y que `AUTOEXTENSIBLE` era 0; véase `20261209T173006Z_INC-805_verificar.txt`.
- **Pasos del playbook PB-8 seguidos:** En el paso 0 clasifiqué el síntoma como falta de espacio de undo y seguí el apartado F. Consulté `t8 undo`, `t8 transacciones` y `t8 alert`; `V$UNDOSTAT` mostraba `NOSPACEERRCNT=1`. La consulta de transacciones se hizo después del fallo, cuando la transacción ya se había deshecho.
- **Causa raíz:** Una única carga modificaba muchas filas dentro de una transacción, por lo que necesitaba conservar el undo de todos esos cambios hasta terminar. El tablespace de 10 MB era fijo y no podía ampliarse cuando se agotó el espacio.
- **Órdenes exactas del arreglo y por qué:** Habilité el crecimiento del datafile con `ALTER DATABASE DATAFILE '/opt/oracle/product/26ai/dbhomeFree/dbs/undo_l8_01.dbf' AUTOEXTEND ON NEXT 50M MAXSIZE 2G;`. Así el tablespace puede aumentar cuando la carga necesita más espacio, sin dividir la transacción en commits parciales.
- **Verificación y archivo de evidencia con todo OK:** La verificación final indicó que la carga masiva cabía y que el undo podía crecer automáticamente. Después comprobé que `UNDO_L8` estaba en 60 MB y con autoextensión activa. Evidencia: `20261209T173136Z_INC-805_verificar.txt`.
- **Prevención y su coste:** Dimensionaría el undo midiendo la transacción más grande y vigilaría `V$UNDOSTAT`, además de fijar un límite de crecimiento que quepa en el almacenamiento disponible. La autoextensión consume espacio en disco y debe tener un máximo adecuado. Dividir la carga con `COMMIT` solo sería aceptable si el proceso permite resultados parciales y se asume que cambia la atomicidad y puede afectar a lectores largos.

## Reflexión

En estos casos comprobé que el undo no sirve solo para deshacer cambios: también sostiene la lectura consistente y permite consultar versiones anteriores.
Los incidentes me ayudaron a distinguir un problema del lector (`ORA-01555`), uno de espacio del escritor (`ORA-30036`) y una recuperación de instancia tras un `ABORT`.
También vi que las decisiones de diseño tienen costes: retener más undo consume espacio, y confirmar por lotes cambia la atomicidad.
Para diagnosticar, me resultó importante contrastar el síntoma con `V$UNDOSTAT`, el alert log y las verificaciones finales, en vez de asumir la causa.
