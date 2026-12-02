part of 'notification_bloc.dart';

abstract class NotificationEvent extends Equatable {
  const NotificationEvent();

  @override
  List<Object?> get props => [];
}

/// Dispatched once at app startup to init FCM + wire up internal streams.
class NotificationStarted extends NotificationEvent {
  const NotificationStarted();
}

/// Internal event fired when a push arrives while app is in foreground.
class _NotificationReceived extends NotificationEvent {
  final NotificationPayload payload;
  const _NotificationReceived(this.payload);

  @override
  List<Object?> get props => [payload];
}

/// Internal event fired when the user taps a notification
/// (foreground / background / terminated — all three funnel here).
class _NotificationTapped extends NotificationEvent {
  final NotificationPayload payload;
  const _NotificationTapped(this.payload);

  @override
  List<Object?> get props => [payload];
}

/// Internal event fired when FCM rotates the device token.
class _TokenRefreshed extends NotificationEvent {
  final String token;
  const _TokenRefreshed(this.token);

  @override
  List<Object?> get props => [token];
}

/// Dispatch to subscribe the device to a topic (e.g. "promo_offers").
class SubscribeToTopic extends NotificationEvent {
  final String topic;
  const SubscribeToTopic(this.topic);

  @override
  List<Object?> get props => [topic];
}

class UnsubscribeFromTopic extends NotificationEvent {
  final String topic;
  const UnsubscribeFromTopic(this.topic);

  @override
  List<Object?> get props => [topic];
}

/// Call after the user has "consumed" a notification tap (e.g. after your
/// router has navigated), so the UI doesn't re-navigate on rebuild.
class NotificationTapHandled extends NotificationEvent {
  const NotificationTapHandled();
}
