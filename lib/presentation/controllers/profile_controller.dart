import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:job_finder/data/models/user_model.dart';
import 'package:job_finder/data/repositories/auth_repository.dart';
import 'package:job_finder/core/services/local_storage_service.dart';
import 'auth_controller.dart';

class ProfileController extends GetxController {
  final AuthRepository _authRepository = Get.find<AuthRepository>();
  final LocalStorageService _storage = Get.find<LocalStorageService>();
  final AuthController _authController = Get.find<AuthController>();

  var userProfile = Rxn<UserModel>();
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();

    // ✅ FIX 1: Haddii user hadda jiro, isticmaal
    if (_authController.user.value != null) {
      userProfile.value = _authController.user.value;
      fetchLatestProfile();
    }

    // ✅ FIX 2: Reactive listener — marka AuthController user-ka beddelo,
    // ProfileController-na si toos ah ayuu u cusboonaysiiyo
    ever(_authController.user, (UserModel? newUser) {
      if (newUser != null && userProfile.value == null) {
        userProfile.value = newUser;
        fetchLatestProfile();
      }
    });
  }

  Future<void> fetchLatestProfile() async {
    final userId = userProfile.value?.userId ?? _authController.user.value?.userId;
    if (userId == null) return;

    isLoading.value = true;
    try {
      final updatedUser = await _authRepository.getUserData(userId);
      if (updatedUser != null) {
        userProfile.value = updatedUser;
        _authController.user.value = updatedUser;
        await _storage.saveUserData(updatedUser);
      }
    } catch (e) {
      debugPrint('Error fetching profile: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateProfile(Map<String, dynamic> data, {dynamic imageFile}) async {
    final userId = userProfile.value?.userId ?? _authController.user.value?.userId;
    if (userId == null) return;

    isLoading.value = true;
    try {
      if (imageFile != null) {
        final imageUrl = await _authRepository.uploadAvatar(userId, imageFile);
        if (imageUrl != null) {
          data['profile_image'] = imageUrl;
        }
      }

      await _authRepository.updateUserProfile(userId, data);

      // ✅ FIX 3: fetchLatestProfile ka dib update si UI-ga uu ku muuqdo
      await fetchLatestProfile();

      Get.snackbar('Guul', 'Profile-kaaga waa la cusubaysiiyay',
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Khalad', 'Wuu ku fashilmay: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }
}