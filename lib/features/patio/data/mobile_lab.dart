import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../domain/visit.dart';

class VisitDto {
  static Map<String, Object> encode(Visit v) => {
    'id': v.id,
    'place': v.site,
    'habitat': v.habitat,
    'startedAt': v.started.toUtc().toIso8601String(),
    'finished': v.closed,
    'readings': [
      for (final s in v.records)
        {'name': s.species, 'together': s.count, 'note': s.note},
    ],
  };
  static Sighting _sighting(Object? raw) {
    if (raw case {
      'name': String name,
      'together': int n,
      'note': String note,
    }) {
      return Sighting(name, n, note);
    }
    throw const FormatException('Avistamiento inválido.');
  }

  static Visit decode(Object? raw) {
    if (raw case {
      'id': String id,
      'place': String site,
      'habitat': String habitat,
      'startedAt': String time,
      'finished': bool closed,
      'readings': List<dynamic> rows,
    }) {
      final date = DateTime.tryParse(time);
      if (date != null && date.toUtc().toIso8601String() == time) {
        return Visit(
          id: id,
          site: site,
          habitat: habitat,
          started: date,
          closed: closed,
          records: rows.map(_sighting).toList(),
        );
      }
    }
    throw const FormatException('Formato de salida incompatible.');
  }
}

class MobileLab implements Notebook {
  MobileLab(
    this.client,
    String origin, {
    this.timeout = const Duration(seconds: 6),
  }) : base = Uri.parse(origin.trim()) {
    if (!['http', 'https'].contains(base.scheme) ||
        base.host.isEmpty ||
        base.hasQuery ||
        base.hasFragment ||
        base.userInfo.isNotEmpty ||
        !['', '/'].contains(base.path)) {
      throw const FormatException(
        'Revisa MOBILELAB_URL. Usa solo el origen HTTP o HTTPS.',
      );
    }
  }
  final http.Client client;
  final Uri base;
  final Duration timeout;

  Future<dynamic> _send(String method, {String? id, Visit? value}) async {
    final uri = base.resolve(
      '/api/visits${id == null ? '' : '/${safeId(id)}'}',
    );
    try {
      final operation = switch (method) {
        'GET' => client.get(uri),
        'PUT' => client.put(
          uri,
          headers: {'Content-Type': 'application/json; charset=utf-8'},
          body: utf8.encode(jsonEncode(VisitDto.encode(value!))),
        ),
        'DELETE' => client.delete(uri),
        _ => throw UnsupportedError(method),
      };
      final response = await operation.timeout(timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw NotebookError(
          'MobileLab respondió HTTP ${response.statusCode}. Revisa el servicio.',
        );
      }
      if (method == 'DELETE') return null;
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on TimeoutException {
      throw NotebookError(
        'Tiempo agotado. Comprueba la conexión y vuelve a intentar.',
      );
    } on http.ClientException {
      throw NotebookError('Sin conexión. Inicia MobileLab y comprueba la URL.');
    } on FormatException {
      throw NotebookError('Respuesta JSON inválida de MobileLab.');
    }
  }

  @override
  Future<List<Visit>> list() async {
    final raw = await _send('GET');
    if (raw is! List) throw NotebookError('Se esperaba una lista de salidas.');
    final visits = raw.map(VisitDto.decode).toList();
    if (visits.map((e) => e.id).toSet().length != visits.length) {
      throw NotebookError('Hay identificadores repetidos.');
    }
    return visits;
  }

  @override
  Future<Visit> save(Visit visit) async {
    final saved = VisitDto.decode(
      await _send('PUT', id: visit.id, value: visit),
    );
    if (saved.id != visit.id) throw NotebookError('Respuesta de otra salida.');
    return saved;
  }

  @override
  Future<void> delete(String id) async {
    await _send('DELETE', id: id);
  }
}
