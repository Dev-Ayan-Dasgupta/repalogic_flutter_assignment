import '../entities/lead.dart';

class LeadPage {
  const LeadPage({
    required this.items,
    required this.page,
    required this.hasMore,
    this.isOffline = false,
  });
  final List<Lead> items;
  final int page;
  final bool hasMore;
  final bool isOffline;
}

class SyncSummary {
  const SyncSummary({this.synced = 0, this.conflicts = 0});
  final int synced;
  final int conflicts;
}

abstract interface class LeadRepository {
  Future<LeadPage> getLeads({
    required LeadActor actor,
    required int page,
    String query = '',
    bool forceRefresh = false,
  });
  Future<void> saveLead({
    required Lead lead,
    required LeadActor actor,
    required bool isNew,
  });
  Future<SyncSummary> syncPending(LeadActor actor);
  List<Map<String, dynamic>> get conflicts;
}
