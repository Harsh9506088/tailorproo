import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../Constants/Local/LocaleCubit.dart';
import '../../../Core/Session/SessionManager.dart';
import '../../../Core/Network/api_exceptions.dart';
import '../Data/Models/register_model.dart';
import '../Data/repository/auth_repository.dart';
import 'register_event.dart';
import 'register_state.dart';

class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  RegisterBloc(this._repository) : super(const RegisterState()) {
    on<RegisterSubmitted>(_onSubmitted);
  }

  final AuthRepository _repository;

  Future<void> _onSubmitted(
      RegisterSubmitted event,
      Emitter<RegisterState> emit,
      ) async {
    emit(state.copyWith(status: RegisterStatus.loading));

    try {
      final result = await _repository.register(
        RegisterRequest(
          shopName: event.shopName,
          ownerName: event.ownerName,
          mobileNumber: event.mobileNumber,
          password: event.password,
          confirmPassword: event.confirmPassword,
          address: event.address,
          shopLogo: event.shopLogo,
          fcmToken: event.fcmToken,
        ),
      );

      await _saveSession(result);

      emit(state.copyWith(status: RegisterStatus.success, response: result));
    } on ApiException catch (e) {
      emit(state.copyWith(status: RegisterStatus.failure, errorMessage: e.message));
    } catch (_) {
      emit(state.copyWith(
        status: RegisterStatus.failure,
        errorMessage: 'Something went wrong. Please try again.',
      ));
    }
  }

  Future<void> _saveSession(RegisterResponse data) async {
    await SessionManager.saveSession(
      accessToken: data.accessToken,
      refreshToken: data.refreshToken,
      userId: data.user.id,
      shopId: data.shop.id,
      role: data.user.role,
    );
    LocaleCubit.syncMessageLanguage();
  }
}