/// Local user profile for offline-first WordWise authentication.
class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    this.isGuest = false,
    required this.signedInAt,
  });

  final String name;
  final String email;
  final bool isGuest;
  final DateTime signedInAt;

  String get firstName {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Learner';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String get initial {
    final trimmed = name.trim();
    return trimmed.isEmpty ? 'L' : trimmed[0].toUpperCase();
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'isGuest': isGuest,
        'signedInAt': signedInAt.toIso8601String(),
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: (json['name'] as String?)?.trim().isNotEmpty == true
          ? (json['name'] as String).trim()
          : 'Learner',
      email: (json['email'] as String?) ?? '',
      isGuest: json['isGuest'] as bool? ?? false,
      signedInAt:
          DateTime.tryParse(json['signedInAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
