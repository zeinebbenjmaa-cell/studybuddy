import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../auth/domain/usecases/watch_auth_state.dart';
import '../../domain/entities/appearance.dart';
import '../../domain/usecases/save_theme.dart';
import '../../domain/usecases/set_home_banner.dart';
import '../../domain/usecases/set_profile_photo.dart';
import '../../domain/usecases/watch_appearance.dart';
import 'appearance_state.dart';

/// App-wide look. Follows the signed-in user; signed out, the defaults.
class AppearanceCubit extends Cubit<AppearanceState> {
  AppearanceCubit(
    this._watchAuthState,
    this._watchAppearance,
    this._saveTheme,
    this._setProfilePhoto,
    this._setHomeBanner,
  ) : super(const AppearanceState());

  final WatchAuthState _watchAuthState;
  final WatchAppearance _watchAppearance;
  final SaveTheme _saveTheme;
  final SetProfilePhoto _setProfilePhoto;
  final SetHomeBanner _setHomeBanner;
  StreamSubscription<AppUser?>? _authSubscription;
  StreamSubscription<Appearance>? _appearanceSubscription;

  void start() {
    _authSubscription ??= _watchAuthState().listen(_onUser);
  }

  /// Switches synchronously, so a quick sign-out can't be overtaken by the
  /// previous user's stream.
  void _onUser(AppUser? user) {
    unawaited(_appearanceSubscription?.cancel());
    _appearanceSubscription = null;
    if (isClosed) return;
    if (user == null) return emit(const AppearanceState());
    _appearanceSubscription = _watchAppearance().listen(
      (appearance) => emit(AppearanceState(appearance: appearance)),
      // Keep the current look; the next snapshot will correct it.
      onError: (Object _) {},
    );
  }

  Future<void> setColor(int colorValue) =>
      _apply(state.appearance.copyWith(colorValue: colorValue), _saveCurrent);

  Future<void> setMode(AppearanceMode mode) =>
      _apply(state.appearance.copyWith(mode: mode), _saveCurrent);

  Future<void> setPhoto(Uint8List? bytes) => _apply(
        state.appearance.copyWith(photo: () => bytes),
        () => _setProfilePhoto(bytes),
      );

  Future<void> setBanner(Uint8List? bytes) => _apply(
        state.appearance.copyWith(banner: () => bytes),
        () => _setHomeBanner(bytes),
      );

  Future<void> _saveCurrent() => _saveTheme(
        colorValue: state.appearance.colorValue,
        mode: state.appearance.mode,
      );

  /// Shows [next] at once, then saves it. On failure, goes back and
  /// emits the error once.
  Future<void> _apply(Appearance next, Future<void> Function() save) async {
    final previous = state.appearance;
    emit(AppearanceState(appearance: next));
    try {
      await save();
    } on Failure catch (f) {
      if (isClosed) return;
      emit(AppearanceState(appearance: previous, actionError: f.message));
      emit(AppearanceState(appearance: previous));
    }
  }

  @override
  Future<void> close() async {
    await _authSubscription?.cancel();
    await _appearanceSubscription?.cancel();
    return super.close();
  }
}
