import 'package:flutter/services.dart';
import 'package:ala_de_patio/main.dart';
import 'package:ala_de_patio/features/patio/presentation/journal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import '../fake.dart';

Future<void> start(
  WidgetTester t,
  Memory db, {
  Size size = const Size(390, 844),
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    Patio(Journal(db, clock: () => DateTime.utc(2026, 12, 22))..load()),
  );
  await t.pumpAndSettle();
}

Future<void> tap(WidgetTester t, Finder finder) async {
  await t.ensureVisible(finder);
  await t.pumpAndSettle();
  await t.tap(finder);
  await t.pumpAndSettle();
}

Future<void> press(WidgetTester t, String word) =>
    tap(t, find.text(word).first);
Future<void> back(WidgetTester t) => tap(t, find.byType(BackButton));
void main() {
  testWidgets(
    'recuperar conexión, validar lugar, crear y reabrir salida vacía',
    (t) async {
      final db = Memory()..fail = true;
      await start(t, db);
      expect(find.text('Conexión interrumpida'), findsOneWidget);
      db.fail = false;
      await press(t, 'Reintentar');
      expect(find.textContaining('Tu libreta está vacía'), findsOneWidget);
      await press(t, 'Nueva salida');
      await press(t, 'Empezar salida');
      expect(find.textContaining('El lugar debe incluir'), findsOneWidget);
      await t.enterText(find.byType(TextField), 'Costa norte');
      await press(t, 'Humedal');
      await press(t, 'Empezar salida');
      expect(find.text('Costa norte'), findsOneWidget);
      expect(db.items.single.habitat, 'Humedal');
      await press(t, 'Cerrar salida');
      await press(t, 'Cerrar');
      expect(find.text('Resumen'), findsOneWidget);
      expect(db.items.single.closed, true);
      String? copied;
      final messenger = t.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = call.arguments['text'] as String;
        }
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      await press(t, 'Copiar resumen');
      expect(copied, contains('Sin avistamientos'));
      expect(find.text('Resumen copiado'), findsOneWidget);
      await press(t, 'Reabrir salida');
      expect(db.items.single.closed, false);
      await tap(t, find.byTooltip('Editar lugar'));
      await t.enterText(find.byType(TextField), 'Sur');
      await press(t, 'Guardar lugar');
      expect(db.items.single.site, 'Sur');
    },
  );
  testWidgets(
    'anotar, conservar tras error, corregir y quitar recalcula el máximo',
    (t) async {
      final db = Memory([sample()]);
      await start(t, db);
      await press(t, 'Mirador');
      await press(t, 'Avistamiento');
      await press(t, 'Guardar avistamiento');
      expect(find.textContaining('La especie debe'), findsOneWidget);
      await press(t, 'Cuculí');
      await tap(t, find.byTooltip('Sumar un ave'));
      await t.enterText(find.byType(TextField).last, 'En el árbol');
      db.fail = true;
      await press(t, 'Guardar avistamiento');
      expect(find.text('En el árbol'), findsOneWidget);
      expect(db.items.single.records, isEmpty);
      db.fail = false;
      await press(t, 'Guardar avistamiento');
      expect(find.text('Cuculí  × 2'), findsOneWidget);
      await tap(t, find.byTooltip('Registrar Cuculí'));
      await press(t, 'Guardar avistamiento');
      expect(db.items.single.peaks.single.count, 2);
      await tap(t, find.byTooltip('Corregir registro 2'));
      await t.enterText(find.byType(TextField).at(1), '7');
      await press(t, 'Guardar corrección');
      expect(db.items.single.peaks.single.count, 7);
      await tap(t, find.byTooltip('Quitar registro 2'));
      await press(t, 'Eliminar');
      expect(db.items.single.peaks.single.count, 2);
    },
  );
  testWidgets(
    'filtro, comparación con especie no observada y eliminación confirmada',
    (t) async {
      final db = Memory.demo();
      await start(t, db);
      await press(t, 'Cerradas');
      expect(find.text('Patio del sol'), findsNWidgets(2));
      await press(t, 'Patio del sol');
      await press(t, 'Comparar salidas');
      expect(find.text('—'), findsNWidgets(2));
      expect(find.textContaining('2 en común'), findsOneWidget);
      await back(t);
      await press(t, 'Eliminar salida');
      await press(t, 'Cancelar');
      expect(db.items.length, 4);
      await press(t, 'Eliminar salida');
      await press(t, 'Eliminar');
      expect(db.items.length, 3);
      expect(find.text('Ala de Patio'), findsOneWidget);
    },
  );
  for (final size in [const Size(320, 568), const Size(900, 1080)]) {
    testWidgets('navegación accesible y diseño a ${size.width} px', (t) async {
      await start(t, Memory.demo(), size: size);
      await press(t, 'En curso');
      await press(t, 'Patio del sol');
      await tap(t, find.byTooltip('Registrar Cuculí'));
      await tap(t, find.byTooltip('Sumar un ave'));
      await tap(t, find.byTooltip('Restar un ave'));
      await t.enterText(find.byType(TextField).at(1), '0');
      await press(t, 'Guardar avistamiento');
      expect(find.textContaining('de 1 a 999'), findsOneWidget);
      await back(t);
      await back(t);
      expect(find.byTooltip('Actualizar libreta'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('texto ampliado y máximo de tres dígitos a 360 px', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final db = Memory([sample(site: 'Los árboles del mirador')]);
    await start(t, db, size: const Size(360, 780));
    await press(t, 'Los árboles del mirador');
    await press(t, 'Avistamiento');
    await press(t, 'Cuculí');
    await t.enterText(find.byType(TextField).at(1), '999');
    await press(t, 'Guardar avistamiento');
    expect(db.items.single.peaks.single.count, 999);
    expect(t.takeException(), isNull);
  });
}
