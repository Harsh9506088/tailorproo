import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../Core/Network/api_exceptions.dart';
import '../Data/Repository/ProfileRepository.dart';
import 'EditProfileEvent.dart';
import 'EditProfileState.dart';

class EditProfileBloc extends Bloc<EditProfileEvent, EditProfileState> {
  EditProfileBloc(this._repository) : super(const EditProfileState()) {
    on<EditProfileSubmitted>(_onSubmitted);
  }

  final ProfileRepository _repository;

  Future<void> _onSubmitted(
      EditProfileSubmitted event,
      Emitter<EditProfileState> emit,
      ) async {
    emit(state.copyWith(status: EditProfileStatus.submitting));

    try {
      final profile = await _repository.updateProfile(
        name: event.name,
        mobileNumber: event.mobileNumber,
        password: event.password,
        confirmPassword: event.confirmPassword,
        shopName: event.shopName,
        shopAddress: event.shopAddress,
        shopLogo: event.shopLogo,
      );
      emit(state.copyWith(status: EditProfileStatus.success, profile: profile));
    } on ApiException catch (e) {
      emit(state.copyWith(status: EditProfileStatus.failure, errorMessage: e.message));
    } catch (_) {
      emit(
        state.copyWith(
          status: EditProfileStatus.failure,
          errorMessage: 'Something went wrong. Please try again.',
        ),
      );
    }
  }
}