class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.avaterId,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final int avaterId;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final avatar = int.tryParse(json['avaterId'].toString()) ?? 1;
    return UserProfile(
      id: json['_id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      avaterId: avatar.clamp(1, 3),
    );
  }
}