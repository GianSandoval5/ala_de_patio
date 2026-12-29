import 'dart:io';
import 'package:ala_de_patio/features/patio/data/mobile_lab.dart';
import 'package:ala_de_patio/features/patio/domain/visit.dart';
import 'package:http/http.dart' as http;

void require(bool valid, String reason) {
  if (!valid) throw StateError(reason);
}

Future<void> main(List<String> args) async {
  final client = http.Client();
  try {
    final repo = MobileLab(client, args.first);
    final seed = await repo.list();
    require(
      seed.singleWhere((v) => v.id == 'demo-1').peaks.first.count == 5,
      'Semilla incorrecta',
    );
    final sample = Visit(
      id: 'probe',
      site: 'Jardín de ensayo',
      habitat: 'Balcón',
      started: DateTime.utc(2026, 12, 19),
    ).record(Sighting('Colibrí', 2));
    final found = seed.where((v) => v.id == sample.id);
    switch (args.last) {
      case 'write':
        require(found.isEmpty, 'La prueba requiere una base aislada');
        await repo.save(sample);
        require(
          (await repo.list()).singleWhere((v) => v.id == sample.id).site ==
              sample.site,
          'No se creó',
        );
        await repo.save(
          sample
              .record(Sighting('Colibrí', 7, 'En la rama'))
              .copy(closed: true),
        );
      case 'read':
        final v = found.single;
        require(
          v.closed &&
              v.records.length == 2 &&
              v.records.last.note == 'En la rama' &&
              v.peaks.single.count == 7,
          'Fallo de persistencia',
        );
        await repo.delete(v.id);
        require(
          !(await repo.list()).any((i) => i.id == v.id),
          'Fallo de eliminación',
        );
      case 'deleted':
        require(found.isEmpty, 'Reapareció la ficha');
      default:
        throw ArgumentError('Fase inválida');
    }
    stdout.writeln('OK ${args.last}');
  } finally {
    client.close();
  }
}
