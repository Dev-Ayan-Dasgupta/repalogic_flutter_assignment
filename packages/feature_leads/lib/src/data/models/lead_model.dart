import '../../domain/entities/lead.dart';

class LeadModel extends Lead {
  const LeadModel({
    required super.id,
    required super.name,
    required super.company,
    required super.phone,
    required super.status,
    required super.assignedTo,
    required super.version,
    required super.updatedAt,
  });

  factory LeadModel.fromEntity(Lead lead) => LeadModel(
    id: lead.id,
    name: lead.name,
    company: lead.company,
    phone: lead.phone,
    status: lead.status,
    assignedTo: lead.assignedTo,
    version: lead.version,
    updatedAt: lead.updatedAt,
  );

  factory LeadModel.fromJson(Map<String, dynamic> json) => LeadModel(
    id: json['id'] as String,
    name: json['name'] as String,
    company: json['company'] as String,
    phone: json['phone'] as String,
    status: _parseStatus(json['status'] as String),
    assignedTo: json['assignedTo'] as String,
    version: json['version'] as int? ?? 1,
    updatedAt:
        DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0),
  );

  Lead toEntity() => Lead(
    id: id,
    name: name,
    company: company,
    phone: phone,
    status: status,
    assignedTo: assignedTo,
    version: version,
    updatedAt: updatedAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'company': company,
    'phone': phone,
    'status': _statusName(status),
    'assignedTo': assignedTo,
    'version': version,
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  static LeadStatus _parseStatus(String value) => switch (value) {
    'contacted' => LeadStatus.contacted,
    'qualified' => LeadStatus.qualified,
    'won' => LeadStatus.won,
    'lost' => LeadStatus.lost,
    _ => LeadStatus.newLead,
  };

  static String _statusName(LeadStatus value) => switch (value) {
    LeadStatus.newLead => 'new',
    LeadStatus.contacted => 'contacted',
    LeadStatus.qualified => 'qualified',
    LeadStatus.won => 'won',
    LeadStatus.lost => 'lost',
  };
}
