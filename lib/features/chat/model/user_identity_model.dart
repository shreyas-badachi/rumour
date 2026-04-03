class UserIdentity {
  final String id;
  final String name;
  final String avatar;

  UserIdentity({
    required this.id,
    required this.name,
    required this.avatar,
  });

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "avatar": avatar,
    };
  }

  factory UserIdentity.fromJson(
      Map<String, dynamic> json) {
    return UserIdentity(
      id: json["id"],
      name: json["name"],
      avatar: json["avatar"],
    );
  }
}