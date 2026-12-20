import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_leads/feature_leads.dart';
import 'package:design_system/design_system.dart';

import '../l10n/app_localizations.dart';

class LeadListScreen extends StatefulWidget {
  const LeadListScreen({
    super.key,
    required this.actor,
    required this.repository,
  });
  final LeadActor actor;
  final LeadRepository repository;
  @override
  State<LeadListScreen> createState() => _LeadListScreenState();
}

class _LeadListScreenState extends State<LeadListScreen> {
  late final LeadListCubit _cubit;
  late final StreamSubscription<List<ConnectivityResult>>
  _connectivitySubscription;
  final _search = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _cubit = LeadListCubit(repository: widget.repository, actor: widget.actor)
      ..load();
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((
      results,
    ) {
      if (results.any((result) => result != ConnectivityResult.none))
        _cubit.sync();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    _connectivitySubscription.cancel();
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(
          title: Text(strings.leadsTitle),
          actions: [
            IconButton(
              tooltip: strings.logout,
              icon: const Icon(Icons.logout_rounded),
              onPressed: () => context.read<AuthCubit>().logout(),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () async {
            await context.push('/leads/new');
            if (mounted) _cubit.load(refresh: true);
          },
          icon: const Icon(Icons.add),
          label: Text(strings.newLead),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: TextField(
                controller: _search,
                onChanged: (value) {
                  _debounce?.cancel();
                  _debounce = Timer(
                    const Duration(milliseconds: 300),
                    () => _cubit.load(refresh: true, query: value),
                  );
                },
                decoration: InputDecoration(
                  hintText: strings.searchLeads,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _search.clear();
                            _cubit.load(refresh: true, query: '');
                          },
                          icon: const Icon(Icons.close),
                        ),
                ),
              ),
            ),
            Expanded(
              child: BlocBuilder<LeadListCubit, LeadListState>(
                builder: (context, state) {
                  if (state.isOffline)
                    return Column(
                      children: [
                        Container(
                          width: double.infinity,
                          color: const Color(0xFFFFF1CC),
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          child: Text(
                            strings.offline,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: AppColors.warning),
                          ),
                        ),
                        Expanded(child: _content(state, strings)),
                      ],
                    );
                  return _content(state, strings);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(LeadListState state, AppLocalizations strings) {
    if (state.status == LeadLoadStatus.loading && state.leads.isEmpty)
      return const Center(child: CircularProgressIndicator());
    if (state.status == LeadLoadStatus.failure)
      return RefreshIndicator(
        onRefresh: () => _cubit.load(refresh: true),
        child: ListView(
          children: [
            SizedBox(
              height: 280,
              child: Center(child: Text(strings.loadError)),
            ),
          ],
        ),
      );
    if (state.leads.isEmpty)
      return RefreshIndicator(
        onRefresh: () => _cubit.load(refresh: true),
        child: ListView(
          children: [
            SizedBox(height: 280, child: Center(child: Text(strings.noLeads))),
          ],
        ),
      );

    return RefreshIndicator(
      onRefresh: () => _cubit.load(refresh: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        children: [
          if (state.conflicts.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1CC),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.sync_problem, color: AppColors.warning),
                  const SizedBox(width: 10),
                  Expanded(child: Text(strings.syncConflict)),
                ],
              ),
            ),
          ...state.leads.map(
            (lead) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              elevation: 0,
              color: Colors.white,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                title: Text(
                  lead.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Text(
                    '${lead.company}  ·  ${lead.phone}\n${lead.assignedTo}',
                    style: const TextStyle(height: 1.5, color: AppColors.muted),
                  ),
                ),
                trailing: _StatusPill(
                  status: lead.status,
                  strings: AppLocalizations.of(context)!,
                ),
                onTap: () async {
                  await context.push('/leads/${lead.id}', extra: lead);
                  if (mounted) _cubit.load(refresh: true);
                },
              ),
            ),
          ),
          if (state.hasMore)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Center(
                child: TextButton(
                  onPressed: () => _cubit.load(),
                  child: Text(strings.loadMore),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status, required this.strings});
  final LeadStatus status;
  final AppLocalizations strings;
  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      LeadStatus.newLead => (strings.statusNew, AppColors.brand),
      LeadStatus.contacted => (strings.statusContacted, AppColors.warning),
      LeadStatus.qualified => (strings.statusQualified, AppColors.success),
      LeadStatus.won => (strings.statusWon, AppColors.success),
      LeadStatus.lost => (strings.statusLost, AppColors.danger),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
