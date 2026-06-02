class UserModel {
  final String id; // Matches 'id' in your new schema
  final String fullName;
  final String email;
  final String? phone;
  final String? profileImage;
  final String? title;
  final String? location;
  final String? about;
  final String? education;
  final String? experience;
  final List<String> skills;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone,
    this.profileImage,
    this.title,
    this.location,
    this.about,
    this.education,
    this.experience,
    this.skills = const [],
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      fullName: json['full_name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      profileImage: json['profile_image'],
      title: json['title'],
      location: json['location'],
      about: json['about'],
      education: json['education'],
      experience: json['experience'],
      skills: json['skills'] != null ? List<String>.from(json['skills']) : [],
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'profile_image': profileImage,
      'title': title,
      'location': location,
      'about': about,
      'education': education,
      'experience': experience,
      'skills': skills,
    };
  }

  UserModel copyWith({
    String? fullName,
    String? phone,
    String? profileImage,
    String? title,
    String? location,
    String? experience,
    String? education,
    String? about,
    List<String>? skills,
  }) {
    return UserModel(
      id: id,
      email: email,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      profileImage: profileImage ?? this.profileImage,
      title: title ?? this.title,
      location: location ?? this.location,
      experience: experience ?? this.experience,
      education: education ?? this.education,
      about: about ?? this.about,
      skills: skills ?? this.skills,
      createdAt: createdAt,
    );
  }
}
