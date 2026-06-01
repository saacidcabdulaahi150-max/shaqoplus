import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:job_finder/data/models/job_model.dart';
import 'package:job_finder/presentation/controllers/job_controller.dart';
import 'apply_page.dart';

class JobDetailPage extends StatefulWidget {
  final JobModel job;

  const JobDetailPage({super.key, required this.job});

  @override
  State<JobDetailPage> createState() => _JobDetailPageState();
}

class _JobDetailPageState extends State<JobDetailPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final JobController jobController = Get.find<JobController>();

  static const _primaryColor = Color(0xFF3D3DC4);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _checkStatus();
  }

  void _checkStatus() async {
    await jobController.isAlreadyApplied(widget.job.id);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final job = widget.job;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Job Details', 
          style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          Obx(() => IconButton(
            icon: Icon(
              jobController.isJobSaved(job.id) ? Icons.bookmark : Icons.bookmark_border,
              color: jobController.isJobSaved(job.id) ? _primaryColor : Colors.black,
            ),
            onPressed: () {
              if (jobController.isJobSaved(job.id)) {
                jobController.unsaveJob(job);
              } else {
                jobController.saveJob(job);
              }
            },
          )),
        ],
      ),
      body: Column(
        children: [
          // ── Job Header ──
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 35,
                  backgroundColor: job.companyColor,
                  backgroundImage: job.companyLogo.isNotEmpty && !job.companyLogo.contains('placeholder') 
                    ? NetworkImage(job.companyLogo) : null,
                  child: job.companyLogo.isEmpty || job.companyLogo.contains('placeholder')
                    ? Text(
                        job.initial,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : null,
                ),
                const SizedBox(height: 16),
                Text(
                  job.title,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  '${job.companyName} • ${job.location}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    _chip(job.jobType),
                    _chip(job.salaryRange, isHighlight: true),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // ── Tab Bar ──
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TabBar(
              controller: _tabController,
              labelColor: _primaryColor,
              unselectedLabelColor: Colors.grey,
              indicatorColor: _primaryColor,
              indicatorSize: TabBarIndicatorSize.label,
              indicatorWeight: 3,
              labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              tabs: const [
                Tab(text: 'Description'),
                Tab(text: 'Requirements'),
                Tab(text: 'Company'),
              ],
            ),
          ),

          // ── Tab Content ──
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildDescriptionTab(job),
                _buildRequirementsTab(job),
                _buildCompanyTab(job),
              ],
            ),
          ),
        ],
      ),

      // ── Apply Button ──
      bottomNavigationBar: Obx(() {
        final isApplied = jobController.appliedJobIds.contains(job.id);
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -5)),
            ],
          ),
          child: ElevatedButton(
            onPressed: isApplied || jobController.isApplying.value 
              ? null 
              : () => Get.to(() => ApplyPage(job: job)),
            style: ElevatedButton.styleFrom(
              backgroundColor: isApplied ? Colors.grey : _primaryColor,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
              disabledBackgroundColor: isApplied ? Colors.green.withValues(alpha: 0.2) : Colors.grey.shade300,
            ),
            child: jobController.isApplying.value
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : Text(
                  isApplied ? 'Already Applied' : 'Apply for this Job',
                  style: TextStyle(
                    color: isApplied ? Colors.green : Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
          ),
        );
      }),
    );
  }

  Widget _buildDescriptionTab(JobModel job) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('About the Role',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text(
            job.description.isNotEmpty 
              ? job.description 
              : 'No description provided for this position.',
            style: const TextStyle(
                fontSize: 14, color: Colors.black87, height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _buildRequirementsTab(JobModel job) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Required Skills',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          if (job.skills.isEmpty)
             const Text('No specific skills listed.', style: TextStyle(color: Colors.grey))
          else
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: job.skills.map((skill) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8E8FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(skill, style: const TextStyle(color: _primaryColor, fontWeight: FontWeight.w600, fontSize: 12)),
              )).toList(),
            ),
          const SizedBox(height: 24),
          const Text('Additional Info',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _infoRow(Icons.calendar_today_outlined, 'Deadline', '${job.deadline.day}/${job.deadline.month}/${job.deadline.year}'),
          _infoRow(Icons.work_outline, 'Type', job.jobType),
        ],
      ),
    );
  }

  Widget _buildCompanyTab(JobModel job) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: job.companyColor,
                child: Text(
                  job.initial,
                  style: const TextStyle(
                      color: Colors.white, fontSize: 18),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    job.companyName,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    job.location,
                    style: const TextStyle(
                        color: Colors.grey, fontSize: 13),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text('About Company',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text(
            '${job.companyName} is one of the leading organizations in ${job.location}. They are known for providing excellent opportunities and a great work environment.',
            style: const TextStyle(
                fontSize: 14, color: Colors.black87, height: 1.6),
          ),
          const SizedBox(height: 20),
          _infoRow(Icons.language, 'Website',
              'www.${job.companyName.toLowerCase().replaceAll(' ', '')}.com'),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: _primaryColor, size: 18),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
              Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, {bool isHighlight = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: isHighlight ? _primaryColor.withValues(alpha: 0.1) : const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12, 
          fontWeight: FontWeight.bold,
          color: isHighlight ? _primaryColor : Colors.black87,
        ),
      ),
    );
  }
}
