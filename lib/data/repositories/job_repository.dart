import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/job_model.dart';

class JobRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> fetchCategories() async {
    try {
      final response = await _supabase.from('categories').select().order('name');
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('Error fetching categories: $e');
      return [];
    }
  }

  Future<List<JobModel>> fetchAllJobs() async {
    try {
      // Joining job_listings with companies
      final response = await _supabase
          .from('job_listings')
          .select('*, companies(*)')
          .eq('status', 'open')
          .order('posted_at', ascending: false);
      
      final List<dynamic> data = response;
      return data.map((json) => JobModel.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error fetching jobs: $e');
      return [];
    }
  }

  Future<bool> applyForJob({required String jobId, required String userId, String? coverLetter, String? resumeUrl}) async {
    try {
      await _supabase.from('job_applications').insert({
        'job_id': jobId,
        'user_id': userId,
        'status': 'pending',
        'cover_letter': coverLetter,
        'resume_url': resumeUrl,
      });
      return true;
    } catch (e) {
      debugPrint('Error applying for job: $e');
      return false;
    }
  }

  Future<String?> uploadResume(String userId, dynamic file) async {
    try {
      final fileName = '$userId/${DateTime.now().millisecondsSinceEpoch}.pdf';
      await _supabase.storage.from('resumes').uploadBinary(fileName, file is File ? await file.readAsBytes() : file);
      return _supabase.storage.from('resumes').getPublicUrl(fileName);
    } catch (e) {
      debugPrint('Error uploading resume: $e');
      return null;
    }
  }

  Future<bool> checkIfApplied({required String jobId, required String userId}) async {
    try {
      final response = await _supabase
          .from('job_applications')
          .select()
          .eq('job_id', jobId)
          .eq('user_id', userId)
          .maybeSingle();
      
      return response != null;
    } catch (e) {
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> fetchUserApplications(String userId) async {
    try {
      final response = await _supabase
          .from('job_applications')
          .select('*, job_listings(*, companies(*))')
          .eq('user_id', userId)
          .order('applied_at', ascending: false);
      
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('Error fetching user applications: $e');
      return [];
    }
  }
}
