import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_token', data.accessToken);
    await prefs.setString('refresh_token', data.refreshToken);
    await prefs.setInt('user_id', data.user.id);
    await prefs.setInt('shop_id', data.shop.id);
    await prefs.setString('user_role', data.user.role);
  }
}