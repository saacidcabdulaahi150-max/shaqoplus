import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/models/user_model.dart';
import '../../core/services/local_storage_service.dart';
import 'profile_controller.dart';

class AuthController extends GetxController {
  final AuthRepository _authRepository = AuthRepository();
  final LocalStorageService _storage = Get.find<LocalStorageService>();

  var user = Rxn<UserModel>();
  var isLoading = false.obs;
  var isAuthenticated = false.obs;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    checkAuthStatus();
  }

  // ✅ FIX: ProfileController u ogeysiiso marka user diyaar noqoto
  Future<void> checkAuthStatus() async {
    final cached = await _storage.getUserData();
    if (cached != null) {
      user.value = UserModel.fromJson(cached);
      isAuthenticated.value = true;

      await Future.delayed(Duration.zero);
      try {
        final profileCtrl = Get.find<ProfileController>();
        if (profileCtrl.userProfile.value == null) {
          profileCtrl.userProfile.value = user.value;
          profileCtrl.fetchLatestProfile();
        }
      } catch (_) {}
    }
  }

  Future<void> login() async {
    if (!_validateLoginForm()) return;
    isLoading.value = true;
    try {
      final currentUser = await _authRepository.login(
        emailController.text.trim(),
        passwordController.text.trim(),
      );
      user.value = currentUser;
      await _storage.saveUserData(currentUser);
      isAuthenticated.value = true;
      Get.offAllNamed('/home');
      Get.snackbar('Success', 'Logged in successfully',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green,
          colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', e.toString(),
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  bool _validateLoginForm() {
    if (emailController.text.isEmpty) {
      Get.snackbar('Error', 'Email is required');
      return false;
    }
    if (passwordController.text.isEmpty) {
      Get.snackbar('Error', 'Password is required');
      return false;
    }
    return true;
  }

  Future<void> register() async {
    if (!_validateRegisterForm()) return;
    isLoading.value = true;
    try {
      final currentUser = await _authRepository.register(
        emailController.text.trim(),
        passwordController.text.trim(),
        nameController.text.trim(),
      );
      user.value = currentUser;
      await _storage.saveUserData(currentUser);
      isAuthenticated.value = true;
      Get.offAllNamed('/home');
      Get.snackbar('Success', 'Account created successfully',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green,
          colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', e.toString(),
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  bool _validateRegisterForm() {
    if (nameController.text.isEmpty) {
      Get.snackbar('Error', 'Name is required');
      return false;
    }
    if (emailController.text.isEmpty) {
      Get.snackbar('Error', 'Email is required');
      return false;
    }
    if (passwordController.text.isEmpty) {
      Get.snackbar('Error', 'Password is required');
      return false;
    }
    if (passwordController.text != confirmPasswordController.text) {
      Get.snackbar('Error', 'Passwords do not match');
      return false;
    }
    if (passwordController.text.length < 6) {
      Get.snackbar('Error', 'Password must be at least 6 characters');
      return false;
    }
    return true;
  }

  Future<void> signInWithGoogle() async {
    Get.snackbar('Info', 'Google sign-in is not configured yet.');
  }

  Future<void> signInWithApple() async {
    Get.snackbar('Info', 'Apple sign-in is not configured yet.');
  }

  Future<void> forgotPassword(String email) async {
    isLoading.value = true;
    try {
      await _authRepository.forgotPassword(email);
      Get.back();
      Get.snackbar('Success', 'Password reset email sent',
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getUserData(String userId) async {
    user.value = await _authRepository.getUserData(userId);
    if (user.value != null) {
      await _storage.saveUserData(user.value!);
    }
  }

  Future<void> updateUserProfile(Map<String, dynamic> data) async {
    if (user.value == null) return;
    isLoading.value = true;
    try {
      await _authRepository.updateUserProfile(user.value!.userId, data);
      await getUserData(user.value!.userId);
      Get.snackbar('Success', 'Profile updated successfully');
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _authRepository.logout();
    isAuthenticated.value = false;
    user.value = null;
    await _storage.clearUserData();
    Get.offAllNamed('/login');
    Get.snackbar('Success', 'Logged out successfully');
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}