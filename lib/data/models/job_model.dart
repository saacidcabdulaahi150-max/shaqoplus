import 'package:flutter/material.dart';

class JobModel {
  final String id;
  final String companyId;
  final String categoryId;
  final String title;
  final String type;
  final String locationType;
  final String description;
  final double salaryMin;
  final double salaryMax;
  final String status;
  final DateTime postedAt;
  
  // Extra fields from joined table 'companies'
  final String companyName;
  final String companyLogo;
  final String companyLocation;

  JobModel({
    required this.id,
    required this.companyId,
    required this.categoryId,
    required this.title,
    required this.type,
    required this.locationType,
    required this.description,
    required this.salaryMin,
    required this.salaryMax,
    required this.status,
    required this.postedAt,
    required this.companyName,
    required this.companyLogo,
    required this.companyLocation,
  });

  factory JobModel.fromJson(Map<String, dynamic> json) {
    // Handling joined 'companies' table data
    final company = json['companies'] ?? {};
    
    return JobModel(
      id: json['id'] ?? '',
      companyId: json['company_id'] ?? '',
      categoryId: json['category_id'] ?? '',
      title: json['title'] ?? '',
      type: json['type'] ?? 'Full-time',
      locationType: json['location_type'] ?? 'On-site',
      description: json['description'] ?? '',
      salaryMin: (json['salary_min'] ?? 0).toDouble(),
      salaryMax: (json['salary_max'] ?? 0).toDouble(),
      status: json['status'] ?? 'active',
      postedAt: DateTime.parse(json['posted_at'] ?? DateTime.now().toIso8601String()),
      companyName: company['name'] ?? 'Unknown Company',
      companyLogo: company['logo_url'] ?? 'https://via.placeholder.com/150',
      companyLocation: company['location'] ?? 'Unknown',
    );
  }

  String get salaryRange => '\$${salaryMin.toInt()} - \$${salaryMax.toInt()}';
  String get formattedSalary => salaryRange;
  String get employmentType => type;
  String get location => companyLocation;
  String get jobType => type;
  List<String> get skills => []; // Can be fetched from user_skills or requirements
  DateTime get deadline => postedAt.add(const Duration(days: 30));
  DateTime get createdAt => postedAt;

  Color get companyColor {
    final colors = [Colors.red, Colors.blue, Colors.indigo, Colors.orange, Colors.purple, Colors.green];
    return colors[id.hashCode % colors.length];
  }

  String get initial => companyName.isNotEmpty ? companyName[0].toUpperCase() : 'J';
}
