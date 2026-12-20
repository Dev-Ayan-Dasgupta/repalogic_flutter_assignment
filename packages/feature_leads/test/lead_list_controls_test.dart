import 'package:connectivity_plus_platform_interface/connectivity_plus_platform_interface.dart';
import 'package:feature_leads/feature_leads.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:core_localization/core_localization.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements LeadRepository {}

class _FakeConnectivity extends ConnectivityPlatform {
  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      const Stream<List<ConnectivityResult>>.empty();

  @override
  Future<List<ConnectivityResult>> checkConnectivity() async => [
    ConnectivityResult.none,
  ];
}

void main() {
  const actor = LeadActor(email: 'rep1@tyrios.test', isManager: true);
  late _MockRepository repository;
  late ConnectivityPlatform originalConnectivity;

  setUp(() {
    originalConnectivity = ConnectivityPlatform.instance;
    ConnectivityPlatform.instance = _FakeConnectivity();
    repository = _MockRepository();
    when(() => repository.conflicts).thenReturn([]);
    when(
      () => repository.getLeads(
        actor: actor,
        page: 1,
        query: '',
        forceRefresh: false,
      ),
    ).thenAnswer(
      (_) async => LeadPage(
        items: [
          _lead('zeta', LeadStatus.contacted, DateTime.utc(2026, 3)),
          _lead('Alpha', LeadStatus.newLead, DateTime.utc(2026, 1)),
          _lead('beta', LeadStatus.contacted, DateTime.utc(2026, 2)),
        ],
        page: 1,
        hasMore: false,
      ),
    );
  });

  tearDown(() => ConnectivityPlatform.instance = originalConnectivity);

  testWidgets('filters by status and sorts leads by name', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_app(actor, repository));
    await tester.pumpAndSettle();

    expect(_leadTitles(), ['zeta', 'beta', 'Alpha']);

    await tester.tap(find.text('All statuses'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Contacted').last);
    await tester.pumpAndSettle();
    expect(_leadTitles(), ['zeta', 'beta']);

    await tester.tap(find.text('Recently updated'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Name A–Z'));
    await tester.pumpAndSettle();
    expect(_leadTitles(), ['beta', 'zeta']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dropdown controls fit a narrow phone width', (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_app(actor, repository));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}

Widget _app(LeadActor actor, LeadRepository repository) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: LeadListScreen(
    actor: actor,
    repository: repository,
    onLogout: () async {},
  ),
);

List<String> _leadTitles() => find
    .byType(ListTile)
    .evaluate()
    .map((element) => (element.widget as ListTile).title! as Text)
    .map((text) => text.data!)
    .toList();

Lead _lead(String name, LeadStatus status, DateTime updatedAt) => Lead(
  id: name,
  name: name,
  company: 'Example Co',
  phone: '1234567890',
  status: status,
  assignedTo: 'rep1@tyrios.test',
  version: 1,
  updatedAt: updatedAt,
);
