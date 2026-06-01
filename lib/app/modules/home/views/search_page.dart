import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:job_finder/data/models/job_model.dart';
import 'package:job_finder/presentation/controllers/job_controller.dart';
import 'job_detail_page.dart';

class SearchPage extends StatefulWidget {
  final String? initialQuery;

  const SearchPage({super.key, this.initialQuery});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late TextEditingController _searchController;
  final JobController jobController = Get.find<JobController>();
  static const _primaryColor = Color(0xFF3D3DC4);

  String _sortBy = 'Latest';
  final List<String> _sortOptions = ['Latest', 'Salary'];

  final RxList<JobModel> _filteredJobs = <JobModel>[].obs;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery ?? '');
    _performSearch(_searchController.text);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _performSearch(String query) {
    if (query.isEmpty) {
      _filteredJobs.assignAll(jobController.allJobs);
    } else {
      final q = query.toLowerCase();
      _filteredJobs.assignAll(jobController.allJobs.where((job) {
        return job.title.toLowerCase().contains(q) ||
            job.companyName.toLowerCase().contains(q) ||
            job.location.toLowerCase().contains(q) ||
            job.description.toLowerCase().contains(q);
      }).toList());
    }
    _applySort();
  }

  void _applySort() {
    if (_sortBy == 'Latest') {
      _filteredJobs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } else if (_sortBy == 'Salary') {
      // Simple sort by salary string length or similar since it's a string
      _filteredJobs.sort((a, b) => b.salaryRange.length.compareTo(a.salaryRange.length));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.search, color: Colors.grey, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              autofocus: widget.initialQuery == null,
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                                hintText: 'Job title, keywords or company',
                                hintStyle:
                                TextStyle(color: Colors.grey, fontSize: 14),
                              ),
                              onChanged: _performSearch,
                              onSubmitted: _performSearch,
                            ),
                          ),
                          if (_searchController.text.isNotEmpty)
                            GestureDetector(
                              onTap: () {
                                _searchController.clear();
                                _performSearch('');
                              },
                              child: const Icon(Icons.close,
                                  color: Colors.grey, size: 18),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Obx(() => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_filteredJobs.length} jobs found',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Row(
                        children: [
                          const Text('Sort By ',
                              style:
                              TextStyle(fontSize: 12, color: Colors.grey)),
                          GestureDetector(
                            onTap: _showSortSheet,
                            child: Text(
                              _sortBy,
                              style: const TextStyle(
                                fontSize: 12,
                                color: _primaryColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  )),
                  GestureDetector(
                    onTap: _showSortSheet,
                    child: const Icon(Icons.filter_list,
                        color: Colors.black87, size: 22),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Obx(() {
                if (_filteredJobs.isEmpty) {
                  return _buildEmptyState();
                }
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: _filteredJobs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (context, index) =>
                      _buildJobCard(_filteredJobs[index]),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  void _showSortSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Sort By',
                style:
                TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            ..._sortOptions.map((option) => ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(option),
              trailing: _sortBy == option
                  ? const Icon(Icons.check, color: _primaryColor)
                  : null,
              onTap: () {
                setState(() {
                  _sortBy = option;
                  _applySort();
                });
                Navigator.pop(context);
              },
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: Colors.grey.withValues(alpha: 0.3)),
          const SizedBox(height: 16),
          Text(
            'No jobs found for "${_searchController.text}"',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
          ),
          const SizedBox(height: 8),
          const Text('Try different keywords',
              style: TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildJobCard(JobModel job) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => JobDetailPage(job: job)),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: job.companyColor,
                  child: Text(
                    job.initial,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        job.title,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      Text(
                        '${job.companyName} | ${job.location}',
                        style:
                        const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                Obx(() => IconButton(
                  icon: Icon(
                    jobController.isJobSaved(job.id) ? Icons.bookmark : Icons.bookmark_border,
                    color: jobController.isJobSaved(job.id) ? _primaryColor : Colors.grey,
                    size: 24,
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
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _chip(job.jobType),
                _chip(job.salaryRange, isHighlight: true),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, {bool isHighlight = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: isHighlight ? _primaryColor.withValues(alpha: 0.1) : const Color(0xFFF0F0F0),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11, 
          fontWeight: FontWeight.w500,
          color: isHighlight ? _primaryColor : Colors.black87,
        ),
      ),
    );
  }
}
