import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';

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
    final previousState = state;
    emit(ProfileLogoutLoading());
    try {
      await _profileService.logout();
      emit(ProfileLogoutSuccess());
    } on DioException catch (e) {
      debugPrint(
        'Logout Error: ${e.type} ${e.response?.statusCode} ${e.response?.data}',
      );
      emit(ProfileError(_logoutErrorKey(e)));
      if (previousState is ProfileSuccess) {
        emit(previousState);
      }
    } catch (e, s) {
      debugPrint('Logout Error: $e\n$s');
      emit(ProfileError('profile.logout_error'));
      if (previousState is ProfileSuccess) {
        emit(previousState);
      }
    }
  }

  String _logoutErrorKey(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'profile.logout_timeout';
      case DioExceptionType.connectionError:
        return 'profile.logout_no_internet';
      default:
        break;
    }

    final status = e.response?.statusCode ?? 0;

    if (status == 401) return 'profile.logout_unauthorized';
    if (status >= 500) return 'profile.logout_server_error';
    return 'profile.logout_error';
  }
}
