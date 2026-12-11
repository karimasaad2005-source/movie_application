import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/profile_repository.dart';
import '../../data/user_profile.dart';

sealed class ProfileEvent {}

class ProfileStarted extends ProfileEvent {}

class ProfileUpdateSubmitted extends ProfileEvent {
  ProfileUpdateSubmitted({
    required this.name,
    required this.phone,
    required this.avaterId,
  });

  final String name;
  final String phone;
  final int avaterId;
}

sealed class ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileFailure extends ProfileState {
  ProfileFailure(this.message);
  final String message;
}

class ProfileLoaded extends ProfileState {
  ProfileLoaded(this.profile);
  final UserProfile profile;
}

class ProfileSaving extends ProfileLoaded {
  ProfileSaving(super.profile);
}

class ProfileSaved extends ProfileLoaded {
  ProfileSaved(super.profile, this.message);
  final String message;
}

class ProfileSaveFailure extends ProfileLoaded {
  ProfileSaveFailure(super.profile, this.message);
  final String message;
}

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc(this._repository) : super(ProfileLoading()) {
    on<ProfileStarted>(_onStarted);
    on<ProfileUpdateSubmitted>(_onUpdate);
  }

  final ProfileRepository _repository;

  Future<void> _onStarted(
      ProfileStarted event,
      Emitter<ProfileState> emit,
      ) async {
    emit(ProfileLoading());
    try {
      emit(ProfileLoaded(await _repository.getProfile()));
    } on ApiException catch (e) {
      emit(ProfileFailure(e.message));
    } catch (_) {
      emit(ProfileFailure('Something went wrong'));
    }
  }

  Future<void> _onUpdate(
      ProfileUpdateSubmitted event,
      Emitter<ProfileState> emit,
      ) async {
    final current = state;
    if (current is! ProfileLoaded) return;

    emit(ProfileSaving(current.profile));
    try {
      final message = await _repository.updateProfile(
        name: event.name,
        phone: event.phone,
        avaterId: event.avaterId,
      );
      final fresh = await _repository.getProfile();
      emit(ProfileSaved(fresh, message));
    } on ApiException catch (e) {
      emit(ProfileSaveFailure(current.profile, e.message));
    } catch (_) {
      emit(ProfileSaveFailure(current.profile, 'Something went wrong'));
    }
  }
}