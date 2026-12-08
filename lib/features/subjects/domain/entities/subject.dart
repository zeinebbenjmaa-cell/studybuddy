import 'dart:typed_data';

import 'package:equatable/equatable.dart';

class Subject extends Equatable {
  const Subject({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.createdAt,
    this.cover,
  });

  final String id;
  final String name;

  /// ARGB color, one of `SubjectRules.palette`.
  final int colorValue;
  final DateTime createdAt;

  /// Cover picture (JPEG bytes), or null to show the initial (F4).
  final Uint8List? cover;

  @override
  List<Object?> get props => [id, name, colorValue, createdAt, cover];
}
