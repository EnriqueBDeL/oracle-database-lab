#!/usr/bin/env bash
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"

CONT="${CONT_NAME:-oralab-26ai}"
EVID="docs/bitacora/lab7/evidencia"
fallos=0

ok() { printf '  [OK]    %s\n' "$1"; }
fallo() { printf '  [FALLO] %s\n' "$1"; fallos=$((fallos + 1)); }

echo "== Base de datos =="
if ! command -v docker >/dev/null 2>&1; then
  fallo "docker no está disponible"
elif ! docker ps --format '{{.Names}}' 2>/dev/null | grep -Fxq "$CONT"; then
  fallo "el contenedor $CONT no está en marcha"
else
  db=$(docker exec -i "$CONT" sqlplus -s -L / as sysdba <<'SQL' 2>&1
SET HEADING OFF FEEDBACK OFF PAGESIZE 0
WHENEVER SQLERROR EXIT FAILURE
WHENEVER OSERROR EXIT FAILURE
SELECT 'db=' || open_mode || '/' || log_mode FROM v$database;
SELECT 'pdb=' || open_mode || '/' || restricted FROM v$pdbs WHERE name = 'FREEPDB1';
SELECT 'optimizer_spfile=' || COUNT(*) FROM v$spparameter
 WHERE con_id = (SELECT con_id FROM v$pdbs WHERE name = 'FREEPDB1')
   AND name LIKE 'optimizer%' AND isspecified = 'TRUE';
ALTER SESSION SET CONTAINER = FREEPDB1;
SELECT 'users=' || COUNT(*) FROM dba_users WHERE username IN ('T6', 'T6_APP');
SELECT 'objects=' || COUNT(*) FROM dba_objects WHERE owner = 'T6';
SELECT 'invalid=' || COUNT(*) FROM dba_objects WHERE owner = 'T6' AND status = 'INVALID';
SELECT 'traces=' || COUNT(*) FROM dba_enabled_traces;
SELECT 'session_traces=' || COUNT(*) FROM v$session WHERE sql_trace = 'ENABLED';
SELECT 'optimizer_nondefault=' || COUNT(*) FROM v$parameter
 WHERE name LIKE 'optimizer%' AND isdefault = 'FALSE';
SELECT 'fra=' || ROUND(100 * space_used / NULLIF(space_limit, 0), 1) FROM v$recovery_file_dest;
EXIT
SQL
  )
  db_status=$?
  db_value() { printf '%s\n' "$db" | tr -d '\r' | sed -n "s/^$1=//p" | head -n 1 | tr -d '[:space:]'; }
  if [ "$db_status" -ne 0 ] || printf '%s' "$db" | grep -qE 'ORA-[0-9]+'; then
    fallo "no se pudieron consultar las comprobaciones Oracle"
  else
    [ "$(db_value db)" = "READWRITE/ARCHIVELOG" ] && ok "CDB abierta en ARCHIVELOG" || fallo "CDB no está READ WRITE/ARCHIVELOG"
    [ "$(db_value pdb)" = "READWRITE/NO" ] && ok "FREEPDB1 abierta sin RESTRICTED" || fallo "FREEPDB1 no está abierta sin RESTRICTED"
    [ "$(db_value users)" = "2" ] && ok "T6 y T6_APP existen" || fallo "faltan usuarios del banco T6"
    [ "$(db_value objects)" -ge 25 ] 2>/dev/null && ok "banco T6 presente" || fallo "faltan objetos del banco T6"
    [ "$(db_value invalid)" = "0" ] && ok "sin objetos T6 inválidos" || fallo "hay objetos T6 inválidos"
    [ "$(db_value traces)" = "0" ] && [ "$(db_value session_traces)" = "0" ] && ok "sin trazas activas" || fallo "hay trazas activas"
    [ "$(db_value optimizer_spfile)" = "0" ] && [ "$(db_value optimizer_nondefault)" = "0" ] && ok "sin parámetros optimizer cambiados en la PDB" || fallo "hay parámetros optimizer cambiados en la PDB"
    fra="$(db_value fra)"
    if [ -n "$fra" ] && awk -v n="$fra" 'BEGIN { exit !(n < 80) }'; then ok "FRA al ${fra}% (menos del 80%)"; else fallo "FRA al ${fra:-desconocido}% (debe estar por debajo del 80%)"; fi
  fi
fi

echo "== Copia de inicio =="
backup_root="${LAB7_BACKUP_DIR:-backups}"
shopt -s nullglob
backups=("$backup_root"/*_lab7-inicio)
backup_ok=0
for backup in "${backups[@]}"; do
  if [ -s "$backup/SHA256SUMS" ] && (cd "$backup" && sha256sum -c --quiet SHA256SUMS); then
    ok "copia íntegra: $backup"
    backup_ok=1
    break
  fi
done
[ "$backup_ok" -eq 1 ] || fallo "no hay una copia *_lab7-inicio íntegra en $backup_root"

echo "== Casos evaluables: seis fases con evidencia E006 =="
casos=(C01 C03 C04 C07 C08 C12 C13 C14 C17 C18)
fases=(provocar entender diagnosticar solucionar validar observar)
case_fallos=0
for caso in "${casos[@]}"; do
  for fase in "${fases[@]}"; do
    encontrados=("$EVID/casos/"*"_${caso}_${fase}.txt")
    valido=0
    for archivo in "${encontrados[@]}"; do
      if grep -Fq '== EVIDENCIA alumno=E006 ' "$archivo" &&
         grep -Fq "origen=t6/${caso}_${fase}" "$archivo"; then
        valido=1
        break
      fi
    done
    if [ "$valido" -ne 1 ]; then
      fallo "falta evidencia con cabecera para ${caso}_${fase}"
      case_fallos=$((case_fallos + 1))
    fi
  done
done
[ "$case_fallos" -eq 0 ] && ok "60 fases de los diez casos ★ tienen evidencia E006"

echo "== Incidentes y respuestas =="
for incidente in INC-605 INC-609 INC-610; do
  romper=("$EVID/incidentes/"*"_${incidente}_romper.txt")
  verificaciones=("$EVID/incidentes/"*"_${incidente}_verificar.txt")
  if [ "${#romper[@]}" -eq 0 ] || [ "${#verificaciones[@]}" -eq 0 ]; then
    fallo "faltan evidencias de $incidente"
    continue
  fi
  ultima=$(printf '%s\n' "${verificaciones[@]}" | LC_ALL=C sort | tail -n 1)
  if grep -Fq '== EVIDENCIA alumno=E006 ' "$ultima" &&
     ! grep -q '^FALLO' "$ultima" && grep -q '^OK' "$ultima"; then
    ok "$incidente: romper y última verificación sin fallos"
  else
    fallo "$incidente: falta evidencia romper o la última verificación no está en OK"
  fi
done

respuestas="docs/bitacora/lab7-respuestas.md"
ia="docs/bitacora/lab7-ia.md"
if [ -f "$respuestas" ] && grep -Fq 'Respuestas · E006' "$respuestas" &&
   grep -Fq 'INC-605' "$respuestas" && grep -Fq 'INC-609' "$respuestas" &&
   grep -Fq 'INC-610' "$respuestas" && grep -Fq '## Parte H' "$respuestas"; then
  ok "respuestas E006, tres incidentes y reflexión presentes"
else
  fallo "faltan respuestas, incidentes o reflexión en $respuestas"
fi
if [ -f "$ia" ] && grep -Fq 'He leído la política' "$ia" &&
   grep -Fq 'Herramienta:** GitHub Copilot' "$ia"; then
  ok "declaración de IA incluye política y uso de Copilot"
else
  fallo "falta la política o la declaración de uso de Copilot en $ia"
fi

echo "== Archivos candidatos a versionar =="
if ! command -v git >/dev/null 2>&1; then
  fallo "git no está disponible para comprobar el índice"
else
  candidatos=$(
    {
      git ls-files --cached
      git ls-files --others --exclude-standard
    } | LC_ALL=C sort -u
  )
  prohibidos=$(printf '%s\n' "$candidatos" | grep -E '(^|/)config/\.env$|(^|/)backups/|(^|/)scripts/t6/salidas/|(^|/)\.claude/|(^|/)\.cursor/|(^|/)(CLAUDE\.md|AGENTS\.md)$|\.(dbf|ctl|arc|trc|prf)$' || true)
  if [ -n "$prohibidos" ]; then
    fallo "hay rutas prohibidas entre los archivos candidatos: $prohibidos"
  else
    ok "sin .env, backups, salidas ni ficheros de base prohibidos entre los archivos candidatos"
  fi
  marcadores=$(grep -RInE 'contentReference|oaicite|utm_source=chatgpt\.com' . \
    --exclude-dir=.git --exclude-dir=backups --exclude-dir=salidas \
    --exclude=.env --exclude=09-verificacion-final.sh --exclude=autoria.py 2>/dev/null || true)
  if [ -n "$marcadores" ]; then
    fallo "hay marcadores no permitidos en archivos versionados"
  else
    ok "sin marcadores no permitidos en archivos candidatos"
  fi
fi

echo
if [ "$fallos" -eq 0 ]; then
  echo "RESULTADO: TODO OK. Lab 7 listo para revisión."
else
  echo "RESULTADO: $fallos FALLO(S). Corrige antes de abrir el pull request."
fi
exit "$fallos"
