import 'package:equatable/equatable.dart';

enum LeadStatus { newLead, contacted, qualified, won, lost }

extension LeadStatusJson on LeadStatus {
  String get json => switch (this) {
    LeadStatus.newLead => 'new',
    LeadStatus.contacted => 'contacted',
    LeadStatus.qualified => 'qualified',
    LeadStatus.won => 'won',
    LeadStatus.lost => 'lost',
  };

  static LeadStatus parse(String value) => switch (value) {
    'contacted' => LeadStatus.contacted,
    'qualified' => LeadStatus.qualified,
    'won' => LeadStatus.won,
    'lost' => LeadStatus.lost,
    _ => LeadStatus.newLead,
  };
}

class Lead extends Equatable {
  const Lead({
    required this.id,
    required this.name,
    required this.company,
    required this.phone,
    required this.status,
    required this.assignedTo,
    required this.version,
    required this.updatedAt,
  });
  final String id;
  final String name;
  final String company;
  final String phone;
  final LeadStatus status;
  final String assignedTo;
  final int version;
  final DateTime updatedAt;

  factory Lead.fromJson(Map<String, dynamic> json) => Lead(
    id: json['id'] as String,
    name: json['name'] as String,
    company: json['company'] as String,
    phone: json['phone'] as String,
    status: LeadStatusJson.parse(json['status'] as String),
    assignedTo: json['assignedTo'] as String,
    version: json['version'] as int? ?? 1,
    updatedAt:
        DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'company': company,
    'phone': phone,
    'status': status.json,
    'assignedTo': assignedTo,
    'version': version,
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  Lead copyWith({
    String? name,
    String? company,
    String? phone,
    LeadStatus? status,
  }) => Lead(
    id: id,
    name: name ?? this.name,
    company: company ?? this.company,
    phone: phone ?? this.phone,
    status: status ?? this.status,
    assignedTo: assignedTo,
    version: version,
    updatedAt: updatedAt,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    company,
    phone,
    status,
    assignedTo,
    version,
    updatedAt,
  ];
}

class LeadActor {
  const LeadActor({required this.email, required this.isManager});
  final String email;
  final bool isManager;
}
