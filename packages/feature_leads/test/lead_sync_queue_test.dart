import 'dart:convert';
import 'dart:typed_data';

import 'package:core_storage/core_storage.dart';
import 'package:core_network/core_network.dart';
import 'package:dio/dio.dart';
import 'package:feature_leads/feature_leads.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:mocktail/mocktail.dart';

class _MockBox extends Mock implements Box<dynamic> {}

class _ConflictAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    '{"message":"stale version"}',
    409,
    headers: {
      Headers.contentTypeHeader: ['application/json'],
    },
  );
  @override
  void close({bool force = false}) {}
}

class _OlderServerLeadAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final query = options.queryParameters['q']?.toString().toLowerCase() ?? '';
    return ResponseBody.fromString(
      jsonEncode({
        'items': query.contains('edited')
            ? <Map<String, dynamic>>[]
            : [
                {
                  'id': 'demo-lead-1',
                  'name': 'Retail customer 1',
                  'company': 'Store 1',
                  'phone': '9876510001',
                  'status': 'new',
                  'assignedTo': 'rep1@tyrios.test',
                  'version': 1,
                  'updatedAt': '2026-01-01T00:00:00Z',
                },
              ],
        'page': 1,
        'hasMore': false,
      }),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('newer cached lead wins over an older restarted server seed', () async {
    final leads = _MockBox();
    final queue = _MockBox();
    const cached = {
      'id': 'old-random-id',
      'name': 'Edited while offline',
      'company': 'Store 1',
      'phone': '9876510001',
      'status': 'new',
      'assignedTo': 'rep1@tyrios.test',
      'version': 2,
      'updatedAt': '2026-01-02T00:00:00Z',
    };
    final storedLeads = <Map<String, dynamic>>[cached];
    when(() => leads.values).thenAnswer((_) => storedLeads);
    when(() => leads.put(any(), any())).thenAnswer((invocation) async {
      final value = Map<String, dynamic>.from(
        invocation.positionalArguments[1] as Map,
      );
      storedLeads.removeWhere((lead) => lead['id'] == value['id']);
      storedLeads.add(value);
    });
    when(() => leads.delete(any())).thenAnswer((invocation) async {
      storedLeads.removeWhere(
        (lead) => lead['id'] == invocation.positionalArguments.single,
      );
    });
    when(() => queue.values).thenReturn(const []);
    final dio = Dio(BaseOptions(baseUrl: 'https://test.local'))
      ..httpClientAdapter = _OlderServerLeadAdapter();
    final repository = LeadRepositoryImpl(
      remote: LeadRemoteDataSource(dio),
      local: LeadLocalDataSource(LeadLocalStore(leads: leads, queue: queue)),
    );

    await repository.getLeads(
      actor: const LeadActor(email: 'rep1@tyrios.test', isManager: false),
      page: 1,
      forceRefresh: true,
    );
    final page = await repository.getLeads(
      actor: const LeadActor(email: 'rep1@tyrios.test', isManager: false),
      page: 1,
      query: 'Edited',
      forceRefresh: true,
    );

    expect(page.items.single.name, 'Edited while offline');
    expect(page.items.single.id, 'demo-lead-1');
    verify(() => leads.delete('old-random-id')).called(1);
    final written =
        verify(() => leads.put('demo-lead-1', captureAny())).captured.single
            as Map;
    expect(written['version'], 2);
    expect(written['name'], 'Edited while offline');
  });

  test(
    'normal pagination keeps the server page without skipping it twice',
    () async {
      final leads = _MockBox();
      final queue = _MockBox();
      when(() => leads.values).thenReturn(const []);
      when(() => leads.put(any(), any())).thenAnswer((_) async {});
      when(() => queue.values).thenReturn(const []);
      final dio = Dio(BaseOptions(baseUrl: 'https://test.local'))
        ..httpClientAdapter = _OlderServerLeadAdapter();
      final repository = LeadRepositoryImpl(
        remote: LeadRemoteDataSource(dio),
        local: LeadLocalDataSource(LeadLocalStore(leads: leads, queue: queue)),
      );

      final page = await repository.getLeads(
        actor: const LeadActor(email: 'rep1@tyrios.test', isManager: false),
        page: 2,
      );

      expect(page.items, hasLength(1));
      expect(page.items.single.name, 'Retail customer 1');
    },
  );

  test('a rep cannot queue a Won lead from the data layer', () async {
    final leads = _MockBox();
    final queue = _MockBox();
    final repository = LeadRepositoryImpl(
      remote: LeadRemoteDataSource(
        Dio(BaseOptions(baseUrl: 'https://test.local')),
      ),
      local: LeadLocalDataSource(LeadLocalStore(leads: leads, queue: queue)),
    );
    final lead = Lead(
      id: 'lead-1',
      name: 'Sample',
      company: 'Store',
      phone: '9876543210',
      status: LeadStatus.won,
      assignedTo: 'rep1@tyrios.test',
      version: 1,
      updatedAt: DateTime.utc(2026),
    );

    await expectLater(
      repository.saveLead(
        lead: lead,
        actor: const LeadActor(email: 'rep1@tyrios.test', isManager: false),
        isNew: false,
      ),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(() => leads.put(any(), any()));
    verifyNever(() => queue.put(any(), any()));
  });

  test('offline sync keeps the queued edit for a later reconnect', () async {
    final leads = _MockBox();
    final queue = _MockBox();
    const operation = {
      'operationId': 'edit:demo-lead-29',
      'type': 'edit',
      'conflict': false,
      'attempts': 0,
      'payload': {
        'id': 'demo-lead-29',
        'name': 'Tom Cruise',
        'company': 'Store 29',
        'phone': '9876510028',
        'status': 'contacted',
        'assignedTo': 'rep1@tyrios.test',
        'version': 1,
        'updatedAt': '2026-01-01T00:00:00Z',
      },
    };
    when(() => queue.values).thenReturn([operation]);
    final repository = LeadRepositoryImpl(
      remote: LeadRemoteDataSource(
        Dio(BaseOptions(baseUrl: 'https://test.local')),
      ),
      local: LeadLocalDataSource(LeadLocalStore(leads: leads, queue: queue)),
      isOnline: () async => false,
    );

    final summary = await repository.syncPending(
      const LeadActor(email: 'manager@tyrios.test', isManager: true),
    );

    expect(summary.synced, 0);
    expect(summary.conflicts, 0);
    verifyNever(() => queue.delete(any()));
    verifyNever(() => queue.put(any(), any()));
  });

  test(
    'a 409 keeps the local operation and records it as a conflict',
    () async {
      final leads = _MockBox();
      final queue = _MockBox();
      const operation = {
        'operationId': 'edit:lead-1',
        'type': 'edit',
        'conflict': false,
        'attempts': 0,
        'payload': {
          'id': 'lead-1',
          'name': 'Updated name',
          'company': 'Store',
          'phone': '9876543210',
          'status': 'contacted',
          'assignedTo': 'rep1@tyrios.test',
          'version': 1,
          'updatedAt': '2026-01-01T00:00:00Z',
        },
      };
      when(() => queue.values).thenReturn([operation]);
      when(() => queue.put(any(), any())).thenAnswer((_) async {});
      final dio = Dio(BaseOptions(baseUrl: 'https://test.local'))
        ..httpClientAdapter = _ConflictAdapter();
      final repository = LeadRepositoryImpl(
        remote: LeadRemoteDataSource(dio),
        local: LeadLocalDataSource(LeadLocalStore(leads: leads, queue: queue)),
      );

      final summary = await repository.syncPending(
        const LeadActor(email: 'rep1@tyrios.test', isManager: false),
      );

      expect(summary.conflicts, 1);
      final recorded =
          verify(() => queue.put('edit:lead-1', captureAny())).captured.single
              as Map;
      expect(recorded['conflict'], true);
      expect((recorded['payload'] as Map)['name'], 'Updated name');
    },
  );
}
