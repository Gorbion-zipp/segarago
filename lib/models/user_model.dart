import 'booking_model.dart';

enum UserRole {
  passenger('Penumpang'),
  admin('Admin');

  final String label;
  const UserRole(this.label);
}

class UserModel {
  final String id;
  final String fullName;
  final String email;
  final String password;
  final UserRole role;
  final PassengerOrigin origin;
  final String identityNumber; // NIK 16 digit (Domestik) / No. Paspor (Asing)
  final bool isGoogleLinked;
  final String? googleEmail;

  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.password,
    this.role = UserRole.passenger,
    required this.origin,
    required this.identityNumber,
    this.isGoogleLinked = false,
    this.googleEmail,
  });

  bool get isAdmin => role == UserRole.admin;

  String get identityLabel =>
      origin == PassengerOrigin.domestic ? 'NIK (KTP)' : 'No. Paspor';

  UserModel copyWith({
    String? id,
    String? fullName,
    String? email,
    String? password,
    UserRole? role,
    PassengerOrigin? origin,
    String? identityNumber,
    bool? isGoogleLinked,
    String? googleEmail,
    bool clearGoogleEmail = false,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
      origin: origin ?? this.origin,
      identityNumber: identityNumber ?? this.identityNumber,
      isGoogleLinked: isGoogleLinked ?? this.isGoogleLinked,
      googleEmail:
          clearGoogleEmail ? null : (googleEmail ?? this.googleEmail),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'password': password,
      'role': role.name,
      'origin': origin.name,
      'identityNumber': identityNumber,
      'isGoogleLinked': isGoogleLinked,
      'googleEmail': googleEmail,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final roleName = json['role'] as String?;
    final parsedRole = roleName != null
        ? UserRole.values.byName(roleName)
        : UserRole.passenger;

    return UserModel(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      email: json['email'] as String,
      password: json['password'] as String,
      role: parsedRole,
      origin: PassengerOrigin.values.byName(json['origin'] as String),
      identityNumber: json['identityNumber'] as String,
      isGoogleLinked: (json['isGoogleLinked'] as bool?) ?? false,
      googleEmail: json['googleEmail'] as String?,
    );
  }
}
