class UserModel {
  String email;
  String firstName;
  String lastName;
  String uId;
  String image;
  String phone;
  bool isEmailVerified;

  UserModel({
    this.uId = '',
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.image,
    required this.phone,
    required this.isEmailVerified,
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
    };
  }
}
