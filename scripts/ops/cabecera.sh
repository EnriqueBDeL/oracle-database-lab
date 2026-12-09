#!/usr/bin/env bash
# Uso: source scripts/ops/cabecera.sh <origen>

_lab7_emit_cabecera() {
  local repo origen estudiante contenedor id bd

  repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)" || return 2
  origen="${1:-manual}"
  if [[ ! "$origen" =~ ^[^[:space:]]+$ ]]; then
    echo "El origen debe ser una sola palabra." >&2
    return 2
  fi

  [ -f "$repo/config/.env" ] || { echo "Falta config/.env." >&2; return 2; }
  estudiante="$(set -a; . "$repo/config/.env" > /dev/null 2>&1; printf '%s' "${ESTUDIANTE:-}")"
  [[ "$estudiante" =~ ^E[0-9]{3}$ ]] || {
    echo 'config/.env debe contener ESTUDIANTE="E0NN".' >&2
    return 2
  }

  command -v docker > /dev/null || { echo "No encuentro Docker." >&2; return 2; }
  contenedor="${CONT_NAME:-oralab-26ai}"
  docker ps --format '{{.Names}}' 2>/dev/null | grep -Fxq "$contenedor" || {
    echo "El contenedor $contenedor no está en marcha." >&2
    return 2
  }
  id="$(docker inspect --format '{{.Id}}' "$contenedor" 2>/dev/null | cut -c1-12)" || return 2
  [ -n "$id" ] || { echo "No puedo obtener el ID del contenedor $contenedor." >&2; return 2; }

  bd="$(printf '%s\n' \
    "SET HEADING OFF FEEDBACK OFF PAGESIZE 0 LINESIZE 300 VERIFY OFF ECHO OFF" \
    "SET TRIMSPOOL ON TRIMOUT ON" \
    "SELECT 'hora=' || TO_CHAR(SYS_EXTRACT_UTC(SYSTIMESTAMP), 'YYYY-MM-DD\"T\"HH24:MI:SS\"Z\"') || ' dbid=' || d.dbid || ' arranque=' || TO_CHAR(i.startup_time, 'YYYY-MM-DD\"T\"HH24:MI:SS') || ' scn=' || d.current_scn FROM v\$database d CROSS JOIN v\$instance i;" \
    "EXIT" |
    docker exec -i -e NLS_LANG=AMERICAN_AMERICA.AL32UTF8 "$contenedor" sqlplus -s -L / as sysdba 2> /dev/null |
    tr -d '\r' |
    awk '/^ *hora=/ { sub(/^ */, ""); print; exit }')"
  if [[ ! "$bd" =~ ^hora=([^[:space:]]+)[[:space:]]dbid=([0-9]+)[[:space:]]arranque=([^[:space:]]+)[[:space:]]scn=([0-9]+)$ ]]; then
    echo "No pude leer hora, DBID, arranque y SCN desde la base." >&2
    return 2
  fi

  printf '== EVIDENCIA alumno=%s hora=%s origen=%s\n' "$estudiante" "${BASH_REMATCH[1]}" "$origen"
  printf '== EVIDENCIA contenedor=%s dbid=%s arranque=%s scn=%s\n' \
    "$id" "${BASH_REMATCH[2]}" "${BASH_REMATCH[3]}" "${BASH_REMATCH[4]}"
}

_lab7_emit_cabecera "$@"
_lab7_cabecera_status=$?
unset -f _lab7_emit_cabecera
return "$_lab7_cabecera_status" 2> /dev/null || exit "$_lab7_cabecera_status"
