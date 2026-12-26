#!/usr/bin/env bash
# Crea la firma con la que se publica la app y la guarda, junto con lo que necesita el reparto, en los
# secretos de GitHub. Nada se imprime ni entra al repositorio.
#
# Quien tenga la firma puede publicar en nombre de Koinonía, y sin ella no se puede actualizar la app
# instalada: guarda una copia de la carpeta en un lugar seguro, fuera de este computador.
#
# Uso: scripts/firma.sh crear                    crea la firma, si todavía no existe
#      scripts/firma.sh github                   guarda en GitHub la firma, google-services.json y .env.aws
#      scripts/firma.sh reparto <archivo.json>   guarda en GitHub la clave que reparte la app con Firebase
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."

CARPETA="${KOINONIA_FIRMA:-$HOME/koinonia-firma}"
FIRMA="$CARPETA/koinonia.jks"
CLAVE="$CARPETA/clave.txt"
SERVICIOS="android/app/google-services.json"

fallo() { echo "[error] $*" >&2; exit 1; }
secreto() { gh secret set "$1" >/dev/null && echo "Guardado en GitHub: $1"; }

case "${1:-}" in
  crear)
    [ ! -e "$FIRMA" ] || fallo "Ya existe $FIRMA. No se reemplaza: con otra firma la app no se podría actualizar."
    mkdir -p "$CARPETA"
    openssl rand -hex 24 | tr -d '\n' >"$CLAVE"
    keytool -genkeypair -keystore "$FIRMA" -storetype PKCS12 -alias koinonia -keyalg RSA -keysize 4096 \
      -validity 10950 -dname "CN=Koinonia, C=CO" -storepass:file "$CLAVE" -keypass:file "$CLAVE" 2>/dev/null
    echo "Firma creada en $CARPETA. Guarda una copia de esa carpeta en un lugar seguro."
    ;;
  github)
    [ -f "$FIRMA" ] && [ -f "$CLAVE" ] || fallo "Falta la firma. Ejecuta: scripts/firma.sh crear"
    [ -f "$SERVICIOS" ] || fallo "Falta $SERVICIOS. Descárgalo de la consola de Firebase."
    [ -f .env.aws ] || fallo "Falta .env.aws. Lo escribe koinonia_infra/scripts/conectar-local.sh"
    base64 -w0 "$FIRMA" | secreto KEYSTORE_BASE64
    secreto KEYSTORE_PASSWORD <"$CLAVE"
    base64 -w0 "$SERVICIOS" | secreto GOOGLE_SERVICES_BASE64
    secreto APP_ENV <.env.aws
    gh variable set FIREBASE_APP_ID --body "$(jq -r '.client[0].client_info.mobilesdk_app_id' "$SERVICIOS")"
    ;;
  reparto)
    [ -f "${2:-}" ] || fallo "Uso: $0 reparto <archivo.json>"
    jq -e --arg p "$(jq -r .project_info.project_id "$SERVICIOS")" \
      '.type == "service_account" and .project_id == $p and (.private_key | length > 0)' "$2" >/dev/null 2>&1 \
      || fallo "No es la clave de una cuenta de servicio de este proyecto."
    secreto FIREBASE_SERVICE_ACCOUNT <"$2"
    ;;
  *) fallo "Uso: $0 crear | github | reparto <archivo.json>" ;;
esac
