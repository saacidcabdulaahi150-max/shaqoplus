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
      final response = await _supabase
          .from('jobs')
          .select()
          .eq('is_active', true)
          .order('created_at', ascending: false);
      
      final List<dynamic> data = response;
      return data.map((json) => JobModel.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error fetching jobs: $e');
      return [];
    }
  }

  Future<List<JobModel>> fetchJobsByCategory(int categoryId) async {
    try {
      final response = await _supabase
          .from('jobs')
          .select()
          .eq('category_id', categoryId)
          .eq('is_active', true);
      
      final List<dynamic> data = response;
      return data.map((json) => JobModel.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> applyForJob({required String jobId, required String userId, String? resumeUrl}) async {
    try {
      await _supabase.from('applications').insert({
        'job_id': jobId,
        'user_id': userId,
        'status': 'pending',
        'resume_url': resumeUrl,
      });
      return true;
    } catch (e) {
      debugPrint('Error applying for job: $e');
      rethrow;
    }
  }

  Future<String?> uploadResume(String userId, dynamic file) async {
    try {
      final fileName = '$userId/${DateTime.now().millisecondsSinceEpoch}.pdf';
      
      if (file is File) {
        await _supabase.storage.from('resumes').upload(fileName, file);
      } else if (file is Uint8List) {
        await _supabase.storage.from('resumes').uploadBinary(fileName, file);
      }
      
      return _supabase.storage.from('resumes').getPublicUrl(fileName);
    } catch (e) {
      debugPrint('Error uploading resume: $e');
      return null;
    }
  }

  Future<bool> checkIfApplied({required String jobId, required String userId}) async {
    try {
      final response = await _supabase
          .from('applications')
          .select()
          .eq('job_id', jobId)
          .eq('user_id', userId)
          .maybeSingle();
      
      return response != null;
    } catch (e) {
      debugPrint('Error checking application status: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> fetchUserApplications(String userId) async {
    try {
      final response = await _supabase
          .from('applications')
          .select('*, jobs(*)')
          .eq('user_id', userId)
          .order('applied_at', ascending: false);
      
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('Error fetching user applications: $e');
      return [];
    }
  }
}
