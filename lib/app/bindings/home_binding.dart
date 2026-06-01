import 'package:get/get.dart';
import '../../presentation/controllers/job_controller.dart';
import '../../data/repositories/job_repository.dart';
import '../../presentation/controllers/auth_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<JobRepository>(() => JobRepository());
    Get.lazyPut<AuthController>(() => AuthController());
    Get.lazyPut<JobController>(() => JobController());
  }
}