import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/lead.dart';
import '../../domain/repositories/lead_repository.dart';
import '../../domain/usecases/load_leads_use_case.dart';
import '../../domain/usecases/save_lead_use_case.dart';
import '../../domain/usecases/sync_leads_use_case.dart';

enum LeadLoadStatus { initial, loading, loaded, failure }

class LeadListState {
  const LeadListState({
    this.status = LeadLoadStatus.initial,
    this.leads = const [],
    this.query = '',
    this.page = 1,
    this.hasMore = true,
    this.isOffline = false,
    this.error,
    this.conflicts = const [],
  });
  final LeadLoadStatus status;
  final List<Lead> leads;
  final String query;
  final int page;
  final bool hasMore;
  final bool isOffline;
  final String? error;
  final List<Map<String, dynamic>> conflicts;

  LeadListState copyWith({
    LeadLoadStatus? status,
    List<Lead>? leads,
    String? query,
    int? page,
    bool? hasMore,
    bool? isOffline,
    String? error,
    List<Map<String, dynamic>>? conflicts,
  }) => LeadListState(
    status: status ?? this.status,
    leads: leads ?? this.leads,
    query: query ?? this.query,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    isOffline: isOffline ?? this.isOffline,
    error: error,
    conflicts: conflicts ?? this.conflicts,
  );
}

class LeadListCubit extends Cubit<LeadListState> {
  LeadListCubit({required LeadRepository repository, required this.actor})
    : _repository = repository,
      _loadLeads = LoadLeadsUseCase(repository),
      _saveLead = SaveLeadUseCase(repository),
      _syncLeads = SyncLeadsUseCase(repository),
      super(const LeadListState());
  final LeadRepository _repository;
  final LoadLeadsUseCase _loadLeads;
  final SaveLeadUseCase _saveLead;
  final SyncLeadsUseCase _syncLeads;
  final LeadActor actor;
  static const _uuid = Uuid();

  Future<void> load({bool refresh = false, String? query}) async {
    final nextQuery = query ?? state.query;
    final nextPage = refresh || query != null
        ? 1
        : state.status == LeadLoadStatus.loaded
        ? state.page + 1
        : 1;
    emit(
      state.copyWith(
        status: state.leads.isEmpty ? LeadLoadStatus.loading : state.status,
        query: nextQuery,
        error: null,
      ),
    );
    try {
      final result = await _loadLeads(
        actor: actor,
        page: nextPage,
        query: nextQuery,
        forceRefresh: refresh,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: LeadLoadStatus.loaded,
          leads: refresh || query != null
              ? result.items
              : [...state.leads, ...result.items],
          query: nextQuery,
          page: result.page,
          hasMore: result.hasMore,
          isOffline: result.isOffline,
          conflicts: _repository.conflicts,
          error: null,
        ),
      );
    } catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: state.leads.isEmpty
              ? LeadLoadStatus.failure
              : LeadLoadStatus.loaded,
          error: error.toString(),
          conflicts: _repository.conflicts,
        ),
      );
    }
  }

  Future<void> createLead({
    required String name,
    required String company,
    required String phone,
    required LeadStatus status,
  }) async {
    final now = DateTime.now().toUtc();
    final lead = Lead(
      id: _uuid.v4(),
      name: name.trim(),
      company: company.trim(),
      phone: phone.trim(),
      status: status,
      assignedTo: actor.email,
      version: 1,
      updatedAt: now,
    );
    await _saveLead(lead: lead, actor: actor, isNew: true);
    if (isClosed) return;
    emit(state.copyWith(leads: [lead, ...state.leads]));
  }

  Future<void> updateLead(Lead lead) async {
    await _saveLead(lead: lead, actor: actor, isNew: false);
    if (isClosed) return;
    emit(
      state.copyWith(
        leads: [lead, ...state.leads.where((item) => item.id != lead.id)],
      ),
    );
  }

  Future<void> sync() async {
    await _syncLeads(actor);
    if (isClosed) return;
    emit(state.copyWith(conflicts: _repository.conflicts));
    await load(refresh: true);
  }
}
