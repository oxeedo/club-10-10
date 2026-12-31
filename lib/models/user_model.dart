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
    final approvalStatus =
        (json['approval_status'] ?? json['state'] ?? '').toString().toLowerCase();
    final approvalValue = json['is_approved'] ?? json['approved'];
    return User(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: (json['name'] ?? json['display_name'] ?? '').toString(),
      email: (json['email'] ?? json['login'] ?? '').toString(),
      role: (json['role'] ?? json['role_name'] ?? '').toString(),
      profilePhoto: json['profile_photo']?.toString(),
      isApproved:
          approvalValue == 1 ||
          approvalValue == true ||
          approvalValue?.toString() == 'true' ||
          (approvalValue == null &&
              approvalStatus != 'pending' &&
              approvalStatus != 'rejected'),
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
