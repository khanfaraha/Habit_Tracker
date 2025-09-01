class UserProfile {
  final String displayName;
  final String email;
  final String? gender;
  final Map<String, dynamic>? otherDetails;
  final bool darkMode;

  UserProfile({
    required this.displayName,
    required this.email,
    this.gender,
    this.otherDetails,
    required this.darkMode,
  });

  factory UserProfile.fromMap(Map<String, dynamic> d) => UserProfile(
    displayName: d['displayName'] ?? '',
    email: d['email'] ?? '',
    gender: d['gender'],
    otherDetails: (d['otherDetails'] as Map?)?.cast<String, dynamic>(),
    darkMode: d['darkMode'] ?? false,
  );

  Map<String, dynamic> toMap() => {
    'displayName': displayName,
    'email': email,
    'gender': gender,
    'otherDetails': otherDetails,
    'darkMode': darkMode,
  };

  UserProfile copyWith({
    String? displayName,
    String? email,
    String? gender,
    Map<String, dynamic>? otherDetails,
    bool? darkMode,
  }) => UserProfile(
    displayName: displayName ?? this.displayName,
    email: email ?? this.email,
    gender: gender ?? this.gender,
    otherDetails: otherDetails ?? this.otherDetails,
    darkMode: darkMode ?? this.darkMode,
  );
}
