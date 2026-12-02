import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/network/api_exceptions.dart';
import '../data/models/login_model.dart';
import '../data/repository/auth_repository.dart';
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
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_token', data.accessToken);
    await prefs.setString('refresh_token', data.refreshToken);
    await prefs.setInt('user_id', data.user.id);
    await prefs.setInt('shop_id', data.user.shopId);
    await prefs.setString('user_role', data.user.role);
  }
}
