import 'package:hive/hive.dart';

class LeadLocalStore {
  LeadLocalStore({required Box<dynamic> leads, required Box<dynamic> queue})
    : _leads = leads,
      _queue = queue;

  static const leadsBoxName = 'leads';
  static const queueBoxName = 'lead_sync_queue';
  final Box<dynamic> _leads;
  final Box<dynamic> _queue;

  List<Map<String, dynamic>> get cachedLeads => _leads.values
      .whereType<Map>()
      .map((value) => Map<String, dynamic>.from(value))
      .toList(growable: false);

  Future<void> cacheLeads(Iterable<Map<String, dynamic>> leads) async {
    for (final lead in leads) {
      await _leads.put(lead['id'], Map<String, dynamic>.from(lead));
    }
  }

  Future<void> cacheLead(Map<String, dynamic> lead) =>
      _leads.put(lead['id'], Map<String, dynamic>.from(lead));

  List<Map<String, dynamic>> get pendingOperations => _queue.values
      .whereType<Map>()
      .map((value) => Map<String, dynamic>.from(value))
      .toList(growable: false);

  Future<void> enqueue(Map<String, dynamic> operation) =>
      _queue.put(operation['operationId'], operation);
  Future<void> removeOperation(String operationId) =>
      _queue.delete(operationId);
  Future<void> clear() async {
    await _leads.clear();
    await _queue.clear();
  }
}
