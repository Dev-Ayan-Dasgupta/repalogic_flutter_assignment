import 'package:feature_leads/feature_leads.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:repalogic_flutter_assignment/l10n/app_localizations.dart';
import 'package:repalogic_flutter_assignment/screens/lead_form_screen.dart';

class _UnusedRepository implements LeadRepository {
  @override
  List<Map<String, dynamic>> get conflicts => [];
  @override
  Future<LeadPage> getLeads({
    required LeadActor actor,
    required int page,
    String query = '',
    bool forceRefresh = false,
  }) => throw UnimplementedError();
  @override
  Future<void> saveLead({
    required Lead lead,
    required LeadActor actor,
    required bool isNew,
  }) => throw StateError('Invalid form should not save');
  @override
  Future<SyncSummary> syncPending(LeadActor actor) =>
      throw UnimplementedError();
}

void main() {
  testWidgets('lead form validates required fields and Indian mobile number', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: LeadFormScreen(
          actor: const LeadActor(email: 'rep1@tyrios.test', isManager: false),
          repository: _UnusedRepository(),
        ),
      ),
    );

    await tester.tap(find.text('Save lead'));
    await tester.pump();

    expect(find.text('This field is required'), findsNWidgets(2));
    expect(
      find.text('Enter a valid 10-digit Indian mobile number'),
      findsOneWidget,
    );
  });
}
