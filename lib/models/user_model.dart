import '../config/config.dart';

class User {
  final int id;
  final String name;
  final String email;
  final String role;
  final String? profilePhoto;
  final bool isApproved;
  final String? rejectionReason;
  final String? phone;
  final String? bio;
  final String? linkedin;
  final String? twitter;
  final String? facebook;
  final String? youtube;

  String? get profilePhotoUrl =>
      profilePhoto != null ? AppConfig.getImageUrl(profilePhoto) : null;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.profilePhoto,
    required this.isApproved,
    this.rejectionReason,
    this.phone,
    this.bio,
    this.linkedin,
    this.twitter,
    this.facebook,
    this.youtube,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      profilePhoto: json['profile_photo']?.toString(),
      isApproved: json['is_approved'] == 1 || json['is_approved'] == true || json['is_approved']?.toString() == 'true',
      rejectionReason: json['rejection_reason'],
      phone: json['phone'],
      bio: json['bio'],
      linkedin: json['linkedin'],
      twitter: json['twitter'],
      facebook: json['facebook'],
      youtube: json['youtube'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'profile_photo': profilePhoto,
      'is_approved': isApproved,
      'rejection_reason': rejectionReason,
      'phone': phone,
      'bio': bio,
      'linkedin': linkedin,
      'twitter': twitter,
      'facebook': facebook,
      'youtube': youtube,
    };
  }
}
