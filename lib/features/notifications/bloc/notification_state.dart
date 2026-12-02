part of 'notification_bloc.dart';

enum NotificationStatus { initial, ready, error }

class NotificationState extends Equatable {
  final NotificationStatus status;
  final String? fcmToken;

  /// Latest push received while app was in the foreground (for showing an
  /// in-app banner/snackbar, updating an unread badge, etc.).
  final NotificationPayload? lastReceived;

  /// Set when the user taps a notification and needs to be routed
  /// somewhere. The UI/router should consume this and then dispatch
  /// [NotificationTapHandled] to clear it.
  final NotificationPayload? pendingNavigation;

  final String? errorMessage;

  const NotificationState({
    this.status = NotificationStatus.initial,
    this.fcmToken,
    this.lastReceived,
    this.pendingNavigation,
    this.errorMessage,
  });

  NotificationState copyWith({
    NotificationStatus? status,
    String? fcmToken,
    NotificationPayload? lastReceived,
    NotificationPayload? pendingNavigation,
    bool clearPendingNavigation = false,
    String? errorMessage,
  }) {
    return NotificationState(
      status: status ?? this.status,
      fcmToken: fcmToken ?? this.fcmToken,
      lastReceived: lastReceived ?? this.lastReceived,
      pendingNavigation: clearPendingNavigation
          ? null
          : (pendingNavigation ?? this.pendingNavigation),
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props =>
      [status, fcmToken, lastReceived, pendingNavigation, errorMessage];
}
