import 'package:hive/hive.dart';

class LeadLocalStore {
  LeadLocalStore({required this.leads, required this.queue});

  static const leadsBoxName = 'leads';
  static const queueBoxName = 'lead_sync_queue';
  final Box<dynamic> leads;
  final Box<dynamic> queue;

  List<Map<String, dynamic>> get cachedLeads => leads.values
      .whereType<Map>()
      .map((value) => Map<String, dynamic>.from(value))
      .toList(growable: false);

  Future<void> cacheLeads(Iterable<Map<String, dynamic>> leadModels) async {
    for (final lead in leadModels) {
      await leads.put(lead['id'], Map<String, dynamic>.from(lead));
    }
  }

  Future<void> cacheLead(Map<String, dynamic> lead) =>
      leads.put(lead['id'], Map<String, dynamic>.from(lead));

  Future<void> removeCachedLead(String id) => leads.delete(id);

  List<Map<String, dynamic>> get pendingOperations => queue.values
      .whereType<Map>()
      .map((value) => Map<String, dynamic>.from(value))
      .toList(growable: false);

  Future<void> enqueue(Map<String, dynamic> operation) =>
      queue.put(operation['operationId'], operation);
  Future<void> removeOperation(String operationId) => queue.delete(operationId);
  Future<void> clear() async {
    await leads.clear();
    await queue.clear();
  }
}
