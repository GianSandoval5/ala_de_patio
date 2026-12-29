<!-- mobile-factory:hero -->
<div align="center">
  <img src="docs/media/icono.png" width="92" alt="Un turtupilín sobre una rama">
  <h1>Ala de Patio</h1>
  <p><strong>Una libreta para las aves que vuelven a tu ventana.</strong></p>
  <a href="https://github.com/GianSandoval5/ala_de_patio/actions/workflows/ci.yml"><img src="https://github.com/GianSandoval5/ala_de_patio/actions/workflows/ci.yml/badge.svg?branch=main" alt="Estado de Flutter CI"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/licencia-MIT-143f3e?style=flat-square" alt="MIT"></a>
  <a href="https://docs.flutter.dev/release/archive"><img src="https://img.shields.io/badge/Flutter-3.50.3-176883?style=flat-square" alt="Flutter 3.50.3"></a>
  <a href="https://github.com/GianSandoval5/MobileLab/releases/tag/v1.1.0"><img src="https://img.shields.io/badge/MobileLab-1.1.0-e99a52?style=flat-square" alt="MobileLab 1.1.0"></a>
  <p><a href="#recorrido">Recorrido</a> · <a href="#inicio">Instalación</a> · <a href="#datos">Datos</a> · <a href="#calidad">Pruebas</a> · <a href="#arquitectura">Arquitectura</a> · <a href="#ruta">Hoja de ruta</a></p>
  <img src="docs/media/portada.jpg" width="900" alt="Ilustración editorial de Ala de Patio y su pantalla de observación">
</div>

Ves dos cuculíes en la rama, luego cinco y después tres. ¿Anotas diez? Varias podrían ser las mismas. **Ala de Patio conserva los tres registros y muestra cinco como máximo simultáneo**. Si corriges o eliminas el grupo de cinco, el máximo vuelve a tres.

Esta libreta de observación en un punto fijo sirve para practicar, revisar anotaciones y comparar visitas. Las especies son etiquetas manuales. Solo se incluyen datos sintéticos.

<a id="recorrido"></a>
## Del primer vistazo al resumen

| Libreta | Observación | Registro | Comparación |
|:--:|:--:|:--:|:--:|
| ![Cuatro salidas de demostración](docs/media/libreta.png) | ![Máximos de tres especies](docs/media/campo.png) | ![Registro de un chilalo](docs/media/registro.png) | ![Especies registradas en dos visitas](docs/media/comparar.png) |

Capturas reales del árbol de widgets renderizado por Flutter Test a 412 × 915 píxeles lógicos, con la [semilla](mobilelab/seeds/visits.json) en un repositorio de prueba. La portada es una ilustración generada con una captura como referencia.

1. **Libreta.** Filtra las salidas abiertas o cerradas. Actualiza desde MobileLab o reintenta la carga si el servicio no está disponible.
2. **Nueva salida.** Usa un alias del lugar y elige jardín, balcón, parque o humedal. Puedes reutilizar un punto anterior o editarlo mientras la salida esté abierta.
3. **Observación.** Abre «Patio del sol» en curso. Busca la cuculí con máximo cinco. El botón + junto a la especie prepara otro registro con ese nombre.
4. **Avistamiento.** Elige o escribe la especie, indica de 1 a 999 aves visibles juntas y añade una nota opcional. Si la escritura falla, conserva el formulario abierto y vuelve a guardar. Puedes corregir y quitar registros individuales.
5. **Resumen.** Cierra la salida, incluso si no viste aves. Copia el resumen sin las notas, reabre para corregirlo o elimina la salida con confirmación.
6. **Comparación.** Abre dos salidas cerradas del mismo lugar y ambiente. La tabla separa los máximos, las especies comunes y las registradas en una sola visita. Una raya indica falta de registro. No demuestra ausencia ni un cambio de población.

<a id="inicio"></a>
## Instalación desde cero

| Herramienta | Versión usada en la entrega |
| --- | --- |
| [Flutter estable](https://docs.flutter.dev/release/archive) · Dart | 3.50.3 · 3.14.3 |
| [Material UI](https://pub.dev/packages/material_ui/versions/1.13.0) · [HTTP](https://pub.dev/packages/http/versions/1.6.0) | 1.13.0 · 1.6.0 |
| [Android](https://docs.flutter.dev/deployment/android) | JDK 17, SDK 36, Build Tools 36.0.0, NDK 28.2.13676358 |
| Datos | MobileLab CLI 1.1.0, SQLite en el ordenador |
| Automatización | Python 3.10 o superior, Flutter Test y Git |

Abre una terminal en la carpeta donde guardas tus proyectos y clona el repositorio. Ejecuta el resto de los comandos en la raíz del proyecto, donde está [pubspec.yaml](pubspec.yaml). La primera instalación requiere internet. Usa Android Studio para el emulador o un teléfono con depuración USB. iOS requiere macOS con Xcode. Consulta [pubspec.lock](pubspec.lock) para reproducir las dependencias.

```sh
git clone https://github.com/GianSandoval5/ala_de_patio.git
cd ala_de_patio
flutter doctor -v
flutter pub get
flutter devices
```

### Terminal 1 · MobileLab

Continúa en la misma terminal, en la raíz de `ala_de_patio`.

Descarga el CLI desde [Releases 1.1.0](https://github.com/GianSandoval5/MobileLab/releases/tag/v1.1.0). Compara su SHA-256 con la suma de tu plataforma antes de ejecutarlo. En macOS usa `shasum -a 256` y en Windows `Get-FileHash -Algorithm SHA256`. Coloca el ejecutable como `mobilelab` o `mobilelab.exe` en el PATH.

Ejemplo reproducible para Linux x86-64 con Bash, curl y sha256sum.

```bash
set -e
tmp="$(mktemp -d)"
mkdir -p "$HOME/.local/bin"
curl -fLsS https://github.com/GianSandoval5/MobileLab/releases/download/v1.1.0/mobilelab-linux-amd64 -o "$tmp/mobilelab"
echo "263305e2a0168d01af3334b5a62029e85bf0b319c20d343b35f4b3573459f953  $tmp/mobilelab" | sha256sum -c -
install -m 755 "$tmp/mobilelab" "$HOME/.local/bin/mobilelab"
export PATH="$HOME/.local/bin:$PATH"
mobilelab version
mobilelab start
```

Mantén el proceso abierto. También puedes usar `mobilelab start --headless`. No necesitas `db init`, credenciales, Docker ni una URL cloud. El proyecto incluye su configuración y las muestras.

### Terminal 2 · App

Abre otra terminal en la raíz de `ala_de_patio` y deja MobileLab en ejecución en la primera.

```sh
curl -fsS http://127.0.0.1:4566/api/visits
flutter run
```

Selecciona un dispositivo móvil. El punto de entrada [lib/main.dart](lib/main.dart) acepta `--dart-define=MOBILELAB_URL=...`. Especifica el origen sin la ruta del recurso ni secretos.

| Dispositivo | Origen | Preparación |
| --- | --- | --- |
| Android Emulator | `http://10.0.2.2:4566` | Automático en Android. Apunta al loopback del ordenador |
| iOS Simulator | `http://127.0.0.1:4566` | Predeterminado en iOS |
| Android físico por USB | `http://127.0.0.1:4566` | Redirige el puerto con ADB y recompila con la variable |
| Dispositivo físico por wifi | `http://IP_PRIVADA:4566` | Sustituye IP_PRIVADA por la IP del ordenador y enlaza el servicio a esa IP |

```sh
# Teléfono Android por USB
adb reverse tcp:4566 tcp:4566
flutter run --dart-define=MOBILELAB_URL=http://127.0.0.1:4566
```

El APK de depuración usa el origen del emulador de Android. Para cambiar la URL, recompila desde la raíz del proyecto con el valor apropiado. En wifi cambia temporalmente `server.host` en [mobilelab.yaml](mobilelab.yaml), reinicia MobileLab, limita el acceso al teléfono mediante el firewall y restaura `127.0.0.1` al terminar. Usa una red privada de confianza. La API de demostración admite modificaciones sin autenticación.

El manifiesto Android de depuración permite HTTP local. En iOS se declara uso de red local. Conserva estas facilidades solo en desarrollo. Si aparece «Sin conexión», comprueba el GET desde el host y después la ruta desde el dispositivo. Vuelve a la libreta y pulsa **Reintentar**.

<a id="datos"></a>
## Datos y persistencia

[MobileLab](https://github.com/GianSandoval5/MobileLab) es un sandbox de desarrollo y CI. El teléfono necesita alcanzar su proceso local. La [Data API](https://github.com/GianSandoval5/MobileLab/blob/master/docs/data-api.md) conserva cada salida como documento JSON dentro de SQLite. El cliente usa HTTP normal. El SDK de eventos es opcional y aquí se prescinde de él.

- [mobilelab/data.yaml](mobilelab/data.yaml) declara `visits`, su clave `id` y la semilla de cuatro salidas. Se inicializan las colecciones vacías al arrancar. Si vacías el recurso por completo, al siguiente arranque pueden reaparecer las muestras.
- `GET /api/visits` carga los documentos. `PUT /api/visits/{id}` crea o reemplaza la salida completa con su identificador estable, incluidos avistamientos, correcciones y cierre. `DELETE /api/visits/{id}` elimina y devuelve 204.
- `mobilelab db status` muestra los recuentos. `mobilelab db reset` es destructivo. No lo ejecutes sobre una base que quieras conservar.
- `mobilelab/data.db` guarda las salidas. `mobilelab/mobilelab.db` mantiene historial del servicio y `.state.json` puede contener un token administrativo. Estos archivos, sus auxiliares y las claves quedan fuera del repositorio.

<a id="calidad"></a>
## Pruebas y compilación

```sh
dart format --output=none --set-exit-if-changed lib test tool
flutter analyze
flutter test --coverage
python3 scripts/verify_mobilelab.py
flutter build apk --debug
```

Los [tests unitarios](test/unit) usan HTTP simulado, reloj controlado y un repositorio de memoria. Cubren 1.000 secuencias de conteo, los límites de la entrada, DTO, errores de red, HTTP 401/403, 404, conflicto, error de servidor y timeout. Los [tests de widgets](test/widgets) recorren formularios, cierres, comparación, eliminación, reintentos, portapapeles y pantallas de distintos tamaños.

La [prueba de integración](scripts/verify_mobilelab.py) usa `mobilelab` del PATH o `MOBILELAB_BIN`. Crea un directorio y un puerto locales temporales, copia únicamente la configuración y las semillas, y ejecuta el [adaptador Dart](tool/integration.dart). Crea una salida, la lee y modifica, reinicia para comprobar el cambio, elimina y reinicia de nuevo para verificar la ausencia. Tu base queda intacta.

[Flutter CI](.github/workflows/ci.yml) repite los controles y conserva el APK debug. En Linux x86-64 puedes ejecutar `python3 scripts/run_mobilelab_checks.py .` para descargar el CLI con comprobación de integridad. El APK se genera en `build/app/outputs/flutter-apk/app-debug.apk`. Para regenerar imágenes ejecuta `flutter test tool/capture.dart` y, para el icono Android, `flutter test tool/icon.dart` en un proyecto con la plataforma Android creada. [Registro de verificación](docs/registro.md).

<a id="arquitectura"></a>
## Arquitectura

`Patio` recibe un `Journal`. El controlador publica estados con `ChangeNotifier` y recibe el contrato `Notebook` y un reloj. Solo actualiza el estado después de confirmar la escritura. Serializa las operaciones y permite reintentar. El cliente `http.Client` se inyecta en `MobileLab`.

| Carpeta o archivo | Responsabilidad |
| --- | --- |
| [domain/visit.dart](lib/features/patio/domain/visit.dart) | Salida y registro inmutables, máximos, comparación, contrato y errores |
| [data/mobile_lab.dart](lib/features/patio/data/mobile_lab.dart) | DTO, transporte HTTP, UTF-8, validación de respuesta e identificadores |
| [presentation](lib/features/patio/presentation) | Estado, navegación, formularios, accesibilidad, gráfico y ave en CustomPainter |
| [test](test) · [tool](tool) · [scripts](scripts) | Pruebas aisladas, capturas, integración real y soporte de CI |

### Conectar un servicio de producción

1. Acordar un contrato HTTPS para listar por propietario, guardar y borrar. Definir paginación, identificadores resistentes a colisiones y control de versiones para evitar perder cambios concurrentes.
2. Implementar `Notebook` con un adaptador remoto y mapear su DTO a `Visit`. Validar identificadores, fechas UTC, límites, propiedad y permisos en el servidor.
3. Inyectar un transporte con tokens de corta duración y almacenamiento seguro de credenciales de sesión. Probar caducidad, permisos, reintentos idempotentes y conflictos. No distribuir secretos del servidor.
4. Sustituir la instancia en `main.dart`, ejecutar las pruebas de contrato en un entorno de pruebas y retirar semillas, ajustes de HTTP local y mensajes de demostración antes de distribuir.

<a id="ruta"></a>
## Límites y hoja de ruta

La app no identifica aves automáticamente, no usa GPS ni sincroniza con plataformas científicas. Agrupa nombres normalizando mayúsculas y espacios, pero distingue acentos y nombres alternativos. Cada salida acepta 500 registros. El servidor local conserva documentos completos sin resolver conflictos entre dispositivos. No hay cola sin conexión. El proyecto está orientado a móvil. La plantilla web no incluye un proxy CORS.

Próximos pasos propuestos para el cuaderno son un catálogo de alias revisable, exportación CSV, cola de sincronización y pruebas con lectores de pantalla en teléfonos reales.

## Comunidad

[Contribuir](CONTRIBUTING.md) · [Conducta](CODE_OF_CONDUCT.md) · [Seguridad](SECURITY.md) · [Historial](CHANGELOG.md) · [Incidencias](.github/ISSUE_TEMPLATE) · [Plantilla de PR](.github/PULL_REQUEST_TEMPLATE.md)

El código original se distribuye bajo [licencia MIT](LICENSE). Consulta los [avisos de terceros](THIRD_PARTY_NOTICES.md). Flutter y sus recursos se distribuyen según sus [términos de licencia](https://github.com/flutter/flutter/blob/3.50.3/LICENSE).

## Conecta con Gian Sandoval

**Gian Sandoval — Arquitecto Mobile**

Si esta libreta te ayudó a mirar tu patio con otros ojos, te invito a dejar una ⭐ en el repositorio.

[GitHub](https://github.com/GianSandoval5) · [LinkedIn](https://www.linkedin.com/in/giansandoval/) · [Web](https://giansandoval.com)
