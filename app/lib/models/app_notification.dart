class AppNotification {
  const AppNotification(
      {required this.id, required this.title, required this.body, required this.read});

  final int id;
  final String title;
  final String body;
  final bool read;

  AppNotification markedRead() => AppNotification(id: id, title: title, body: body, read: true);

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
        id: json['id'] as int,
        title: json['title'] as String,
        body: json['body'] as String,
        read: json['read'] as bool,
      );
}
