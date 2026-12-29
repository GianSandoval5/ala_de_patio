import 'package:ala_de_patio/features/patio/presentation/journal.dart';
import 'package:flutter_test/flutter_test.dart';
import '../fake.dart';

void main() {
  test(
    'ordena por inicio, serializa escrituras y actualiza sin duplicar',
    () async {
      final db = Memory([sample(id: 'old', day: 1), sample()]);
      final j = Journal(db, clock: () => DateTime.utc(2026, 12, 19));
      final states = <bool>[];
      j.addListener(() => states.add(j.busy));
      final read = j.load();
      expect(await j.delete('old'), false);
      expect(await read, true);
      expect(states, [true, false]);
      final v = j.draft('Casa', 'Jardín');
      await j.save(v);
      await j.save(v.copy(site: 'Plaza'));
      expect(j.items.first.site, 'Plaza');
      expect(j.items.length, 3);
      expect(j.find('old')!.started.day, 1);
      await j.delete(v.id);
      expect(j.find(v.id), isNull);
    },
  );
  test(
    'fallos de guardado y borrado mantienen datos y permiten recuperar',
    () async {
      final db = Memory.demo();
      final j = Journal(db);
      await j.load();
      final first = j.items.first;
      expect(j.peers(first).length, 2);
      db.fail = true;
      expect(await j.save(first.copy(closed: true)), false);
      expect(await j.delete(first.id), false);
      expect(j.error, contains('interrumpida'));
      expect(j.items.first.closed, false);
      db.fail = false;
      expect(await j.load(), true);
      expect(j.error, isNull);
    },
  );
  test('desmontar durante carga evita notificación tardía', () async {
    final j = Journal(Memory());
    final task = j.load();
    j.dispose();
    await task;
    expect(await j.load(), false);
  });
}
