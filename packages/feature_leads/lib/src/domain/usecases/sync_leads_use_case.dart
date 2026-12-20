import '../entities/lead.dart';
import '../repositories/lead_repository.dart';

class SyncLeadsUseCase {
  const SyncLeadsUseCase(this._repository);
  final LeadRepository _repository;
  Future<SyncSummary> call(LeadActor actor) => _repository.syncPending(actor);
}
