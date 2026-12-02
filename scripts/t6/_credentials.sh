load_t6_app_password() {
  local repo="$1"
  if [ -z "${T6_APP_PWD:-}" ] && [ -f "$repo/config/.env" ]; then
    T6_APP_PWD=$(
      set -a
      . "$repo/config/.env" > /dev/null 2>&1
      printf '%s' "${T6_APP_PWD:-}"
    )
  fi
  if [ -z "${T6_APP_PWD:-}" ]; then
    printf 'Falta T6_APP_PWD en config/.env; no se muestra ni se versiona la contraseña.\n' >&2
    return 2
  fi
}
