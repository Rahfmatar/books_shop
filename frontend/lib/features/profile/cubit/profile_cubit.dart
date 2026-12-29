import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/profile_service.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final ProfileService _profileService;

  ProfileCubit(this._profileService) : super(ProfileInitial());

  Future<void> getProfile({bool forceRefresh = false}) async {
    //اذا البيانات محملة مسبقاً لا ترجع تطلبها من السيرفير
    if (!forceRefresh && (state is ProfileSuccess || state is ProfileLoading)) {
      return;
    }
    emit(ProfileLoading());
    try {
      final user = await _profileService.getProfile();
      emit(ProfileSuccess(user));
    } catch (e) {
      debugPrint('profile Error: $e');
      emit(ProfileError('profile.load_error'));
    }
  }

  Future<void> updateProfile({String? name, String? phone}) async {
    emit(ProfileLoading());
    try {
      final updatedUser = await _profileService.updateProfile(
        name: name,
        phone: phone,
      );
      emit(ProfileSuccess(updatedUser));
    } catch (e) {
      debugPrint('Update Profile Error: $e');
      emit(ProfileError('profile.update_error'));
    }
  }

  Future<void> logout() async {
    emit(ProfileLogoutLoading());
    await _profileService.logout();
    emit(ProfileLogoutSuccess());
  }
}
