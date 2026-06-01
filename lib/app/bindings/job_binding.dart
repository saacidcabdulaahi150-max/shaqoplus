import 'package:get/get.dart';
import '../../presentation/controllers/job_controller.dart';
import '../../data/repositories/job_repository.dart';

class JobBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<JobRepository>(() => JobRepository());
    Get.lazyPut<JobController>(() => JobController());
  }
}