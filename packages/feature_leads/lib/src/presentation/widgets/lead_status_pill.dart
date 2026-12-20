import 'package:core_localization/core_localization.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/lead.dart';

class LeadStatusPill extends StatelessWidget {
  const LeadStatusPill({
    super.key,
    required this.status,
    required this.strings,
  });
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
