import 'package:flutter/foundation.dart';
import '../domain/visit.dart';

class Journal extends ChangeNotifier {
  Journal(this.repo, {DateTime Function()? clock})
    : now = clock ?? DateTime.now;
  final Notebook repo;
  final DateTime Function() now;
  List<Visit> _items = const [];
  List<Visit> get items => _items;
  Visit? find(String id) => _items.where((v) => v.id == id).firstOrNull;
  bool busy = false;
  String? error;
  bool _disposed = false;
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<bool> _run(Future<List<Visit>> Function() task) async {
    if (busy || _disposed) return false;
    busy = true;
    error = null;
    notifyListeners();
    try {
      final next = [...await task()]
        ..sort((a, b) => b.started.compareTo(a.started));
      _items = List.unmodifiable(next);
      return true;
    } catch (e) {
      error = switch (e) {
        NotebookError() => e.message,
        FormatException() => e.message,
        _ => 'No se pudo actualizar la libreta. Reintenta.',
      };
      return false;
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  Visit draft(String name, String habitat) {
    final t = now();
    return Visit(
      id: 'v-${t.microsecondsSinceEpoch}',
      site: name,
      habitat: habitat,
      started: t,
    );
  }

  Future<bool> load() => _run(repo.list);
  Future<bool> save(Visit v) => _run(
    () async => [await repo.save(v), ...items.where((i) => i.id != v.id)],
  );
  Future<bool> delete(String id) => _run(() async {
    await repo.delete(id);
    return items.where((v) => v.id != id).toList();
  });
  List<Visit> peers(Visit v) => items
      .where(
        (o) =>
            o.closed &&
            o.id != v.id &&
            keyOf(o.site) == keyOf(v.site) &&
            o.habitat == v.habitat,
      )
      .toList();
}
