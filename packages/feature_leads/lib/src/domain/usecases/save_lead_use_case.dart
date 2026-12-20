import '../entities/lead.dart';
import '../repositories/lead_repository.dart';

class SaveLeadUseCase {
  const SaveLeadUseCase(this._repository);
  final LeadRepository _repository;
  Future<void> call({
    required Lead lead,
    required LeadActor actor,
    required bool isNew,
  }) => _repository.saveLead(lead: lead, actor: actor, isNew: isNew);
}
