/// The kind of alert, used only to pick an icon and tint in the UI.
enum AppNotificationKind { order, offer, system }

/// A notification kept in the on-device notification center. Native push is
/// deliberately out of scope: the demo runs without network or platform
/// notification plugins.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.kind = AppNotificationKind.system,
    this.read = false,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final AppNotificationKind kind;
  final bool read;

  AppNotification copyWith({bool? read}) => AppNotification(
        id: id,
        title: title,
        body: body,
        createdAt: createdAt,
        kind: kind,
        read: read ?? this.read,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'createdAt': createdAt.toIso8601String(),
        'kind': kind.name,
        'read': read,
      };

  static AppNotification? fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final title = json['title'];
    final body = json['body'];
    final createdAt = DateTime.tryParse(json['createdAt'] as String? ?? '');
    if (id is! String || title is! String || body is! String) return null;
    if (createdAt == null) return null;
    final kindName = json['kind'];
    return AppNotification(
      id: id,
      title: title,
      body: body,
      createdAt: createdAt,
      kind: AppNotificationKind.values.firstWhere(
        (k) => k.name == kindName,
        orElse: () => AppNotificationKind.system,
      ),
      read: json['read'] == true,
    );
  }
}
