class UserModel {
  String userId;
  String email;
  String fullName;
  String? phone;
  String? profileImage;
  String userType; // local only — Supabase schema-da kuma jiro
  DateTime createdAt;

  String? title;
  String? location;
  String? experience;
  String? education;
  String? about;
  List<String> skills;

  UserModel({
    required this.userId,
    required this.email,
    required this.fullName,
    this.phone,
    this.profileImage,
    this.userType = 'job_seeker',
    required this.createdAt,
    this.title,
    this.location,
    this.experience,
    this.education,
    this.about,
    this.skills = const [],
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['user_id'] ?? '',
      email: json['email'] ?? '',
      fullName: json['full_name'] ?? '',
      phone: json['phone'],
      profileImage: json['profile_image'],
      userType: 'job_seeker', // schema-da kuma jiro, default
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      title: json['title'],
      location: json['location'],
      experience: json['experience'],
      education: json['education'],
      about: json['about'],
      skills: json['skills'] != null
          ? List<String>.from(json['skills'])
          : [],
    );
  }

  // ✅ FIX: Supabase insert/upsert u isticmaal — exact schema columns kaliya
  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'email': email,
      'full_name': fullName,
      'phone': phone,
      'profile_image': profileImage,
      // 'user_type' — schema-da kuma jiro, ha darin
      // 'created_at' — Supabase DEFAULT now() u isticmaashaa
      'title': title,
      'location': location,
      'experience': experience,
      'education': education,
      'about': about,
      'skills': skills,
    };
  }

  // ✅ FIX: updateProfile u isticmaal — null fields ha qorin
  Map<String, dynamic> toUpdateJson() {
    final map = <String, dynamic>{};
    if (fullName.isNotEmpty) map['full_name'] = fullName;
    if (phone != null) map['phone'] = phone;
    if (profileImage != null) map['profile_image'] = profileImage;
    if (title != null) map['title'] = title;
    if (location != null) map['location'] = location;
    if (experience != null) map['experience'] = experience;
    if (education != null) map['education'] = education;
    if (about != null) map['about'] = about;
    if (skills.isNotEmpty) map['skills'] = skills;
    return map;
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
      userId: userId,
      email: email,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      profileImage: profileImage ?? this.profileImage,
      userType: userType,
      createdAt: createdAt,
      title: title ?? this.title,
      location: location ?? this.location,
      experience: experience ?? this.experience,
      education: education ?? this.education,
      about: about ?? this.about,
      skills: skills ?? this.skills,
    );
  }
}