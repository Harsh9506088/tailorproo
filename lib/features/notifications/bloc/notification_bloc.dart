import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/notifications/models/notification_payload.dart';
import '../../../core/notifications/notification_service.dart';

part 'notification_event.dart';
part 'notification_state.dart';

/// Bridges [NotificationService]'s raw streams into clean BLoC
/// events/states so the rest of the app only ever talks to the BLoC —
/// never to FirebaseMessaging / flutter_local_notifications directly.
class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final NotificationService _service;

  StreamSubscription<NotificationPayload>? _foregroundSub;
  StreamSubscription<NotificationPayload>? _tapSub;
  StreamSubscription<String>? _tokenSub;

  NotificationBloc({NotificationService? service})
      : _service = service ?? NotificationService(),
        super(const NotificationState()) {
    on<NotificationStarted>(_onStarted);
    on<_NotificationReceived>(_onReceived);
    on<_NotificationTapped>(_onTapped);
    on<_TokenRefreshed>(_onTokenRefreshed);
    on<SubscribeToTopic>(_onSubscribe);
    on<UnsubscribeFromTopic>(_onUnsubscribe);
    on<NotificationTapHandled>(_onTapHandled);
  }

  Future<void> _onStarted(
    NotificationStarted event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      // NotificationService.initialize() should already have been called
      // once in main() before runApp(). Calling it again here is a no-op
      // thanks to the `_initialized` guard — safe either way.
      await _service.initialize();

      // Bridge service streams -> bloc events. We funnel through `add()`
      // instead of emitting directly from the stream callback, because
      // emit() is only valid synchronously inside an event handler.
      _foregroundSub = _service.onForegroundMessage.listen(
        (payload) => add(_NotificationReceived(payload)),
      );
      _tapSub = _service.onNotificationTap.listen(
        (payload) => add(_NotificationTapped(payload)),
      );
      _tokenSub = _service.onTokenRefresh.listen(
        (token) => add(_TokenRefreshed(token)),
      );

      emit(state.copyWith(
        status: NotificationStatus.ready,
        fcmToken: _service.fcmToken,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: NotificationStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  void _onReceived(
    _NotificationReceived event,
    Emitter<NotificationState> emit,
  ) {
    emit(state.copyWith(lastReceived: event.payload));
  }

  void _onTapped(
    _NotificationTapped event,
    Emitter<NotificationState> emit,
  ) {
    // Router/UI layer should listen for pendingNavigation changes and
    // navigate accordingly, then dispatch NotificationTapHandled.
    emit(state.copyWith(pendingNavigation: event.payload));
  }

  void _onTokenRefreshed(
    _TokenRefreshed event,
    Emitter<NotificationState> emit,
  ) {
    emit(state.copyWith(fcmToken: event.token));
    // TODO: push event.token to your backend here (or via a repository).
  }

  Future<void> _onSubscribe(
    SubscribeToTopic event,
    Emitter<NotificationState> emit,
  ) async {
    await _service.subscribeToTopic(event.topic);
  }

  Future<void> _onUnsubscribe(
    UnsubscribeFromTopic event,
    Emitter<NotificationState> emit,
  ) async {
    await _service.unsubscribeFromTopic(event.topic);
  }

  void _onTapHandled(
    NotificationTapHandled event,
    Emitter<NotificationState> emit,
  ) {
    emit(state.copyWith(clearPendingNavigation: true));
  }

  @override
  Future<void> close() {
    _foregroundSub?.cancel();
    _tapSub?.cancel();
    _tokenSub?.cancel();
    return super.close();
  }
}
