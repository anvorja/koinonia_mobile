# Koinonía móvil

App de la comunidad para Android e iOS, hecha con Flutter. La API está en [`koinonia_backend`](https://github.com/anvorja/koinonia_backend). Cómo se compila y se prueba en iPhone sin tener un Mac: [`docs/iphone.md`](docs/iphone.md).

## Requisitos

- Flutter 3.44.1
- Un teléfono Android con «Depuración USB» activa. En Xiaomi, activa también «Instalar vía USB»
- El backend corriendo en el mismo computador: `./scripts/run-local.sh` en `koinonia_backend`

## Ejecutar en el teléfono

```bash
flutter pub get
./scripts/run-phone.sh
```

El script conecta el teléfono con el backend (8080) y con Keycloak (8180) por el cable. Si lo desconectas, la app se queda sin servidor. Con varios dispositivos conectados, elige uno: `./scripts/run-phone.sh -d <id>`.

Para usar la API publicada en AWS, sin backend en el computador: `./scripts/run-phone.sh --aws`. Así la app sigue funcionando sin el cable. Lee `.env.aws`, que crea `scripts/conectar-local.sh` de `koinonia_infra`.

Los usuarios de prueba, dónde están sus claves y cómo obtener el código del segundo factor están en el [README del backend](https://github.com/anvorja/koinonia_backend#usuarios-de-prueba).

## Configuración

Las direcciones se fijan al compilar. `run-phone.sh` usa `.env` si existe y, si no, `.env.example`:

| Variable | Para qué sirve |
|---|---|
| `BACKEND_URL` | Dirección de la API |
| `IDENTITY_ISSUER` | Proveedor de identidad |
| `IDENTITY_CLIENT_ID` | Cliente público de la app |
| `MAP_URL` | Sitio con los archivos del mapa. Si falta, es `BACKEND_URL`, como en AWS |

Son direcciones, no secretos: lo que se compila dentro de una app lo puede leer quien la tenga. Fuera de depuración solo se aceptan direcciones `https`.

### Mapa

«Cerca de Ti» dibuja el mapa con `maplibre_gl` y los mismos archivos que la web (`/mapas`), servidos desde nuestro sitio. La app no pide permiso de ubicación. Para verlo con el backend local, descarga el mapa con `koinonia_infra/scripts/mapa.sh` y deja la web corriendo con `pnpm dev`.

## Reparto al piloto

Cada rama `release/*` compila la app firmada, contra el servidor de AWS, y Firebase App Distribution la envía al grupo `piloto` (`.github/workflows/cd.yml`). Antes de crear la rama, escribe en `NOVEDADES.md` lo que cambió: es lo que leen quienes la reciben. GitHub numera desde 200. Las pruebas por cable usan un `--build-number` mayor que el instalado y menor que el del próximo envío: Android no instala un número menor encima de uno mayor.

```bash
scripts/firma.sh crear                    # una sola vez: crea la firma en ~/koinonia-firma
scripts/firma.sh github                   # guarda en GitHub la firma, google-services.json y .env.aws
scripts/firma.sh reparto <archivo.json>   # guarda en GitHub la clave que reparte la app
```

Guarda una copia de `~/koinonia-firma` en un lugar seguro, fuera de este computador. Sin esa firma no se puede actualizar la app ya instalada, y quien la tenga puede publicar en nombre de Koinonía.

## Estructura

```text
lib/
  app/        navegación y arranque
  core/       red, errores, fechas, tema y widgets comunes
  features/   una carpeta por funcionalidad
    <nombre>/
      data/           API y almacenamiento
      domain/         entidades y contratos
      presentation/   páginas, widgets, controladores y providers
```

`presentation` no usa `data`, salvo en los providers, y `domain` no usa a ninguna de las dos. Lo verifica `test/architecture_test.dart`.

- **Ingreso:** abre el navegador del sistema con PKCE, así que la app nunca ve la clave. Los tokens se guardan cifrados en el teléfono.
- **Permisos:** los decide el servidor. La app solo elige qué mostrar.
- **Tema:** claro, oscuro o el del dispositivo. La elección se guarda solo en ese teléfono.

## Antes de abrir un PR

```bash
dart format lib test
flutter analyze
flutter test
```

La CI repite estas revisiones, busca secretos y compila el APK de depuración. Las ramas salen de `develop` (`feature/...`) y vuelven con un PR. `intl` se actualiza junto con Flutter, porque el SDK exige una versión exacta.
