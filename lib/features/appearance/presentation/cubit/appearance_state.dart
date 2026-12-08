import 'package:equatable/equatable.dart';

import '../../domain/entities/appearance.dart';

class AppearanceState extends Equatable {
  const AppearanceState({
    this.appearance = const Appearance(),
    this.actionError,
  });

  final Appearance appearance;

  /// Why a save failed (shown once in a snackbar).
  final String? actionError;

  @override
  List<Object?> get props => [appearance, actionError];
}
