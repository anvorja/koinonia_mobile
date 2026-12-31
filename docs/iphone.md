# Koinonía en iPhone

## Cómo se prueba sin tener un Mac ni un iPhone

Compilar para iPhone exige macOS y Xcode. Lo hace un Mac de GitHub, gratis porque el repositorio es público.

| Para qué | Dónde se abre | Archivo |
| --- | --- | --- |
| Prueba rápida, iPhone simulado | Appetize | `.zip` con `Runner.app`, de `flutter build ios --simulator --debug` |
| Prueba final, iPhone real | AWS Device Farm | `.ipa`, de `flutter build ios --release --no-codesign` |

Los dos archivos no se pueden intercambiar. El flujo `.github/workflows/iphone.yml` compila los dos. Además abre el
primero en un iPhone simulado, recorre las páginas públicas y toma fotos. Los archivos se guardan cifrados: solo los
abre quien tiene la llave de `.github/iphone-prueba.crt`, que no está en el repositorio.

La app pide iOS 15.5 o más nuevo, por el mapa.

## La pantalla blanca del 30 de diciembre de 2026

**Qué se veía.** En Appetize la app se instalaba y seguía abierta, pero la pantalla quedaba en blanco. El registro no
mostraba ningún error. En el iPhone simulado de GitHub la misma compilación abría bien.

**La causa.** El archivo que se entregaba no era la app. El flujo hacía esto:

1. Compilaba la app y la abría. Aquí funcionaba.
2. Corría el recorrido automático con `flutter test`, que **compila otra app en la misma carpeta**: una de prueba, que
   espera órdenes del computador que la maneja.
3. Guardaba lo que hubiera en esa carpeta. Ya no era la app, sino la de prueba, que sola no dibuja nada.

**Cómo se encontró.** Una versión de diagnóstico sí abrió. Era del mismo código, pero pesaba 74 MB en lugar de 58. Al
mirar por dentro (`kernel_blob.bin`), los dos archivos que fallaban contenían `recorrido_test` y el que abría, no.

**Lo que se pensó antes y no era.** Primero, que tardaba en abrir. Después, que pedía datos antes de que el iPhone
estuviera listo; por eso se agregó `StartGate`. No era la causa. Se conserva porque muestra algo desde el primer momento
y ofrece «Reintentar» si el teléfono no entrega lo que guarda.

**La solución.**
- La app se guarda antes del recorrido.
- El flujo se detiene si el archivo contiene `recorrido_test`.
- El usuario confirmó en Appetize que `koinonia-appetize.zip` abre (iPhone 17 Pro, iOS 26.5).

**La lección.** Probar el mismo archivo que se entrega, no otro compilado antes o después.

El `.ipa` nunca tuvo este problema: ese flujo no corre el recorrido.

## Al probar en Appetize
- Apagar «Network Logs» y «Debug Logs» antes de ingresar: graban lo que la app envía, y puede incluir la contraseña.
- Usar solo cuentas de prueba, nunca la del superadministrador. La app habla con el servidor de verdad.

## Prueba en un iPhone real, 30 de diciembre de 2026
En AWS Device Farm, con un iPhone 18 Pro Max y iOS 27.0, el usuario confirmó que funcionó. En sus fotos se ven el
icono, el inicio en oscuro, la apariencia, el ingreso con una cuenta de secretaría, el perfil, el himnario y el mapa
de «Cerca de Ti». AWS aceptó el archivo sin firma y la puso él mismo.

No se probó el ingreso con rostro o huella, ni los avisos al celular.

## Paso a paso en AWS Device Farm

### Antes de empezar
- **La cuenta.** Una distinta de la de Koinonía. En esa, AWS pide activar «características avanzadas»: no se puede
  deshacer y elimina los límites de gasto. Si otra cuenta también lo pide, no activarlo.
- **El archivo.** El `.ipa`, no el `.zip` de Appetize. Sale del trabajo «Archivo para un iPhone real» del flujo
  `iphone.yml`, cifrado. Se abre con la llave que está fuera del repositorio:

      openssl smime -decrypt -binary -inform DER -in koinonia.ipa.enc -inkey <llave> -out koinonia.ipa

- **La cuenta de Koinonía para ingresar.** Una de prueba, mejor de miembro. Nunca la del superadministrador.

### 1. Crear el proyecto (una sola vez)
1. Entrar a la consola de AWS y elegir la región **Oregón (us-west-2)**. Device Farm solo existe ahí.
2. Buscar **Device Farm** y abrir **Mobile Device Testing → Projects**.
3. Crear un proyecto. En **Project Name** se escribió `Koinonia iPhone`.
4. Dejar vacío todo lo demás: VPC, Subnets, Security Groups, Execution role y Environment variables.

### 2. Crear la sesión
1. En el proyecto, abrir **Remote access** y pulsar **Create remote access session**. «Create run» es para pruebas
   automáticas y no se usa.
2. En **Choose a device**, buscar `iphone` y elegir uno con estas tres condiciones:

   | Columna | Valor |
   | --- | --- |
   | Status | Available |
   | OS | 15.5 o más nuevo |
   | Device type | **Physical**. Los «Simulator» o «Virtual» no aceptan este archivo |

   Se usó un Apple iPhone 18 Pro Max con iOS 27.0.
3. En **Session name** se escribió `Prueba 1`.
4. Abrir **Select applications (optional)** y subir el `.ipa`. No hace falta firmarlo: AWS pone su propia firma.
5. Dejar vacíos Device Proxy, Appium server version y Tags.
6. Confirmar. Pasa por «Finding available device», «Preparing device» y «Connecting to device». Tardó unos dos minutos.

### 3. Probar
1. Abrir el icono de Koinonía. Si no está, usar **Install app** en el menú de la izquierda y elegir el `.ipa`.
2. Revisar que abra y cargue los encuentros; ingresar; abrir «Cerca de Ti» y mover el mapa; abrir el himnario; cambiar
   entre claro y oscuro; cerrar sesión e ingresar de nuevo.

### 4. Terminar
1. En Koinonía, **Perfil → Cerrar sesión**.
2. En AWS, pulsar **Stop session** y esperar a que diga que terminó. Cerrar la pestaña puede no detenerla.
3. En la lista de sesiones pasa por «Stopping» mientras AWS limpia el teléfono. Hasta que cambie, no deja borrar el
   proyecto: responde «An active test is currently in progress». Basta esperar y recargar.

### Cuánto cuesta
- Los primeros 1.000 minutos son gratis, una sola vez por cuenta. Después, 0,17 dólares por minuto (diciembre de 2026).
- Cuentan desde que se prepara el teléfono hasta que se limpia. Cada sesión dura 150 minutos como máximo.
- No comprar **Device slots** ni planes «unmetered»: se pagan cada mes.
- El proyecto puede quedarse creado. Lo que consume son las sesiones abiertas.

### Cuidados
- Es un teléfono compartido y AWS puede guardar video de la sesión: no mostrar datos de personas reales.
- Al firmar de nuevo, AWS quita permisos especiales: los avisos al celular no se pueden probar así.

## Lo que falta
- Ver si los avisos y el ingreso con huella o rostro funcionan: AWS quita permisos especiales al firmar.
- Avisos al celular: hay que registrar la app de iPhone en Firebase, con una cuenta de desarrollador de Apple.
- Publicar en TestFlight o App Store también exige esa cuenta.
