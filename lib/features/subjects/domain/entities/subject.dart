import 'package:equatable/equatable.dart';

class Subject extends Equatable {
  const Subject({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.createdAt,
  });

  final String id;
  final String name;

  /// ARGB color, one of `SubjectRules.palette`.
  final int colorValue;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, name, colorValue, createdAt];
}
