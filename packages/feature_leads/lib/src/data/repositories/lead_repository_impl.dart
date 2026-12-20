import 'package:core_network/core_network.dart';
import 'package:core_storage/core_storage.dart';
import 'package:dio/dio.dart';

import '../datasources/lead_remote_data_source.dart';
import '../../domain/entities/lead.dart';
import '../../domain/repositories/lead_repository.dart';

class LeadRepositoryImpl implements LeadRepository {
  LeadRepositoryImpl({required Dio dio, required LeadLocalStore localStore})
    : _remote = LeadRemoteDataSource(dio),
      _localStore = localStore;
  final LeadRemoteDataSource _remote;
  final LeadLocalStore _localStore;
  @override
  List<Map<String, dynamic>> get conflicts => _localStore.pendingOperations
      .where((op) => op['conflict'] == true)
      .toList();

  @override
  Future<LeadPage> getLeads({
    required LeadActor actor,
    required int page,
    String query = '',
    bool forceRefresh = false,
  }) async {
    try {
      final response = await _remote.getLeads(page: page, query: query);
      final leads = response.items;
      await _localStore.cacheLeads(leads.map((lead) => lead.toJson()));
      final pending = _localStore.pendingOperations
          .map(
            (op) =>
                Lead.fromJson(Map<String, dynamic>.from(op['payload'] as Map)),
          )
          .where(
            (lead) =>
                (actor.isManager || lead.assignedTo == actor.email) &&
                lead.name.toLowerCase().contains(query.toLowerCase()),
          );
      final merged = <String, Lead>{
        for (final lead in leads) lead.id: lead,
        for (final lead in pending) lead.id: lead,
      };
      return LeadPage(
        items: merged.values.toList(),
        page: page,
        hasMore: response.hasMore,
      );
    } on DioException catch (error) {
      if (error.response?.statusCode == 401 ||
          error.response?.statusCode == 403) {
        throw mapDioFailure(error);
      }
      final cached = _localStore.cachedLeads
          .map(Lead.fromJson)
          .where(
            (lead) =>
                (actor.isManager || lead.assignedTo == actor.email) &&
                lead.name.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
      if (cached.isEmpty) {
        if (error.response == null)
          return LeadPage(
            items: const [],
            page: page,
            hasMore: false,
            isOffline: true,
          );
        throw mapDioFailure(error);
      }
      return LeadPage(
        items: cached
            .skip((page - 1) * ApiConstants.pageSize)
            .take(ApiConstants.pageSize)
            .toList(),
        page: page,
        hasMore: cached.length > page * ApiConstants.pageSize,
        isOffline: error.response == null,
      );
    }
  }

  @override
  Future<void> saveLead({
    required Lead lead,
    required LeadActor actor,
    required bool isNew,
  }) async {
    _enforceRole(lead.status, actor);
    await _localStore.cacheLead(lead.toJson());
    await _localStore.enqueue({
      'operationId': '${isNew ? 'create' : 'edit'}:${lead.id}',
      'type': isNew ? 'create' : 'edit',
      'payload': lead.toJson(),
      'conflict': false,
      'attempts': 0,
    });
  }

  @override
  Future<SyncSummary> syncPending(LeadActor actor) async {
    var synced = 0;
    var conflictCount = 0;
    for (final operation in _localStore.pendingOperations) {
      if (operation['conflict'] == true) {
        conflictCount++;
        continue;
      }
      final payload = Map<String, dynamic>.from(operation['payload'] as Map);
      try {
        final serverLead = operation['type'] == 'create'
            ? await _remote.createLead(payload)
            : await _remote.updateLead(Lead.fromJson(payload));
        await _localStore.cacheLead(serverLead.toJson());
        await _localStore.removeOperation(operation['operationId'] as String);
        synced++;
      } on DioException catch (error) {
        if (error.response?.statusCode == 409) {
          await _localStore.enqueue({
            ...operation,
            'conflict': true,
            'conflictMessage': 'Server version changed',
          });
          conflictCount++;
          continue;
        }
        await _localStore.enqueue({
          ...operation,
          'attempts': (operation['attempts'] as int? ?? 0) + 1,
        });
        break;
      }
    }
    return SyncSummary(synced: synced, conflicts: conflictCount);
  }

  void _enforceRole(LeadStatus status, LeadActor actor) {
    if (!actor.isManager &&
        (status == LeadStatus.won || status == LeadStatus.lost)) {
      throw const ValidationFailure('Only managers can mark leads Won or Lost');
    }
  }
}
