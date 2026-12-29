import 'package:ala_de_patio/features/patio/domain/visit.dart';
import 'package:flutter_test/flutter_test.dart';
import '../fake.dart';

void main() {
  test('2, 5, 3 conserva cinco y la primera grafía', () {
    final v = sample()
        .record(Sighting(' Garza   blanca ', 2))
        .record(Sighting('GARZA blanca', 5))
        .record(Sighting('Garza blanca', 3));
    expect(v.peaks.single, (species: 'Garza blanca', count: 5));
    expect(v.records.length, 3);
    expect(v.report, contains('Garza blanca: 5'));
    expect(v.removeAt(1).peaks.single.count, 3);
    expect(v.record(Sighting('Ibis', 4), index: 1).peaks.first.species, 'Ibis');
    expect(v.peaks.single.count, 5);
    expect(() => v.records.clear(), throwsUnsupportedError);
  });
  test('máximo independiente del orden en 1000 secuencias', () {
    for (int a = 1; a <= 10; a++) {
      for (int b = 1; b <= 10; b++) {
        for (int c = 1; c <= 10; c++) {
          final v = sample().copy(
            records: [
              for (final n in [a, b, c]) Sighting('Ave', n),
              Sighting('Otras', 4),
            ],
          );
          expect(
            v.peaks.singleWhere((x) => x.species == 'Ave').count,
            ([a, b, c]..sort()).last,
          );
        }
      }
    }
  });
  test('límites de etiquetas, rutas, cantidad, ambiente y capacidad', () {
    for (final field in [' ', '9', '/**', 'a' * 49]) {
      expect(() => Sighting(field, 1), throwsFormatException);
    }
    for (final n in [0, -1, 1000]) {
      expect(() => Sighting('Ave', n), throwsFormatException);
    }
    expect(Sighting('Ave', 999).count, 999);
    expect(() => Sighting('Ave', 1, 'x' * 141), throwsFormatException);
    expect(() => sample(id: '../'), throwsFormatException);
    expect(() => sample().copy(habitat: 'desconocido'), throwsFormatException);
    expect(
      () => sample().copy(records: List.filled(501, Sighting('Ave', 1))),
      throwsFormatException,
    );
  });
  test('cerrar bloquea cambios de observaciones hasta reabrir', () {
    final v = sample(closed: true);
    expect(v.report, contains('Sin avistamientos'));
    final entry = Sighting('Cuculí', 4);
    expect(() => v.record(entry), throwsStateError);
    expect(() => v.removeAt(0), throwsStateError);
    expect(v.copy(closed: false).record(entry).peaks.first.count, 4);
  });
  test('compara presencia sin interpretar falta de datos como cero', () {
    final a = sample()
        .record(Sighting('Chilalo', 2))
        .record(Sighting('Ave', 2))
        .copy(closed: true);
    final b = sample(
      id: 'second',
      site: ' MIRADOR ',
    ).record(Sighting('CHILALO', 4)).copy(closed: true);
    expect(compare(a, b), [
      (species: 'Ave', before: 2, after: null),
      (species: 'Chilalo', before: 2, after: 4),
    ]);
    for (final wrong in [
      a,
      b.copy(site: 'Otro'),
      b.copy(habitat: 'Balcón'),
      b.copy(closed: false),
    ]) {
      expect(() => compare(a, wrong), throwsFormatException);
    }
  });
}
