class UserModel {
  const UserModel({
    required this.id,
    this.nim,
    required this.name,
    required this.email,
    this.phone,
    this.role = 'mahasiswa',
  });

  final int id;
  final String? nim;
  final String name;
  final String email;
  final String? phone;
  final String role;

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: int.parse(json['id'].toString()),
        nim: json['nim'] as String?,
        name: json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        phone: json['phone'] as String?,
        role: json['role'] as String? ?? 'mahasiswa',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'nim': nim,
        'name': name,
        'email': email,
        'phone': phone,
        'role': role,
      };
}
