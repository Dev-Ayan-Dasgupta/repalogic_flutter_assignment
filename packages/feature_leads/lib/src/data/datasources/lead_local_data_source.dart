import 'package:core_storage/core_storage.dart';

import '../models/lead_model.dart';
import '../models/lead_sync_operation_model.dart';

class LeadLocalDataSource {
  const LeadLocalDataSource(this._store);
  final LeadLocalStore _store;

  List<LeadModel> get cachedLeads =>
      _store.cachedLeads.map(LeadModel.fromJson).toList(growable: false);

  Future<void> cacheLeads(Iterable<LeadModel> leads) =>
      _store.cacheLeads(leads.map((lead) => lead.toJson()));

  Future<void> cacheLead(LeadModel lead) => _store.cacheLead(lead.toJson());

  Future<void> removeCachedLead(String id) => _store.removeCachedLead(id);

  List<LeadSyncOperationModel> get pendingOperations => _store.pendingOperations
      .map(LeadSyncOperationModel.fromMap)
      .toList(growable: false);

  List<LeadSyncOperationModel> get conflicts => pendingOperations
      .where((operation) => operation.conflict)
      .toList(growable: false);

  Future<void> enqueue(LeadSyncOperationModel operation) =>
      _store.enqueue(operation.toMap());

  Future<void> removeOperation(String operationId) =>
      _store.removeOperation(operationId);
}
