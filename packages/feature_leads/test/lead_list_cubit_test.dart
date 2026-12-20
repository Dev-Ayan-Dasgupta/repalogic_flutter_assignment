import 'package:bloc_test/bloc_test.dart';
import 'package:feature_leads/feature_leads.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements LeadRepository {}

class _LeadActorFake extends Fake implements LeadActor {}

void main() {
  setUpAll(() => registerFallbackValue(_LeadActorFake()));
  late _MockRepository repository;
  const actor = LeadActor(email: 'rep1@tyrios.test', isManager: false);

  setUp(() {
    repository = _MockRepository();
    when(() => repository.conflicts).thenReturn([]);
  });

  blocTest<LeadListCubit, LeadListState>(
    'loads the first page and emits loaded leads',
    build: () {
      when(
        () => repository.getLeads(
          actor: actor,
          page: 1,
          query: '',
          forceRefresh: false,
        ),
      ).thenAnswer(
        (_) async => LeadPage(items: [_sampleLead], page: 1, hasMore: false),
      );
      return LeadListCubit(repository: repository, actor: actor);
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<LeadListState>().having(
        (state) => state.status,
        'status',
        LeadLoadStatus.loading,
      ),
      isA<LeadListState>().having((state) => state.leads, 'leads', [
        _sampleLead,
      ]),
    ],
  );

  blocTest<LeadListCubit, LeadListState>(
    'uses the cached page and displays offline state',
    build: () {
      when(
        () => repository.getLeads(
          actor: actor,
          page: 1,
          query: '',
          forceRefresh: false,
        ),
      ).thenAnswer(
        (_) async => LeadPage(
          items: [_sampleLead],
          page: 1,
          hasMore: false,
          isOffline: true,
        ),
      );
      return LeadListCubit(repository: repository, actor: actor);
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<LeadListState>(),
      isA<LeadListState>().having((state) => state.isOffline, 'offline', true),
    ],
  );
}

final _sampleLead = Lead(
  id: 'lead-1',
  name: 'Sample',
  company: 'Store',
  phone: '9876543210',
  status: LeadStatus.newLead,
  assignedTo: 'rep1@tyrios.test',
  version: 1,
  updatedAt: DateTime.utc(2026),
);
