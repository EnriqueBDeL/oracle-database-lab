#!/usr/bin/env bash
# Uso: bash scripts/ops/alumno.sh desde cualquier directorio del repositorio.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$REPO"

[ -f config/.env ] || { echo "Falta config/.env." >&2; exit 2; }
ESTUDIANTE="$(set -a; . config/.env > /dev/null 2>&1; printf '%s' "${ESTUDIANTE:-}")"
[[ "$ESTUDIANTE" =~ ^E[0-9]{3}$ ]] || {
  echo 'config/.env debe contener ESTUDIANTE="E0NN" (E y tres dígitos).' >&2
  exit 2
}

source scripts/deployment/env/00-config.sh
command -v docker > /dev/null || { echo "No encuentro Docker." >&2; exit 2; }
docker ps --format '{{.Names}}' 2>/dev/null | grep -Fxq "$CONT_NAME" || {
  echo "El contenedor $CONT_NAME no está en marcha: docker start $CONT_NAME" >&2
  exit 2
}

GLOGIN="$(docker exec "$CONT_NAME" printenv ORACLE_HOME 2> /dev/null)/sqlplus/admin/glogin.sql"
docker exec "$CONT_NAME" test -f "$GLOGIN" || {
  echo "No encuentro glogin.sql en el contenedor $CONT_NAME: $GLOGIN" >&2
  exit 2
}

tmp="$(mktemp "$REPO/.login.sql.XXXXXX")"
trap 'rm -f "$tmp"' EXIT
if [ -f login.sql ]; then
  awk '
    $0 == "-- BEGIN LAB7 STUDENT PROMPT" { skip=1; next }
    $0 == "-- END LAB7 STUDENT PROMPT" { skip=0; next }
    !skip { print }
  ' login.sql > "$tmp"
fi
cat >> "$tmp" <<SQL
-- BEGIN LAB7 STUDENT PROMPT
DEFINE ESTUDIANTE = $ESTUDIANTE
SET TIME ON
SET SQLPROMPT "$ESTUDIANTE _USER'@'_CONNECT_IDENTIFIER> "
-- END LAB7 STUDENT PROMPT
SQL
chmod 644 "$tmp"
mv "$tmp" login.sql
trap - EXIT

docker exec -i -e ESTUDIANTE="$ESTUDIANTE" "$CONT_NAME" bash -s <<'CONTAINER'
set -euo pipefail
file="$ORACLE_HOME/sqlplus/admin/glogin.sql"
[ -f "$file" ] || { echo "No encuentro $file" >&2; exit 2; }
tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
awk '
  $0 == "-- BEGIN LAB7 STUDENT PROMPT" { skip=1; next }
  $0 == "-- END LAB7 STUDENT PROMPT" { skip=0; next }
  !skip { print }
' "$file" > "$tmp"
cat >> "$tmp" <<SQL
-- BEGIN LAB7 STUDENT PROMPT
DEFINE ESTUDIANTE = $ESTUDIANTE
SET TIME ON
SET SQLPROMPT "$ESTUDIANTE _USER'@'_CONNECT_IDENTIFIER> "
-- END LAB7 STUDENT PROMPT
SQL
cat "$tmp" > "$file"
CONTAINER

grep -q "^DEFINE ESTUDIANTE = $ESTUDIANTE$" login.sql
docker exec "$CONT_NAME" grep -q "^DEFINE ESTUDIANTE = $ESTUDIANTE$" "$GLOGIN"
echo "[OK] ESTUDIANTE=$ESTUDIANTE"
echo "[OK] login.sql de SQLcl actualizado en la raíz del repositorio"
echo "[OK] glogin.sql de SQL*Plus actualizado en el contenedor $CONT_NAME"
echo "Cabecera que llevarán las evidencias:"
source "$REPO/scripts/ops/cabecera.sh" "ops/alumno"
