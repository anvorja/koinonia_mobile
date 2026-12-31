# Koinonía en iPhone

## Cómo se prueba sin tener un Mac ni un iPhone

Compilar para iPhone exige macOS y Xcode. Lo hace un Mac de GitHub, gratis porque el repositorio es público.

| Para qué | Dónde se abre | Archivo |
| --- | --- | --- |
| Prueba rápida, iPhone simulado | Appetize | `.zip` con `Runner.app`, de `flutter build ios --simulator --debug` |
| Prueba final, iPhone real | AWS Device Farm | `.ipa`, de `flutter build ios --release --no-codesign` |

Los dos archivos no se pueden intercambiar. El flujo `.github/workflows/iphone.yml` compila los dos. El primero
lo abre en un iPhone simulado, recorre las páginas públicas y toma fotos. Los archivos se guardan cifrados: solo los abre quien tiene
la llave de `.github/iphone-prueba.crt`, que no está en el repositorio.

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
En AWS Device Farm, con un iPhone 18 Pro Max y iOS 27.0, el usuario confirmó que funcionó. En sus fotos se ven el icono,
el inicio en oscuro, la apariencia, el ingreso con una cuenta de secretaría, el perfil, el himnario y el mapa de «Cerca de
Ti». AWS aceptó el archivo sin firma y la puso él mismo.

Cómo repetirla:
1. Device Farm solo existe en Oregón (us-west-2). Usar una cuenta de AWS distinta de la de Koinonía: en esa pide activar
   características que no se pueden deshacer.
2. Crear un proyecto y, en «Remote access», una sesión con un iPhone «Physical», no «Simulator».
3. En «Select applications», subir el `.ipa`.
4. Al terminar, pulsar «Stop session». Hay 1.000 minutos gratis, una sola vez; después cobra por minuto.

## Lo que falta
- Ver si los avisos y el ingreso con huella o rostro funcionan: AWS quita permisos especiales al firmar.
- Avisos al celular: hay que registrar la app de iPhone en Firebase, con una cuenta de desarrollador de Apple.
- Publicar en TestFlight o App Store también exige esa cuenta.
