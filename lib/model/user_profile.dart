/// Data profil pengguna (saat ini menggunakan akun dummy lokal).
class UserProfile {
  const UserProfile({
    required this.id,
    required this.username,
    required this.displayName,
    required this.bio,
    required this.createdAt,
    this.isDummy = true,
  });

  final int id;
  final String username;
  final String displayName;
  final String bio;
  final DateTime createdAt;
  final bool isDummy;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'username': username,
      'display_name': displayName,
      'bio': bio,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory UserProfile.fromMap(
    Map<String, Object?> map, {
    bool isDummy = true,
  }) {
    final createdAtRaw = map['created_at'] as String?;
    return UserProfile(
      id: (map['id'] as num).toInt(),
      username: map['username'] as String,
      displayName: map['display_name'] as String,
      bio: map['bio'] as String,
      createdAt: (createdAtRaw != null ? DateTime.tryParse(createdAtRaw) : null) ??
          DateTime.now(),
      isDummy: isDummy,
    );
  }
}
