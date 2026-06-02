import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/models/user_model.dart';
import '../../core/services/local_storage_service.dart';

class AuthController extends GetxController {
  final AuthRepository _authRepository = Get.find<AuthRepository>();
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

  Future<void> checkAuthStatus() async {
    final cached = await _storage.getUserData();
    if (cached != null) {
      user.value = UserModel.fromJson(cached);
      isAuthenticated.value = true;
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
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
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
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  bool _validateLoginForm() {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      Get.snackbar('Error', 'Fields cannot be empty');
      return false;
    }
    return true;
  }

  bool _validateRegisterForm() {
    if (nameController.text.isEmpty || emailController.text.isEmpty || passwordController.text.isEmpty) {
      Get.snackbar('Error', 'Fields cannot be empty');
      return false;
    }
    return true;
  }

  Future<void> logout() async {
    await _authRepository.logout();
    isAuthenticated.value = false;
    user.value = null;
    await _storage.clearUserData();
    Get.offAllNamed('/login');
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
