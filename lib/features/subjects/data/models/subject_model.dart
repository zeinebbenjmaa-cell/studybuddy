import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/utils/picture_codec.dart';
import '../../domain/entities/subject.dart';

/// Firestore shape of `users/{uid}/subjects/{subjectId}`.
class SubjectModel {
  const SubjectModel({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.createdAt,
    this.cover,
  });

  factory SubjectModel.fromMap(String id, Map<String, Object?> map) {
    final createdAt = map['createdAt'];
    return SubjectModel(
      id: id,
      name: map['name'] as String? ?? '',
      colorValue: (map['colorValue'] as num?)?.toInt() ?? 0xFF3F51B5,
      // A server timestamp is null locally until the write is confirmed.
      createdAt: createdAt is Timestamp ? createdAt.toDate() : DateTime.now(),
      cover: PictureCodec.decode(map['cover']),
    );
  }

  final String id;
  final String name;
  final int colorValue;
  final DateTime createdAt;
  final Uint8List? cover;

  /// Fields written on create and rename. `createdAt` is added by the
  /// repository as a server timestamp.
  Map<String, Object?> toMap() => {'name': name, 'colorValue': colorValue};

  Subject toEntity() => Subject(
        id: id,
        name: name,
        colorValue: colorValue,
        createdAt: createdAt,
        cover: cover,
      );
}
