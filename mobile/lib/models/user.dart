class UserPreferences {
  final String city;
  final int radiusKm;
  final String? budget;
  final String homeStyle;
  final bool onboardingCompleted;
  final List<String> interests;

  const UserPreferences({
    required this.city,
    required this.radiusKm,
    required this.budget,
    required this.homeStyle,
    required this.onboardingCompleted,
    required this.interests,
  });

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    return UserPreferences(
      city: json['city'] as String? ?? 'Lyon',
      radiusKm: json['radiusKm'] as int? ?? 5,
      budget: json['budget'] as String?,
      homeStyle: json['homeStyle'] as String? ?? 'feed',
      onboardingCompleted: json['onboardingCompleted'] as bool? ?? false,
      interests: (json['interests'] as List? ?? []).map((e) => e as String).toList(),
    );
  }
}

class NotificationSettings {
  final bool notifPush;
  final bool notifReminders;
  final bool notifEmails;

  const NotificationSettings({
    required this.notifPush,
    required this.notifReminders,
    required this.notifEmails,
  });

  factory NotificationSettings.fromJson(Map<String, dynamic> json) {
    return NotificationSettings(
      notifPush: json['notifPush'] as bool? ?? true,
      notifReminders: json['notifReminders'] as bool? ?? true,
      notifEmails: json['notifEmails'] as bool? ?? false,
    );
  }
}

class VytariaUser {
  final String id;
  final String email;
  final String name;
  final UserPreferences preferences;
  final NotificationSettings notifications;

  const VytariaUser({
    required this.id,
    required this.email,
    required this.name,
    required this.preferences,
    required this.notifications,
  });

  factory VytariaUser.fromJson(Map<String, dynamic> json) {
    return VytariaUser(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String,
      preferences: UserPreferences.fromJson(json['preferences'] as Map<String, dynamic>),
      notifications: NotificationSettings.fromJson(json['notifications'] as Map<String, dynamic>),
    );
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
  }
}
