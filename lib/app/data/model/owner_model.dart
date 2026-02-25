class OwnerModel {
  final int id;
  final String name;
  final String email;
  final String? avatar;

  OwnerModel({
    required this.id,
    required this.name,
    required this.email,
    this.avatar,
  });
  OwnerModel.empty({
    this.id = 0,
    this.name = "",
    this.email = "",
    this.avatar = "",
  });

  factory OwnerModel.fromJson(Map<String, dynamic> json) {
    return OwnerModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      avatar: json['avatar'] ?? "",
    );
  }
}
