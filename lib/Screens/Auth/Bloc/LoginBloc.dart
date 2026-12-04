import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../Constants/Local/LocaleCubit.dart';
import '../../../Core/Session/SessionManager.dart';
import '../../../Core/Network/api_exceptions.dart';
import '../Data/Models/login_model.dart';
import '../Data/repository/auth_repository.dart';
import 'LoginEvent.dart';
import 'LoginState.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc(this._repository) : super(const LoginState()) {
    on<LoginSubmitted>(_onSubmitted);
  }

  final AuthRepository _repository;

  Future<void> _onSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    emit(state.copyWith(status: LoginStatus.loading));

    try {
      final result = await _repository.login(
        LoginRequest(
          mobileNumber: event.mobileNumber,
          password: event.password,
          fcmToken: event.fcmToken,
        ),
      );

      await _saveSession(result);

      emit(state.copyWith(status: LoginStatus.success, response: result));
    } on ApiException catch (e) {
      emit(
        state.copyWith(status: LoginStatus.failure, errorMessage: e.message),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: LoginStatus.failure,
          errorMessage: 'Something went wrong. Please try again.',
        ),
      );
    }
  }

  Future<void> _saveSession(LoginResponse data) async {
    await SessionManager.saveSession(
      accessToken: data.accessToken,
      refreshToken: data.refreshToken,
      userId: data.user.id,
      shopId: data.user.shopId,
      role: data.user.role,
    );
    LocaleCubit.syncMessageLanguage();
  }
}
