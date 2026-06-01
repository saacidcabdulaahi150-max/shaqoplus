import 'package:flutter/material.dart';

class JobModel {
  final String id;
  final String employerId;
  final String title;
  final String companyName;
  final String companyLogo;
  final String location;
  final String jobType;
  final String salaryRange;
  final String description;
  final List<String> skills;
  final DateTime deadline;
  final int? categoryId; // Added this
  final bool isActive;
  final DateTime createdAt;

  JobModel({
    required this.id,
    required this.employerId,
    required this.title,
    required this.companyName,
    required this.companyLogo,
    required this.location,
    required this.jobType,
    required this.salaryRange,
    required this.description,
    this.skills = const [],
    required this.deadline,
    this.categoryId,
    this.isActive = true,
    required this.createdAt,
  });

  factory JobModel.fromJson(Map<String, dynamic> json) {
    return JobModel(
      id: json['id'] ?? '',
      employerId: json['employer_id'] ?? '',
      title: json['title'] ?? '',
      companyName: json['company_name'] ?? '',
      companyLogo: json['company_logo'] ?? 'https://via.placeholder.com/150',
      location: json['location'] ?? '',
      jobType: json['job_type'] ?? 'Full-time',
      salaryRange: json['salary_range'] ?? 'Negotiable',
      description: json['description'] ?? '',
      skills: json['skills'] != null ? List<String>.from(json['skills']) : [],
      deadline: DateTime.parse(json['deadline'] ?? DateTime.now().add(const Duration(days: 30)).toIso8601String()),
      categoryId: json['category_id'],
      isActive: json['is_active'] ?? true,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'employer_id': employerId,
      'title': title,
      'company_name': companyName,
      'company_logo': companyLogo,
      'location': location,
      'job_type': jobType,
      'salary_range': salaryRange,
      'description': description,
      'skills': skills,
      'deadline': deadline.toIso8601String(),
      'category_id': categoryId,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }

  String get formattedSalary => salaryRange;
  String get employmentType => jobType;

  Color get companyColor {
    final colors = [Colors.red, Colors.blue, Colors.indigo, Colors.orange, Colors.purple, Colors.green];
    return colors[id.hashCode % colors.length];
  }

  String get initial => companyName.isNotEmpty ? companyName[0].toUpperCase() : 'J';
}
