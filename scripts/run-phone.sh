#!/usr/bin/env bash
# Ejecuta Koinonía en un teléfono Android conectado por USB.
#
# Una sola vez, en el teléfono: activa «Depuración USB» en las opciones de
# desarrollador y acepta el aviso al conectarlo. En Xiaomi activa también
# «Instalar vía USB».
#
# El backend debe estar corriendo: ../koinonia_backend/scripts/run-local.sh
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

CONFIG=.env
[[ -f "$CONFIG" ]] || CONFIG=.env.example
exec flutter run --dart-define-from-file="$CONFIG" "$@"
