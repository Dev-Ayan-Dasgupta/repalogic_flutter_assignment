import 'package:connectivity_plus/connectivity_plus.dart';

import 'dart:developer' as developer;

import 'package:core_network/core_network.dart';
import 'package:dio/dio.dart';

import '../../domain/entities/lead.dart';
import '../../domain/repositories/lead_repository.dart';
import '../datasources/lead_local_data_source.dart';
import '../datasources/lead_remote_data_source.dart';
import '../models/lead_model.dart';
import '../models/lead_sync_operation_model.dart';

class LeadRepositoryImpl implements LeadRepository {
  LeadRepositoryImpl({
    required this.remote,
    required this.local,
    Future<bool> Function()? isOnline,
  }) : _isOnline = isOnline ?? _deviceIsOnline;

  final LeadRemoteDataSource remote;
  final LeadLocalDataSource local;
  final Future<bool> Function() _isOnline;

  @override
  List<Map<String, dynamic>> get conflicts => local.conflicts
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
      final response = await _getLeadsWithRetry(page: page, query: query);
      final cachedLeads = local.cachedLeads;
      final cachedById = {for (final lead in cachedLeads) lead.id: lead};
      final serverItems = <LeadModel>[];
      for (final serverLead in response.items) {
        var cached = cachedById[serverLead.id];
        if (cached == null || cached.version <= serverLead.version) {
          for (final candidate in cachedLeads) {
            if (candidate.assignedTo == serverLead.assignedTo &&
                candidate.phone == serverLead.phone &&
                candidate.version > (cached?.version ?? serverLead.version)) {
              cached = candidate;
            }
          }
        }
        // The demo server is recreated on process restart. Keep a newer local
        // version when the fresh seed falls back to v1. Matching by rep and
        // phone also migrates cache entries made before seed IDs were stable.
        if (cached != null && cached.version > serverLead.version) {
          _demoLog(
            'Keeping newer cached lead after backend reset '
            'for ${serverLead.id} '
            '(local v${cached.version}, server v${serverLead.version}).',
          );
          serverItems.add(
            LeadModel(
              id: serverLead.id,
              name: cached.name,
              company: cached.company,
              phone: cached.phone,
              status: cached.status,
              assignedTo: cached.assignedTo,
              version: cached.version,
              updatedAt: cached.updatedAt,
            ),
          );
          if (cached.id != serverLead.id) {
            await local.removeCachedLead(cached.id);
          }
        } else {
          serverItems.add(serverLead);
        }
      }
      await local.cacheLeads(serverItems);
      final pending = local.pendingOperations
          .map((operation) => operation.lead.toEntity())
          .where((lead) => _isVisibleTo(lead, actor, query));
      final merged = <String, Lead>{
        for (final model in serverItems)
          if (_isVisibleTo(model, actor, query)) model.id: model.toEntity(),
      };
      for (final cached in cachedLeads) {
        if (!_isVisibleTo(cached, actor, query)) continue;
        final current = merged[cached.id];
        if (current != null && cached.version > current.version) {
          merged[cached.id] = cached.toEntity();
        } else if (current == null && query.isNotEmpty) {
          // Search must include renamed cached leads the restarted mock no
          // longer matches. The combined results are paginated below.
          merged[cached.id] = cached.toEntity();
        }
      }
      merged.addAll({for (final lead in pending) lead.id: lead});
      final allItems = merged.values.toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      final start = (page - 1) * ApiConstants.pageSize;
      final items = query.isEmpty
          ? allItems
          : allItems.skip(start).take(ApiConstants.pageSize).toList();
      return LeadPage(
        items: items,
        page: page,
        hasMore: query.isEmpty
            ? response.hasMore
            : response.hasMore ||
                  allItems.length > start + ApiConstants.pageSize,
      );
    } on DioException catch (error) {
      if (error.response?.statusCode == 401 ||
          error.response?.statusCode == 403) {
        throw mapDioFailure(error);
      }
      final cached = local.cachedLeads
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
    await local.cacheLead(model);
    await local.enqueue(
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
    final operations = local.pendingOperations;
    _demoLog('Sync started: ${operations.length} queued operation(s).');
    if (!await _isOnline()) {
      _demoLog('Sync paused: device is offline; queued edits remain local.');
      return SyncSummary(
        synced: 0,
        conflicts: operations.where((operation) => operation.conflict).length,
      );
    }
    for (final operation in operations) {
      if (operation.conflict) {
        conflictCount++;
        continue;
      }
      try {
        final serverLead = operation.type == 'create'
            ? await remote.createLead(operation.lead.toJson())
            : await remote.updateLead(operation.lead);
        await local.cacheLead(serverLead);
        await local.removeOperation(operation.operationId);
        synced++;
        _demoLog('Queued ${operation.type} synced successfully.');
      } on DioException catch (error) {
        if (error.response?.statusCode == 409) {
          await local.enqueue(
            operation.copyWith(
              conflict: true,
              conflictMessage: 'Server version changed',
            ),
          );
          conflictCount++;
          _demoLog(
            'Queued ${operation.type} has a version conflict (HTTP 409).',
          );
          continue;
        }
        await local.enqueue(
          operation.copyWith(attempts: operation.attempts + 1),
        );
        _demoLog(
          'Queued ${operation.type} sync deferred; '
          'HTTP ${error.response?.statusCode ?? 'network error'}.',
        );
        break;
      }
    }
    _demoLog('Sync finished: $synced synced, $conflictCount conflict(s).');
    return SyncSummary(synced: synced, conflicts: conflictCount);
  }

  static Future<bool> _deviceIsOnline() async {
    try {
      final results = await Connectivity().checkConnectivity();
      return results.any((result) => result != ConnectivityResult.none);
    } on Object {
      // Keep repository unit tests usable without a registered platform plugin.
      return true;
    }
  }

  void _demoLog(String message) {
    assert(() {
      developer.log(message, name: 'TYRIOS.sync');
      return true;
    }());
  }

  bool _isVisibleTo(Lead lead, LeadActor actor, String query) =>
      (actor.isManager || lead.assignedTo == actor.email) &&
      lead.name.toLowerCase().contains(query.toLowerCase());

  Future<RemoteLeadPage> _getLeadsWithRetry({
    required int page,
    required String query,
  }) async {
    for (var attempt = 0; ; attempt++) {
      try {
        return await remote.getLeads(page: page, query: query);
      } on DioException catch (error) {
        final isTransient =
            error.response == null || (error.response?.statusCode ?? 0) >= 500;
        if (!isTransient || attempt >= ApiConstants.transientRequestRetries) {
          rethrow;
        }
        await Future<void>.delayed(Duration(milliseconds: 150 * (attempt + 1)));
      }
    }
  }

  void _enforceRole(LeadStatus status, LeadActor actor) {
    if (!actor.isManager &&
        (status == LeadStatus.won || status == LeadStatus.lost)) {
      throw const ValidationFailure('Only managers can mark leads Won or Lost');
    }
  }
}
