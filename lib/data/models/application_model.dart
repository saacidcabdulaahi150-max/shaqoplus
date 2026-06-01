import 'package:flutter/material.dart';

import 'job_model.dart';

class ApplicationModel {
  String id;
  String jobId;
  String userId;
  String status; // pending, review, interview, accepted, rejected
  DateTime appliedDate;
  String resumeUrl;
  String? coverLetter;
  JobModel? job;

  ApplicationModel({
    required this.id,
    required this.jobId,
    required this.userId,
    required this.status,
    required this.appliedDate,
    required this.resumeUrl,
    this.coverLetter,
    this.job,
  });

  factory ApplicationModel.fromFirestore(Map<String, dynamic> data, String id) {
    return ApplicationModel(
      id: id,
      jobId: data['jobId'] ?? '',
      userId: data['userId'] ?? '',
      status: data['status'] ?? 'pending',
      appliedDate: (data['appliedDate'] as DateTime?) ?? DateTime.now(),
      resumeUrl: data['resumeUrl'] ?? '',
      coverLetter: data['coverLetter'],
    );
  }

  factory ApplicationModel.fromJson(Map<String, dynamic> json) {
    return ApplicationModel(
      id: json['_id'] ?? json['id'] ?? '',
      jobId: json['jobId'] ?? '',
      userId: json['userId'] ?? '',
      status: json['status'] ?? 'pending',
      appliedDate: DateTime.parse(json['appliedDate'] ?? DateTime.now().toIso8601String()),
      resumeUrl: json['resumeUrl'] ?? '',
      coverLetter: json['coverLetter'],
      job: json['jobId'] is Map ? JobModel.fromJson(json['jobId']) : null,
    );
  }

  Color get statusColor {
    switch (status) {
      case 'pending':
        return const Color(0xFFF59E0B);
      case 'review':
        return const Color(0xFF3B82F6);
      case 'interview':
        return const Color(0xFF8B5CF6);
      case 'accepted':
        return const Color(0xFF10B981);
      case 'rejected':
        return const Color(0xFFEF4444);
      default:
        return Colors.grey;
    }
  }

  String get statusText {
    switch (status) {
      case 'pending':
        return 'Pending Review';
      case 'review':
        return 'Under Review';
      case 'interview':
        return 'Interview Scheduled';
      case 'accepted':
        return 'Accepted';
      case 'rejected':
        return 'Rejected';
      default:
        return status;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'jobId': jobId,
      'userId': userId,
      'status': status,
      'appliedDate': appliedDate.toIso8601String(),
      'resumeUrl': resumeUrl,
      'coverLetter': coverLetter,
    };
  }
}