class UserModel {
  final int id;
  final String username;
  final String? email;
  final String? fullName;
  final String role;

  UserModel({
    required this.id,
    required this.username,
    this.email,
    this.fullName,
    required this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      username: json['username'],
      email: json['email'],
      fullName: json['full_name'],
      role: json['role'],
    );
  }
}