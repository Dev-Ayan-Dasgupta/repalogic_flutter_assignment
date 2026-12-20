import 'lead_model.dart';

class LeadSyncOperationModel {
  const LeadSyncOperationModel({
    required this.operationId,
    required this.type,
    required this.lead,
    this.conflict = false,
    this.attempts = 0,
    this.conflictMessage,
  });

  final String operationId;
  final String type;
  final LeadModel lead;
  final bool conflict;
  final int attempts;
  final String? conflictMessage;

  factory LeadSyncOperationModel.fromMap(Map<String, dynamic> map) =>
      LeadSyncOperationModel(
        operationId: map['operationId'] as String,
        type: map['type'] as String,
        lead: LeadModel.fromJson(
          Map<String, dynamic>.from(map['payload'] as Map),
        ),
        conflict: map['conflict'] as bool? ?? false,
        attempts: map['attempts'] as int? ?? 0,
        conflictMessage: map['conflictMessage'] as String?,
      );

  LeadSyncOperationModel copyWith({
    bool? conflict,
    int? attempts,
    String? conflictMessage,
  }) => LeadSyncOperationModel(
    operationId: operationId,
    type: type,
    lead: lead,
    conflict: conflict ?? this.conflict,
    attempts: attempts ?? this.attempts,
    conflictMessage: conflictMessage ?? this.conflictMessage,
  );

  Map<String, dynamic> toMap() => {
    'operationId': operationId,
    'type': type,
    'payload': lead.toJson(),
    'conflict': conflict,
    'attempts': attempts,
    if (conflictMessage != null) 'conflictMessage': conflictMessage,
  };
}
