import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:job_finder/presentation/controllers/job_controller.dart';
import 'package:job_finder/data/models/job_model.dart';
import 'job_detail_page.dart';

class ApplicationsPage extends StatelessWidget {
  const ApplicationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final JobController controller = Get.find<JobController>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('My Applications',
            style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.userApplications.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.description_outlined, size: 80, color: Colors.grey.withValues(alpha: 0.3)),
                const SizedBox(height: 16),
                const Text('Wali wax shaqo ah ma codsan.',
                    style: TextStyle(color: Colors.grey, fontSize: 16)),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => controller.fetchUserApplications(),
          child: ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: controller.userApplications.length,
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              final app = controller.userApplications[index];
              final jobData = app['jobs'];
              
              // Haddii xogta shaqada la waayo (Join failed)
              if (jobData == null) return const SizedBox();

              final job = JobModel.fromJson(jobData);
              final status = app['status'] ?? 'pending';

              return _buildApplicationCard(context, job, status);
            },
          ),
        );
      }),
    );
  }

  Widget _buildApplicationCard(BuildContext context, JobModel job, String status) {
    Color statusColor;
    switch (status.toLowerCase()) {
      case 'reviewed': statusColor = Colors.blue; break;
      case 'shortlisted': statusColor = Colors.green; break;
      case 'rejected': statusColor = Colors.red; break;
      default: statusColor = Colors.orange;
    }

    return GestureDetector(
      onTap: () => Get.to(() => JobDetailPage(job: job)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 3)),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: job.companyColor,
              child: Text(job.initial, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(job.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 4),
                  Text(job.companyName, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                status.capitalizeFirst!,
                style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
