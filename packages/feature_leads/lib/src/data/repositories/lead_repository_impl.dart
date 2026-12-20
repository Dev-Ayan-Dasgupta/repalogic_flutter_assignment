import 'package:core_network/core_network.dart';
import 'package:dio/dio.dart';

import '../../domain/entities/lead.dart';
import '../../domain/repositories/lead_repository.dart';
import '../datasources/lead_local_data_source.dart';
import '../datasources/lead_remote_data_source.dart';
import '../models/lead_model.dart';
import '../models/lead_sync_operation_model.dart';

class LeadRepositoryImpl implements LeadRepository {
  const LeadRepositoryImpl({
    required LeadRemoteDataSource remote,
    required LeadLocalDataSource local,
  }) : _remote = remote,
       _local = local;

  final LeadRemoteDataSource _remote;
  final LeadLocalDataSource _local;

  @override
  List<Map<String, dynamic>> get conflicts => _local.conflicts
      .map((operation) => operation.toMap())
      .toList(growable: false);

  @override
  Future<LeadPage> getLeads({
    required LeadActor actor,
    required int page,
    String query = '',
    bool forceRefresh = false,
  }) async {
    try {
      final response = await _remote.getLeads(page: page, query: query);
      await _local.cacheLeads(response.items);
      final pending = _local.pendingOperations
          .map((operation) => operation.lead.toEntity())
          .where((lead) => _isVisibleTo(lead, actor, query));
      final merged = <String, Lead>{
        for (final model in response.items) model.id: model.toEntity(),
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
      final cached = _local.cachedLeads
          .map((model) => model.toEntity())
          .where((lead) => _isVisibleTo(lead, actor, query))
          .toList();
      if (cached.isEmpty) {
        if (error.response == null) {
          return LeadPage(
            items: const [],
            page: page,
            hasMore: false,
            isOffline: true,
          );
        }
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
    final model = LeadModel.fromEntity(lead);
    await _local.cacheLead(model);
    await _local.enqueue(
      LeadSyncOperationModel(
        operationId: '${isNew ? 'create' : 'edit'}:${lead.id}',
        type: isNew ? 'create' : 'edit',
        lead: model,
      ),
    );
  }

  @override
  Future<SyncSummary> syncPending(LeadActor actor) async {
    var synced = 0;
    var conflictCount = 0;
    for (final operation in _local.pendingOperations) {
      if (operation.conflict) {
        conflictCount++;
        continue;
      }
      try {
        final serverLead = operation.type == 'create'
            ? await _remote.createLead(operation.lead.toJson())
            : await _remote.updateLead(operation.lead);
        await _local.cacheLead(serverLead);
        await _local.removeOperation(operation.operationId);
        synced++;
      } on DioException catch (error) {
        if (error.response?.statusCode == 409) {
          await _local.enqueue(
            operation.copyWith(
              conflict: true,
              conflictMessage: 'Server version changed',
            ),
          );
          conflictCount++;
          continue;
        }
        await _local.enqueue(
          operation.copyWith(attempts: operation.attempts + 1),
        );
        break;
      }
    }
    return SyncSummary(synced: synced, conflicts: conflictCount);
  }

  bool _isVisibleTo(Lead lead, LeadActor actor, String query) =>
      (actor.isManager || lead.assignedTo == actor.email) &&
      lead.name.toLowerCase().contains(query.toLowerCase());

  void _enforceRole(LeadStatus status, LeadActor actor) {
    if (!actor.isManager &&
        (status == LeadStatus.won || status == LeadStatus.lost)) {
      throw const ValidationFailure('Only managers can mark leads Won or Lost');
    }
  }
}
