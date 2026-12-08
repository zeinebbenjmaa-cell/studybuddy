import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/get_current_user.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/update_display_name.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._getCurrentUser, this._updateDisplayName, this._signOut)
      : super(const ProfileState());

  final GetCurrentUser _getCurrentUser;
  final UpdateDisplayName _updateDisplayName;
  final SignOut _signOut;

  void load() {
    emit(const ProfileState(status: ProfileStatus.loading));
    final user = _getCurrentUser();
    if (user == null) {
      emit(
        const ProfileState(
          status: ProfileStatus.failure,
          errorMessage: 'You are signed out.',
        ),
      );
      return;
    }
    emit(ProfileState(status: ProfileStatus.loaded, user: user));
  }

  Future<void> save(String displayName) async {
    emit(state.copyWith(status: ProfileStatus.saving));
    try {
      final user = await _updateDisplayName(displayName);
      if (isClosed) return;
      emit(state.copyWith(status: ProfileStatus.saved, user: user));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(status: ProfileStatus.failure, errorMessage: f.message),
      );
    }
  }

  Future<void> signOut() async {
    try {
      await _signOut();
      if (isClosed) return;
      emit(state.copyWith(status: ProfileStatus.signedOut));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(status: ProfileStatus.failure, errorMessage: f.message),
      );
    }
  }
}
