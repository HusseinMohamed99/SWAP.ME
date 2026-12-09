import 'package:swap_me/features/notifications/data/notification_preferences.dart';

class UserModel {
  String email;
  String firstName;
  String lastName;
  String uId;
  String image;
  String phone;
  bool isEmailVerified;

  /// Phase D FCM registration tokens for this user's devices
  /// (`users/{uid}.fcmTokens`). Written by the app on permission
  /// grant/refresh; read only by a future trusted push sender —
  /// the profile document stays owner-only in the rules, and no
  /// client ever sends a push (that would need a server key).
  List<String> fcmTokens;

  /// Phase D per-type notification settings.
  NotificationPreferences notificationPreferences;

  UserModel({
    this.uId = '',
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.image,
    required this.phone,
    required this.isEmailVerified,
    this.fcmTokens = const [],
    this.notificationPreferences = const NotificationPreferences(),
  });

  UserModel.fromFireStore(Map<String, dynamic> data)
      : this(
          uId: data['uId']?.toString() ?? '',
          email: data['email']?.toString() ?? '',
          firstName: data['firstName']?.toString() ?? '',
          lastName: data['lastName']?.toString() ?? '',
          image: data['image']?.toString() ?? '',
          phone: data['phone']?.toString() ?? '',
          isEmailVerified: data['isEmailVerified'] == true,
          fcmTokens: (data['fcmTokens'] as List<dynamic>? ?? const [])
              .map((token) => token.toString())
              .toList(),
          notificationPreferences: NotificationPreferences.fromFireStore(
            data['notificationPreferences'],
          ),
        );

  String get fullName => '$firstName $lastName'.trim();

  Map<String, dynamic> toFireStore() {
    return {
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'uId': uId,
      'image': image,
      'phone': phone,
      'isEmailVerified': isEmailVerified,
      'notificationPreferences': notificationPreferences.toFireStore(),
      if (fcmTokens.isNotEmpty) 'fcmTokens': fcmTokens,
    };
  }
}
