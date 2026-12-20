import '../entities/lead.dart';
import '../repositories/lead_repository.dart';

class LoadLeadsUseCase {
  const LoadLeadsUseCase(this._repository);
  final LeadRepository _repository;
  Future<LeadPage> call({
    required LeadActor actor,
    required int page,
    String query = '',
    bool forceRefresh = false,
  }) => _repository.getLeads(
    actor: actor,
    page: page,
    query: query,
    forceRefresh: forceRefresh,
  );
}
