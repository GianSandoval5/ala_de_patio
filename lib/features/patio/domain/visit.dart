const habitats = ['Jardín', 'Balcón', 'Parque', 'Humedal'];
const suggestions = [
  'Turtupilín',
  'Cuculí',
  'Gorrión',
  'Petirrojo',
  'Chilalo',
  'Colibrí',
];
String clean(String value) => value.trim().replaceAll(RegExp(r'\s+'), ' ');
String keyOf(String value) => clean(value).toLowerCase();
String label(String raw, String field) {
  final value = clean(raw);
  if (value.length < 2 ||
      value.length > 48 ||
      !RegExp(r'[a-zA-ZÀ-ÖØ-öø-ÿ]').hasMatch(value)) {
    throw FormatException(
      '$field debe incluir letras y tener entre 2 y 48 caracteres.',
    );
  }
  return value;
}

String safeId(String id) {
  if (!RegExp(r'^[A-Za-z0-9_-]{1,80}$').hasMatch(id)) {
    throw const FormatException('Identificador inválido.');
  }
  return id;
}

class Sighting {
  Sighting(String name, this.count, [String detail = ''])
    : species = label(name, 'La especie'),
      note = clean(detail) {
    if (count < 1 || count > 999) {
      throw const FormatException('Indica de 1 a 999 aves juntas.');
    }
    if (note.length > 140) {
      throw const FormatException('Máximo 140 caracteres en la nota.');
    }
  }
  final String species;
  final int count;
  final String note;
}

typedef Peak = ({String species, int count});
typedef Difference = ({String species, int? before, int? after});

class Visit {
  Visit({
    required String id,
    required String site,
    required this.habitat,
    required this.started,
    this.closed = false,
    List<Sighting> records = const [],
  }) : id = safeId(id),
       site = label(site, 'El lugar'),
       records = List.unmodifiable(records) {
    if (!habitats.contains(habitat)) {
      throw const FormatException('Ambiente desconocido.');
    }
    if (records.length > 500) {
      throw const FormatException(
        'Límite de 500 registros. Abre una salida nueva.',
      );
    }
  }
  final String id, site, habitat;
  final DateTime started;
  final bool closed;
  final List<Sighting> records;
  Visit copy({
    String? site,
    String? habitat,
    bool? closed,
    List<Sighting>? records,
  }) => Visit(
    id: id,
    started: started,
    site: site ?? this.site,
    habitat: habitat ?? this.habitat,
    closed: closed ?? this.closed,
    records: records ?? this.records,
  );
  Visit record(Sighting entry, {int? index}) {
    if (closed) throw StateError('Reabre la salida para editarla.');
    final next = [...records];
    if (index == null) {
      next.add(entry);
    } else {
      next[index] = entry;
    }
    return copy(records: next);
  }

  Visit removeAt(int index) {
    if (closed) throw StateError('Salida cerrada.');
    return copy(records: [...records]..removeAt(index));
  }

  List<Peak> get peaks {
    final map = <String, Peak>{};
    for (final s in records) {
      final k = keyOf(s.species);
      final old = map[k];
      if (old == null || old.count < s.count) {
        map[k] = (species: old?.species ?? s.species, count: s.count);
      }
    }
    return map.values.toList()..sort(
      (a, b) => a.count == b.count
          ? keyOf(a.species).compareTo(keyOf(b.species))
          : b.count.compareTo(a.count),
    );
  }

  String get date {
    final local = started.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(local.day)}/${two(local.month)}/${local.year}';
  }

  String get report => [
    'Ala de Patio · $site · $date',
    habitat,
    'Máximo simultáneo por especie',
    if (records.isEmpty) 'Sin avistamientos',
    for (final p in peaks) '${p.species}: ${p.count}',
    'Datos de demostración.',
  ].join('\n');
}

List<Difference> compare(Visit before, Visit after) {
  if (before.id == after.id ||
      !before.closed ||
      !after.closed ||
      keyOf(before.site) != keyOf(after.site) ||
      before.habitat != after.habitat) {
    throw const FormatException(
      'Elige dos salidas cerradas del mismo lugar y ambiente.',
    );
  }
  final a = {for (final p in before.peaks) keyOf(p.species): p};
  final b = {for (final p in after.peaks) keyOf(p.species): p};
  final keys = {...a.keys, ...b.keys}.toList()..sort();
  return [
    for (final k in keys)
      (
        species: (a[k] ?? b[k]!).species,
        before: a[k]?.count,
        after: b[k]?.count,
      ),
  ];
}

abstract interface class Notebook {
  Future<List<Visit>> list();
  Future<Visit> save(Visit visit);
  Future<void> delete(String id);
}

class NotebookError implements Exception {
  NotebookError(this.message);
  final String message;
  @override
  String toString() => message;
}
