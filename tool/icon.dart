import 'dart:io';
import 'dart:ui' as ui;
import 'package:ala_de_patio/features/patio/presentation/design.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Exporta el ave de la cabecera como icono Android', (t) async {
    await t.runAsync(() async {
      for (final pair in {
        'mdpi': 48,
        'hdpi': 72,
        'xhdpi': 96,
        'xxhdpi': 144,
        'xxxhdpi': 192,
        'art': 512,
      }.entries) {
        final n = pair.value;
        final rec = ui.PictureRecorder();
        final c = ui.Canvas(rec)..scale(n / 200);
        c.drawColor(pine, ui.BlendMode.src);
        c.translate(22, 22);
        const Bird().paint(c, const ui.Size(145, 154));
        final picture = rec.endRecording();
        final image = await picture.toImage(n, n);
        final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
        final path = pair.key == 'art'
            ? 'docs/media/icono.png'
            : 'android/app/src/main/res/mipmap-${pair.key}/ic_launcher.png';
        File(path).writeAsBytesSync(bytes.buffer.asUint8List());
        image.dispose();
        picture.dispose();
      }
    });
  });
}
