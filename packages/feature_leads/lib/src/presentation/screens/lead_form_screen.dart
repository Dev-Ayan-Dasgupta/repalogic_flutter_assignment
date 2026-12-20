import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:design_system/design_system.dart';

import 'package:core_localization/core_localization.dart';
import 'package:core_network/core_network.dart';

import '../../domain/entities/lead.dart';
import '../../domain/repositories/lead_repository.dart';

class LeadFormScreen extends StatefulWidget {
  const LeadFormScreen({
    super.key,
    required this.actor,
    required this.repository,
    this.lead,
  });
  final LeadActor actor;
  final LeadRepository repository;
  final Lead? lead;
  @override
  State<LeadFormScreen> createState() => _LeadFormScreenState();
}

class _LeadFormScreenState extends State<LeadFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.lead?.name);
  late final _company = TextEditingController(text: widget.lead?.company);
  late final _phone = TextEditingController(text: widget.lead?.phone);
  late LeadStatus _status = widget.lead?.status ?? LeadStatus.newLead;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _company.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final statuses = LeadStatus.values
        .where(
          (status) =>
              widget.actor.isManager ||
              (status != LeadStatus.won && status != LeadStatus.lost),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.lead == null ? strings.newLead : widget.lead!.name),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              AppTextField(
                label: strings.name,
                controller: _name,
                validator: _required(strings),
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: strings.company,
                controller: _company,
                validator: _required(strings),
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: strings.phone,
                controller: _phone,
                keyboardType: TextInputType.phone,
                validator: (value) =>
                    value != null && AppValidators.isIndianMobile(value)
                    ? null
                    : strings.invalidPhone,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<LeadStatus>(
                initialValue: _status,
                decoration: InputDecoration(labelText: strings.status),
                items: statuses
                    .map(
                      (status) => DropdownMenuItem(
                        value: status,
                        child: Text(_statusLabel(status, strings)),
                      ),
                    )
                    .toList(),
                onChanged: (value) =>
                    setState(() => _status = value ?? _status),
              ),
              const SizedBox(height: 22),
              PrimaryButton(
                label: strings.save,
                busy: _saving,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? Function(String?) _required(AppLocalizations strings) =>
      (value) =>
          value == null || value.trim().isEmpty ? strings.requiredField : null;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final old = widget.lead;
    final lead = Lead(
      id: old?.id ?? const Uuid().v4(),
      name: _name.text.trim(),
      company: _company.text.trim(),
      phone: _phone.text.trim(),
      status: _status,
      assignedTo: old?.assignedTo ?? widget.actor.email,
      version: old?.version ?? 1,
      updatedAt: DateTime.now().toUtc(),
    );
    try {
      await widget.repository.saveLead(
        lead: lead,
        actor: widget.actor,
        isNew: old == null,
      );
      await widget.repository.syncPending(widget.actor);
      if (mounted) context.pop(true);
    } on ValidationFailure {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.managerOnlyStatus),
          ),
        );
      }
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.syncConflict)),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _statusLabel(LeadStatus status, AppLocalizations strings) =>
      switch (status) {
        LeadStatus.newLead => strings.statusNew,
        LeadStatus.contacted => strings.statusContacted,
        LeadStatus.qualified => strings.statusQualified,
        LeadStatus.won => strings.statusWon,
        LeadStatus.lost => strings.statusLost,
      };
}
