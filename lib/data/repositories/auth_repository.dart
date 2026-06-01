import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:job_finder/data/models/user_model.dart';

class AuthRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<UserModel> login(String email, String password) async {
    final response = await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );

    if (response.user == null) throw Exception('Login failed');

    return await getUserData(response.user!.id) ??
        UserModel(
          userId: response.user!.id,
          email: email,
          fullName: response.user!.userMetadata?['full_name'] ?? '',
          createdAt: DateTime.now(),
        );
  }

  Future<UserModel> register(String email, String password, String name) async {
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': name},
    );

    if (response.user == null) throw Exception('Registration failed');

    final user = UserModel(
      userId: response.user!.id,
      email: email,
      fullName: name,
      createdAt: DateTime.now(),
    );

    // ✅ FIX: toJson() kaliya schema columns — user_type iyo created_at lagama darin
    await _supabase.from('users').upsert({
      'user_id': user.userId,
      'email': user.email,
      'full_name': user.fullName,
    });

    return user;
  }

  Future<void> forgotPassword(String email) async {
    await _supabase.auth.resetPasswordForEmail(email);
  }

  Future<UserModel?> getUserData(String userId) async {
    try {
      final response = await _supabase
          .from('users')
          .select()
          .eq('user_id', userId)
          .single();
      return UserModel.fromJson(response);
    } catch (e) {
      debugPrint('getUserData error: $e');
      return null;
    }
  }

  Future<void> updateUserProfile(String userId, Map<String, dynamic> data) async {
    // ✅ FIX: null values iyo unknown columns ka saaro
    final allowedColumns = {
      'full_name', 'phone', 'profile_image', 'title',
      'location', 'experience', 'education', 'about', 'skills',
    };

    final cleanData = Map<String, dynamic>.fromEntries(
      data.entries.where((e) =>
      allowedColumns.contains(e.key) && e.value != null),
    );

    if (cleanData.isEmpty) return;

    await _supabase.from('users').update(cleanData).eq('user_id', userId);
  }

  Future<String?> uploadAvatar(String userId, dynamic imageFile) async {
    try {
      final String fileName =
          '$userId/${DateTime.now().millisecondsSinceEpoch}.jpg';

      if (imageFile is File) {
        await _supabase.storage.from('avatars').upload(
          fileName,
          imageFile,
          fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
        );
      } else if (imageFile is Uint8List) {
        await _supabase.storage.from('avatars').uploadBinary(
          fileName,
          imageFile,
          fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
        );
      }

      return _supabase.storage.from('avatars').getPublicUrl(fileName);
    } catch (e) {
      debugPrint('uploadAvatar error: $e');
      return null;
    }
  }

  Future<void> logout() async {
    await _supabase.auth.signOut();
  }
}