import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'features/patio/data/mobile_lab.dart';
import 'features/patio/presentation/design.dart';
import 'features/patio/presentation/journal.dart';
import 'features/patio/presentation/pages.dart';

void main() {
  const custom = String.fromEnvironment('MOBILELAB_URL');
  final fallback = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? 'http://10.0.2.2:4566'
      : 'http://127.0.0.1:4566';
  try {
    final repository = MobileLab(
      http.Client(),
      custom.isEmpty ? fallback : custom,
    );
    runApp(Patio(Journal(repository)..load()));
  } on FormatException {
    runApp(
      const MaterialApp(
        home: Scaffold(
          body: SafeArea(
            child: Center(
              child: Text(
                'MOBILELAB_URL inválida. Usa una URL HTTP o HTTPS sin ruta y reinicia.',
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class Patio extends StatelessWidget {
  const Patio(this.journal, {super.key});
  final Journal journal;
  @override
  Widget build(BuildContext context) => Scope(
    journal: journal,
    child: MaterialApp(
      title: 'Ala de Patio',
      debugShowCheckedModeBanner: false,
      locale: const Locale('es', 'PE'),
      supportedLocales: const [Locale('es', 'PE')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(seedColor: pine).copyWith(
          primary: pine,
          secondaryContainer: leaf,
          surface: cream,
          onSurface: ink,
          error: brick,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: cream,
          foregroundColor: ink,
          scrolledUnderElevation: 0,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(52, 54),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            textStyle: const TextStyle(
              fontFamily: 'Roboto',
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          errorMaxLines: 3,
        ),
      ),
      home: const Home(),
    ),
  );
}
