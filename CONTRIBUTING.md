# Contribuir a Ala de Patio

Gracias por poner a prueba la libreta. Puedes aportar un caso de conteo, una mejora de accesibilidad o una corrección del adaptador.

1. Lee el [código de conducta](CODE_OF_CONDUCT.md). Para un fallo de seguridad usa [el canal privado](SECURITY.md).
2. Crea una rama desde main. Instala Flutter estable, JDK 17, Android SDK 36, Python 3 y MobileLab 1.1.0 según el [README](README.md#inicio).
3. Añade una prueba mínima en test/unit o test/widgets. Incluye el orden de avistamientos, el máximo esperado y el resultado real. Usa lugares ficticios y evita datos de nidos o ubicaciones sensibles.
4. Verifica el cambio desde la raíz con el CLI en PATH.

```sh
flutter pub get
dart format lib test tool
dart format --output=none --set-exit-if-changed lib test tool
flutter analyze
flutter test --coverage
python3 scripts/verify_mobilelab.py
flutter build apk --debug
```

Para cambios visuales prueba anchos de 320 y 900 píxeles y texto ampliado. Regenera capturas con `flutter test tool/capture.dart`. Describe el comportamiento en el PR, adjunta resultados y declara limitaciones. El código original se distribuye bajo [MIT](LICENSE).
