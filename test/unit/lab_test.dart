import 'dart:async';
import 'dart:convert';
import 'package:ala_de_patio/features/patio/data/mobile_lab.dart';
import 'package:ala_de_patio/features/patio/domain/visit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import '../fake.dart';

const base = 'http://localhost:4566/';
http.Response json(Object body) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), 200);
void main() {
  final visit = sample().record(Sighting('Cuculí', 4, 'Árbol 🌳'));
  final dto = VisitDto.encode(visit);
  test('DTO preserva acentos, zona y nota', () {
    expect(VisitDto.encode(VisitDto.decode(jsonDecode(jsonEncode(dto)))), dto);
    for (final bad in [
      null,
      {},
      {...dto, 'startedAt': '2026-13-29'},
      {...dto, 'finished': 'no'},
      {
        ...dto,
        'readings': [
          {'together': 0},
        ],
      },
    ]) {
      expect(() => VisitDto.decode(bad), throwsFormatException);
    }
  });
  test('HTTP usa colección, PUT por id y baja 204 sin tokens', () async {
    final calls = <String>[];
    final lab = MobileLab(
      MockClient((r) async {
        expect(r.headers.containsKey('authorization'), false);
        calls.add('${r.method} ${r.url.path}');
        if (r.method == 'PUT') {
          expect(jsonDecode(utf8.decode(r.bodyBytes)), dto);
          expect(r.headers['content-type'], contains('application/json'));
          return json(dto);
        }
        if (r.method == 'DELETE') return http.Response('', 204);
        return json([dto]);
      }),
      base,
    );
    expect((await lab.list()).single.id, visit.id);
    expect((await lab.save(visit)).records.single.note, 'Árbol 🌳');
    await lab.delete(visit.id);
    expect(calls, [
      'GET /api/visits',
      'PUT /api/visits/first',
      'DELETE /api/visits/first',
    ]);
    await expectLater(lab.delete('../'), throwsFormatException);
    expect(calls.length, 3);
  });
  test('valida origen y respuestas incoherentes', () async {
    final mock = MockClient((_) async => json({...dto, 'id': 'wrong'}));
    for (final origin in [
      '',
      'file:///x',
      'http://a:b@host',
      'http://host/test',
      'http://host?x',
    ]) {
      expect(() => MobileLab(mock, origin), throwsFormatException);
    }
    await expectLater(
      MobileLab(mock, base).save(visit),
      throwsA(isA<NotebookError>()),
    );
    for (final bad in [
      http.Response('!', 200),
      json({}),
      json([dto, dto]),
    ]) {
      await expectLater(
        MobileLab(MockClient((_) async => bad), base).list(),
        throwsA(isA<NotebookError>()),
      );
    }
  });
  for (final status in [401, 403, 404, 409, 503]) {
    test('HTTP $status explica el estado y protege el cuerpo', () async {
      final client = MockClient(
        (_) async => http.Response('detalle interno', status),
      );
      await expectLater(
        MobileLab(client, base).list(),
        throwsA(
          isA<NotebookError>().having(
            (e) => e.message,
            'mensaje',
            allOf(contains('$status'), isNot(contains('detalle interno'))),
          ),
        ),
      );
    });
  }
  test('tiempo de espera y red caída son distintos', () async {
    final wait = Completer<http.Response>();
    final slow = MobileLab(
      MockClient((_) => wait.future),
      base,
      timeout: const Duration(milliseconds: 20),
    );
    await expectLater(
      slow.list(),
      throwsA(
        isA<NotebookError>().having(
          (e) => e.message,
          'mensaje',
          contains('agotado'),
        ),
      ),
    );
    wait.complete(json([]));
    final down = MobileLab(
      MockClient((_) async => throw http.ClientException('fallo')),
      base,
    );
    await expectLater(
      down.list(),
      throwsA(
        isA<NotebookError>().having(
          (e) => e.message,
          'mensaje',
          contains('Sin conexión'),
        ),
      ),
    );
  });
}
