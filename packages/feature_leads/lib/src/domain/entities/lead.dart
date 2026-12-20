import 'package:equatable/equatable.dart';

enum LeadStatus { newLead, contacted, qualified, won, lost }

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
