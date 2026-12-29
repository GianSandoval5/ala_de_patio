import 'dart:io';
import 'dart:ui' as ui;
import 'package:ala_de_patio/main.dart';
import 'package:ala_de_patio/features/patio/presentation/journal.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import '../test/fake.dart';

void main() {
  testWidgets('Capturas de la interfaz con la semilla del repositorio', (
    t,
  ) async {
    final root = Platform.environment['FLUTTER_ROOT']!;
    final folder = '$root/bin/cache/artifacts/material_fonts';
    for (final name in ['Roboto', 'MaterialIcons']) {
      final loader = FontLoader(name);
      for (final file
          in name == 'Roboto'
              ? ['Roboto-Regular.ttf', 'Roboto-Bold.ttf', 'Roboto-Medium.ttf']
              : ['MaterialIcons-Regular.otf']) {
        loader.addFont(
          Future.value(
            ByteData.sublistView(File('$folder/$file').readAsBytesSync()),
          ),
        );
      }
      await loader.load();
    }
    t.view.devicePixelRatio = 2;
    t.view.physicalSize = const Size(824, 1830);
    addTearDown(t.view.reset);
    final j = Journal(Memory.demo())..load();
    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(key: key, child: Patio(j)));
    Future<void> snap(String label) async {
      await t.pumpAndSettle();
      await t.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        File(
          'docs/media/$label.png',
        ).writeAsBytesSync(data!.buffer.asUint8List());
        image.dispose();
      });
    }

    await snap('libreta');
    await t.tap(find.text('Patio del sol').first);
    await snap('campo');
    await t.tap(find.text('Avistamiento'));
    await t.pumpAndSettle();
    await t.tap(find.text('Chilalo'));
    await snap('registro');
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await t.tap(find.text('Patio del sol').at(1));
    await t.pumpAndSettle();
    await t.tap(find.text('Comparar salidas'));
    await snap('comparar');
  });
}
