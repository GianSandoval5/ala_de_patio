import 'dart:convert';
import 'dart:io';
import 'package:ala_de_patio/features/patio/domain/visit.dart';
import 'package:ala_de_patio/features/patio/data/mobile_lab.dart';

Visit sample({
  String id = 'first',
  String site = 'Mirador',
  bool closed = false,
  int day = 16,
}) => Visit(
  id: id,
  site: site,
  habitat: 'Parque',
  started: DateTime.utc(2026, 12, day, 14),
  closed: closed,
);

class Memory implements Notebook {
  Memory([List<Visit> initial = const []]) : items = [...initial];
  factory Memory.demo() => Memory(
    (jsonDecode(File('mobilelab/seeds/visits.json').readAsStringSync()) as List)
        .map(VisitDto.decode)
        .toList(),
  );
  final List<Visit> items;
  bool fail = false;
  int writes = 0;
  void check() {
    if (fail) {
      throw NotebookError('Conexión interrumpida');
    }
  }

  @override
  Future<List<Visit>> list() async {
    check();
    return [...items];
  }

  @override
  Future<void> delete(String id) async {
    check();
    items.removeWhere((e) => e.id == id);
  }

  @override
  Future<Visit> save(Visit v) async {
    check();
    writes++;
    items.removeWhere((e) => e.id == v.id);
    items.add(v);
    return v;
  }
}
