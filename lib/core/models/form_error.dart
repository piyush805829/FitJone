import 'package:flutter/foundation.dart';

enum FormErrorSeverity { minor, moderate, severe }

@immutable
class FormError {
  const FormError({
    required this.errorCode,
    required this.description,
    this.severity = FormErrorSeverity.moderate,
    this.affectedJoint,
    this.timestampMs,
  });

  final String errorCode;
  final String description;
  final FormErrorSeverity severity;
  final String? affectedJoint;
  final int? timestampMs;

  factory FormError.fromJson(Map<String, dynamic> json) => FormError(
        errorCode: json['errorCode'] as String,
        description: json['description'] as String,
        severity: FormErrorSeverity.values.firstWhere(
          (s) => s.name == (json['severity'] as String?),
          orElse: () => FormErrorSeverity.moderate,
        ),
        affectedJoint: json['affectedJoint'] as String?,
        timestampMs: json['timestampMs'] as int?,
      );

  Map<String, dynamic> toJson() => {
        'errorCode': errorCode,
        'description': description,
        'severity': severity.name,
        'affectedJoint': affectedJoint,
        'timestampMs': timestampMs,
      };

  FormError copyWith({
    String? errorCode,
    String? description,
    FormErrorSeverity? severity,
    String? affectedJoint,
    int? timestampMs,
  }) =>
      FormError(
        errorCode: errorCode ?? this.errorCode,
        description: description ?? this.description,
        severity: severity ?? this.severity,
        affectedJoint: affectedJoint ?? this.affectedJoint,
        timestampMs: timestampMs ?? this.timestampMs,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FormError &&
          runtimeType == other.runtimeType &&
          errorCode == other.errorCode &&
          severity == other.severity;

  @override
  int get hashCode => Object.hash(errorCode, severity);
}
