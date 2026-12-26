#!/usr/bin/env bash
# Ejecuta Koinonía en un teléfono Android conectado por USB.
#
# Una sola vez, en el teléfono: activa «Depuración USB» en las opciones de
# desarrollador y acepta el aviso al conectarlo. En Xiaomi activa también
# «Instalar vía USB».
#
# El backend debe estar corriendo: ../koinonia_backend/scripts/run-local.sh
# Con --cognito usa el ingreso de AWS en lugar de Keycloak; el backend también
# debe iniciarse con --cognito.
# Con --aws usa la API publicada: no necesita el backend de este PC, y la app
# sigue funcionando sin el cable.
# `adb reverse` hace que el localhost del teléfono sea el de este PC.
set -euo pipefail
cd "$(dirname "$0")/.."

ADB="${ANDROID_HOME:-$HOME/Android/Sdk}/platform-tools/adb"
if [[ "$("$ADB" get-state 2>/dev/null || true)" != "device" ]]; then
  echo "No hay un único teléfono listo. Revisa el cable y el permiso:" >&2
  "$ADB" devices >&2
  exit 1
fi

"$ADB" reverse tcp:8080 tcp:8080 >/dev/null # backend
"$ADB" reverse tcp:8180 tcp:8180 >/dev/null # Keycloak
"$ADB" reverse tcp:5173 tcp:5173 >/dev/null # web, por el mapa

CONFIG=.env
[[ -f "$CONFIG" ]] || CONFIG=.env.example
if [[ "${1:-}" == "--cognito" ]]; then
  shift
  CONFIG=.env.cognito
  [[ -f "$CONFIG" ]] || { echo "Falta $CONFIG. Créalo con ../koinonia_infra/scripts/levantar-todo.sh" >&2; exit 1; }
elif [[ "${1:-}" == "--aws" ]]; then
  shift
  CONFIG=.env.aws
  [[ -f "$CONFIG" ]] || { echo "Falta $CONFIG. Créalo con ../koinonia_infra/scripts/conectar-local.sh" >&2; exit 1; }
fi
exec flutter run --dart-define-from-file="$CONFIG" "$@"
