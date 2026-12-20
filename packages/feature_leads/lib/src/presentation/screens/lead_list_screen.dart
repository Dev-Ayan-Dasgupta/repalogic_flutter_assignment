import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:design_system/design_system.dart';

import 'package:core_localization/core_localization.dart';

import '../../domain/entities/lead.dart';
import '../../domain/repositories/lead_repository.dart';
import '../bloc/lead_list_cubit.dart';
import '../widgets/lead_status_pill.dart';

class LeadListScreen extends StatefulWidget {
  const LeadListScreen({
    super.key,
    required this.actor,
    required this.repository,
    required this.onLogout,
  });
  final LeadActor actor;
  final LeadRepository repository;
  final Future<void> Function() onLogout;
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
      if (results.any((result) => result != ConnectivityResult.none)) {
        _cubit.sync();
      }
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
              tooltip: 'Settings',
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => context.push('/settings'),
            ),
            IconButton(
              tooltip: strings.logout,
              icon: const Icon(Icons.logout_rounded),
              onPressed: _confirmLogout,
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
                onTapOutside: (_) =>
                    FocusManager.instance.primaryFocus?.unfocus(),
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
                  if (state.isOffline) {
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
                  }
                  return _content(state, strings);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmLogout() async {
    final strings = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.confirmLogoutTitle),
        content: Text(strings.confirmLogoutMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(strings.confirmLogout),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await widget.onLogout();
    }
  }

  Widget _content(LeadListState state, AppLocalizations strings) {
    if (state.status == LeadLoadStatus.loading && state.leads.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.status == LeadLoadStatus.failure) {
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
    }
    if (state.leads.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _cubit.load(refresh: true),
        child: ListView(
          children: [
            SizedBox(height: 280, child: Center(child: Text(strings.noLeads))),
          ],
        ),
      );
    }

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
              color: Theme.of(context).colorScheme.surface,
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${lead.company}  ·  ${lead.phone}\n${lead.assignedTo}',
                        style: TextStyle(
                          height: 1.5,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'ID: ${lead.id}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: 'Copy lead ID',
                            icon: const Icon(Icons.copy, size: 18),
                            onPressed: () async {
                              await Clipboard.setData(
                                ClipboardData(text: lead.id),
                              );
                              if (mounted) {
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    const SnackBar(
                                      content: Text('Lead ID copied'),
                                    ),
                                  );
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                trailing: LeadStatusPill(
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
