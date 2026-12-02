/// Represents a normalized notification payload, whether it came from
/// FCM's `notification` block, the `data` block, or a local notification.
///
/// Keep this model in sync with whatever keys your backend sends inside
/// the FCM `data` payload (e.g. `type`, `route`, `id`).
class NotificationPayload {
  final String? title;
  final String? body;
  final String? imageUrl;

  /// Free-form data sent from the backend, used for deep-linking / routing.
  final Map<String, dynamic> data;

  /// Example: "order_update", "chat_message", "promo" — used to decide
  /// where to navigate when the notification is tapped.
  final String type;

  const NotificationPayload({
    this.title,
    this.body,
    this.imageUrl,
    this.data = const {},
    this.type = 'general',
  });

  factory NotificationPayload.fromRemoteMessageMap({
    required Map<String, dynamic> data,
    String? title,
    String? body,
    String? imageUrl,
  }) {
    return NotificationPayload(
      title: title ?? data['title'] as String?,
      body: body ?? data['body'] as String?,
      imageUrl: imageUrl ?? data['image'] as String?,
      data: data,
      type: (data['type'] as String?) ?? 'general',
    );
  }

  factory NotificationPayload.fromJsonString(Map<String, dynamic> json) {
    return NotificationPayload(
      title: json['title'] as String?,
      body: json['body'] as String?,
      imageUrl: json['imageUrl'] as String?,
      data: (json['data'] as Map?)?.cast<String, dynamic>() ?? {},
      type: (json['type'] as String?) ?? 'general',
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'body': body,
        'imageUrl': imageUrl,
        'data': data,
        'type': type,
      };

  @override
  String toString() =>
      'NotificationPayload(type: $type, title: $title, data: $data)';
}
