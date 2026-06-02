import 'package:get/get.dart';
import '../../data/repositories/auth_repository.dart';
import '../../presentation/controllers/auth_controller.dart';
import '../../presentation/controllers/profile_controller.dart';
import '../../presentation/controllers/job_controller.dart';

import '../../presentation/controllers/chat_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(AuthRepository(), permanent: true);
    Get.put(AuthController(), permanent: true);
    Get.put(JobController(), permanent: true);
    Get.put(ProfileController(), permanent: true);
    Get.put(ChatController(), permanent: true);
  }
}
