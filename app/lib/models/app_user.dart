class AppUser {
  const AppUser({required this.id, required this.name, required this.phone});

  final int id;
  final String name;
  final String phone;

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] as int,
        name: json['name'] as String,
        phone: json['phone'] as String,
      );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'phone': phone};
}
