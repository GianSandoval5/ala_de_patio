# Registro del 19 de diciembre de 2026 · Lima

Proyecto Flutter del 19 de diciembre de 2026 · [GianSandoval5/ala_de_patio](https://github.com/GianSandoval5/ala_de_patio). Esta libreta permite registrar aves en un punto fijo, recalcular máximos y comparar visitas.

## Selección e inspiración

Se revisaron los proyectos públicos y PR recientes de GianSandoval5. Las últimas entregas abarcan Gramo y Gota, Tinta Clara, Casa en Capas, Mesa Compartida, Mudanza en Orden y Compra con Pausa. Se descartó repetir un taller de contraste o un inventario. La propuesta elegida trabaja con la distinción entre registros y aves simultáneas.

- [Project FeederWatch](https://feederwatch.org/detailed-instructions/count-your-birds/) explica el uso del máximo observado al mismo tiempo para una especie. Esta demo aplica esa idea a una salida personal. No implementa el protocolo completo ni envía datos al proyecto.
- [How to Count Birds, eBird](https://support.ebird.org/en/support/solutions/articles/48000838845) presenta distintos escenarios de observación. El criterio de la app corresponde a un punto fijo y no es una estimación universal.
- [Bird Counting Mobile Application](https://github.com/SamSandersProfessional/BirdCountingMobileApplication) muestra el uso de reconocimiento visual en libretas móviles. En esta implementación se combinan nombres sugeridos con entrada libre, correcciones y máximos recalculados. Código, ilustración de interfaz y diseño propios.
- Se contrastaron la [versión oficial de Flutter](https://storage.googleapis.com/flutter_infra_release/releases/releases_linux.json), el [archivo de versiones](https://docs.flutter.dev/release/archive), el [CLI 1.1.0](https://github.com/GianSandoval5/MobileLab/releases/tag/v1.1.0) y el [contrato Data API](https://github.com/GianSandoval5/MobileLab/blob/master/docs/data-api.md).

## Resultados locales

| Control | Evidencia |
| --- | --- |
| SDK | Flutter 3.50.3 estable y Dart 3.14.3. Archivo Linux verificado por SHA-256 |
| Calidad | Formato correcto y flutter analyze sin incidencias |
| Flutter Test | 23 de 23. 17 unitarias y 6 de widgets. 687 de 709 líneas en LCOV, 96,90 % redondeado |
| Dominio | 1.000 ternas de cantidades, corrección del máximo y comparación sin convertir falta de datos en cero |
| Interfaz | Anchos de 320, 360, 390 y 900 píxeles lógicos, texto a 1,5×, fallos de red y portapapeles simulado |
| Integración | MobileLab 1.1.0 real, CRUD, edición tras el primer reinicio y ausencia de la ficha tras el segundo |
| Dependencias | OSV sin coincidencias en 31 paquetes alojados. Avisos de licencias generados |
| Android | APK debug generado y verificado con apksigner. SDK mínimo 24 y objetivo 36. ARMv7, ARM64 y x86-64 |

La validación local y la publicación por el workflow son pasos independientes. Esta copia registra el trabajo local previo al PR. Las capturas corresponden al renderizador de pruebas. No se ejecutó el APK en un teléfono ni se compiló iOS.
