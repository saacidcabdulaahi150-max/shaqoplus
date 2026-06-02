import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../data/models/job_model.dart';
import '../../data/repositories/job_repository.dart';
import 'auth_controller.dart';

class JobController extends GetxController {
  final JobRepository _repository = JobRepository();

  final AuthController _authController = Get.find<AuthController>();

  var allJobs = <JobModel>[].obs;
  var filteredJobs = <JobModel>[].obs;
  var categories = <Map<String, dynamic>>[].obs;
  var selectedCategoryId = Rxn<String>();
  var savedJobIds = <String>[].obs;
  var isLoading = false.obs;
  var isApplying = false.obs;
  var appliedJobIds = <String>[].obs;
  var userApplications = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchInitialData();

    // Dhageyso marka uu qofku Login ku soo daro xogtiisa
    ever(_authController.user, (user) {
      if (user != null) {
        fetchUserApplications();
      } else {
        userApplications.clear();
        appliedJobIds.clear();
      }
    });
  }

  Future<void> fetchInitialData() async {
    isLoading.value = true;
    try {
      await fetchCategories();
      await fetchJobs();
      await fetchUserApplications();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchCategories() async {
    final data = await _repository.fetchCategories();
    categories.assignAll(data);
  }

  Future<void> fetchJobs() async {
    try {
      final jobs = await _repository.fetchAllJobs();
      allJobs.assignAll(jobs);
      filterJobs(selectedCategoryId.value);
    } catch (e) {
      debugPrint('Error: $e');
    }
  }

  void filterJobs(String? categoryId) {
    selectedCategoryId.value = categoryId;
    if (categoryId == null) {
      filteredJobs.assignAll(allJobs);
    } else {
      filteredJobs.assignAll(
          allJobs.where((job) => job.categoryId == categoryId).toList());
    }
  }

  // ✅ FIX: fetchUserApplications method
  Future<void> fetchUserApplications() async {
    final user = _authController.user.value;
    if (user == null) return;
    try {
      final data = await _repository.fetchUserApplications(user.id);
      userApplications.assignAll(data);
      
      // Update the list of applied IDs to keep UI buttons in sync
      final ids = data.map((app) => app['job_id'].toString()).toList();
      appliedJobIds.assignAll(ids);
    } catch (e) {
      debugPrint('fetchUserApplications error: $e');
    }
  }

  Future<void> applyForJob(String jobId, {dynamic resumeFile, String? coverLetter}) async {
    final user = _authController.user.value;
    if (user == null) {
      Get.snackbar('Attention', 'Fadlan marka hore gal (Login)',
          backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    isApplying.value = true;
    try {
      String? resumeUrl;
      if (resumeFile != null) {
        resumeUrl = await _repository.uploadResume(user.id, resumeFile);
      }

      final success = await _repository.applyForJob(
        jobId: jobId,
        userId: user.id,
        coverLetter: coverLetter,
        resumeUrl: resumeUrl,
      );

      if (success) {
        appliedJobIds.add(jobId);
        await fetchUserApplications();
        Get.snackbar('Guul', 'Codsigaaga si sax ah ayaa loo diray!',
            backgroundColor: Colors.green, colorText: Colors.white);
      } else {
        Get.snackbar('Khalad', 'Codsigu wuu fashilmay. Hubi xiriirka internet-ka.',
            backgroundColor: Colors.red, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('Error', e.toString(),
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isApplying.value = false;
    }
  }

  Future<bool> isAlreadyApplied(String jobId) async {
    final user = _authController.user.value;
    if (user == null) return false;

    if (appliedJobIds.contains(jobId)) return true;

    final result = await _repository.checkIfApplied(
      jobId: jobId,
      userId: user.id,
    );

    if (result) appliedJobIds.add(jobId);
    return result;
  }

  bool isJobSaved(String jobId) {
    return savedJobIds.contains(jobId);
  }

  void saveJob(JobModel job) {
    if (!savedJobIds.contains(job.id)) {
      savedJobIds.add(job.id);
      Get.snackbar('Success', 'Shaqada waa la keydiyay',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white);
    }
  }

  void unsaveJob(JobModel job) {
    savedJobIds.remove(job.id);
    Get.snackbar('Removed', 'Shaqadii waa laga saaray keydka',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white);
  }
}