import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // kIsWeb
import 'dart:io';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:job_finder/presentation/controllers/profile_controller.dart';
import 'package:job_finder/presentation/controllers/job_controller.dart';
import 'package:job_finder/data/models/user_model.dart';
import 'package:job_finder/data/models/job_model.dart';
import 'settings_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const _primaryColor = Color(0xFF3D3DC4);
  final ProfileController controller = Get.find<ProfileController>();
  final JobController jobController = Get.find<JobController>();

  // ── Platform-specific image storage ──
  File? _profileImage;       // Android / iOS
  Uint8List? _webImage;      // Web

  final ImagePicker _picker = ImagePicker();

  int _selectedTab = 0;
  final List<String> _tabs = ['About', 'Skills', 'Applications'];

  // ── Avatar image widget — web + mobile ──
  Widget _buildAvatarImage(double size, UserModel? user) {
    if (user?.profileImage != null) {
      return ClipOval(
        child: Image.network(
          user!.profileImage!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _buildInitialsAvatar(size, user.fullName),
        ),
      );
    }
    
    if (kIsWeb && _webImage != null) {
      return ClipOval(
        child: Image.memory(
          _webImage!,
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    } else if (!kIsWeb && _profileImage != null) {
      return ClipOval(
        child: Image.file(
          _profileImage!,
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    }
    return _buildInitialsAvatar(size, user?.fullName ?? 'User');
  }

  Widget _buildInitialsAvatar(double size, String fullName) {
    return Center(
      child: Text(
        _getInitials(fullName),
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.31,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // ── Pick image — web + mobile ──
  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 400,
        maxHeight: 400,
      );
      if (picked != null) {
        if (kIsWeb) {
          final bytes = await picked.readAsBytes();
          setState(() => _webImage = bytes);
        } else {
          setState(() => _profileImage = File(picked.path));
        }
        
        // Auto-upload when image is picked
        final imageFile = kIsWeb ? _webImage : _profileImage;
        await controller.updateProfile({}, imageFile: imageFile);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not access camera/gallery')),
        );
      }
    }
  }

  bool get _hasImage =>
      (kIsWeb && _webImage != null) || (!kIsWeb && _profileImage != null) || (controller.userProfile.value?.profileImage != null);

  // ── Image source bottom sheet ──
  Future<void> _showImageSourceSheet() async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Profile Picture',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            if (!kIsWeb)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 46, height: 46,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8E8FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.camera_alt, color: _primaryColor),
                ),
                title: const Text('Take a Photo',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Use your camera'),
                onTap: () async {
                  Navigator.pop(context);
                  await _pickImage(ImageSource.camera);
                },
              ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 46, height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.photo_library, color: Colors.green),
              ),
              title: const Text('Choose from Gallery',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('Select from your photos'),
              onTap: () async {
                Navigator.pop(context);
                await _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  // ── Navigate to Edit Page ──
  void _openEditProfile() async {
    final user = controller.userProfile.value;
    if (user == null) return;

    final updated = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfilePage(
          user: user,
          profileImage: _profileImage,
          webImage: _webImage,
        ),
      ),
    );
    
    if (updated != null) {
      final profileData = Map<String, dynamic>.from(updated);
      final imageFile = updated['profileImage'] ?? updated['webImage'];
      
      profileData.remove('profileImage');
      profileData.remove('webImage');
      
      await controller.updateProfile(profileData, imageFile: imageFile);
      
      // Reset local images after update
      setState(() {
        _profileImage = null;
        _webImage = null;
      });
    }
  }

  String _getInitials(String name) {
    if (name.isEmpty) return 'U';
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        
        final user = controller.userProfile.value;
        if (user == null) {
          return const Center(child: Text('Fadlan gal (login) si aad u aragto profile-kaaga'));
        }

        return RefreshIndicator(
          onRefresh: () => controller.fetchLatestProfile(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                _buildProfileHeader(user),
                _buildStatRow(),
                _buildTabBar(),
                _buildTabContent(user),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildProfileHeader(UserModel user) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios, size: 20),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Text('My Profile',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Get.to(() => const SettingsPage()),
                        child: Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.settings_outlined,
                              color: Colors.black87, size: 20),
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: _openEditProfile,
                        child: Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8E8FF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.edit_outlined,
                              color: _primaryColor, size: 20),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _showImageSourceSheet,
                child: Stack(
                  children: [
                    Container(
                      width: 90, height: 90,
                      decoration: BoxDecoration(
                        color: _primaryColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: _primaryColor.withValues(alpha: 0.3),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: _buildAvatarImage(90, user),
                    ),
                    Positioned(
                      right: 0, bottom: 0,
                      child: Container(
                        width: 28, height: 28,
                        decoration: BoxDecoration(
                          color: _primaryColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(Icons.camera_alt,
                            color: Colors.white, size: 14),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(user.fullName,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(user.title ?? 'Job Seeker',
                  style: const TextStyle(
                      fontSize: 14, color: _primaryColor, fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.location_on_outlined, size: 14, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(user.location ?? 'Somalia',
                      style: const TextStyle(fontSize: 13, color: Colors.grey)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatRow() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10, offset: const Offset(0, 3)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _statItem(controller.userProfile.value?.experience?.split(' ').first ?? '0', 'Years Exp'),
          _divider(),
          _statItem(jobController.appliedJobIds.length.toString(), 'Applied'),
          _divider(),
          _statItem('3', 'Interviews'),
          _divider(),
          _statItem('1', 'Hired'),
        ],
      ),
    );
  }

  Widget _statItem(String value, String label) => Column(children: [
    Text(value,
        style: const TextStyle(
            fontSize: 18, fontWeight: FontWeight.bold, color: _primaryColor)),
    const SizedBox(height: 4),
    Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
  ]);

  Widget _divider() => Container(height: 30, width: 1, color: Colors.grey.shade200);

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8),
        ],
      ),
      child: Row(
        children: List.generate(_tabs.length, (index) {
          final selected = _selectedTab == index;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedTab = index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? _primaryColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(_tabs[index],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : Colors.grey,
                    )),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTabContent(UserModel user) {
    switch (_selectedTab) {
      case 0: return _buildAboutTab(user);
      case 1: return _buildSkillsTab(user);
      case 2: return _buildApplicationsTab();
      default: return _buildAboutTab(user);
    }
  }

  Widget _buildAboutTab(UserModel user) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _sectionCard(title: 'About Me', icon: Icons.person_outline,
            child: Text(user.about ?? 'No information provided yet.',
                style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.6))),
        const SizedBox(height: 16),
        _sectionCard(
          title: 'Contact Information',
          icon: Icons.contact_page_outlined,
          child: Column(children: [
            _infoRow(Icons.phone_outlined, 'Phone', user.phone ?? 'Not set'),
            const SizedBox(height: 10),
            _infoRow(Icons.email_outlined, 'Email', user.email),
            const SizedBox(height: 10),
            _infoRow(Icons.location_on_outlined, 'Location', user.location ?? 'Not set'),
          ]),
        ),
        const SizedBox(height: 16),
        _sectionCard(
          title: 'Education & Experience',
          icon: Icons.school_outlined,
          child: Column(children: [
            _experienceItem(icon: Icons.school_outlined,
                title: user.education ?? 'Education',
                subtitle: 'Qualification', color: Colors.purple),
            const SizedBox(height: 12),
            _experienceItem(icon: Icons.work_outline,
                title: user.experience ?? 'Experience',
                subtitle: 'Work History', color: _primaryColor),
          ]),
        ),
      ]),
    );
  }

  Widget _buildSkillsTab(UserModel user) {
    final skills = user.skills;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: _sectionCard(
        title: 'My Skills', icon: Icons.star_outline,
        child: skills.isEmpty 
          ? const Text('No skills added yet.', style: TextStyle(color: Colors.grey))
          : Wrap(
          spacing: 10, runSpacing: 10,
          children: skills.map((skill) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFE8E8FF),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _primaryColor.withValues(alpha: 0.3)),
            ),
            child: Text(skill,
                style: const TextStyle(fontSize: 13, color: _primaryColor,
                    fontWeight: FontWeight.w500)),
          )).toList(),
        ),
      ),
    );
  }

  Widget _buildApplicationsTab() {
    return Obx(() {
       if (jobController.userApplications.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Center(child: Text('No applications yet.', style: TextStyle(color: Colors.grey))),
          );
       }
       return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: jobController.userApplications.map((app) {
            final jobData = app['job_listings']; // Fixed key
            if (jobData == null) return const SizedBox();
            final job = JobModel.fromJson(jobData);
            final status = app['status'] ?? 'pending';
            
            Color statusColor;
            switch (status.toLowerCase()) {
              case 'reviewed': statusColor = Colors.blue; break;
              case 'shortlisted': statusColor = Colors.green; break;
              case 'rejected': statusColor = Colors.red; break;
              default: statusColor = Colors.orange;
            }

            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 10, offset: const Offset(0, 3))],
              ),
              child: Row(children: [
                CircleAvatar(radius: 22, backgroundColor: job.companyColor,
                    child: Text(job.initial,
                        style: const TextStyle(color: Colors.white,
                            fontSize: 16, fontWeight: FontWeight.bold))),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(job.title,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  Text(job.companyName,
                      style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ])),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(status.toString().capitalizeFirst!,
                      style: TextStyle(fontSize: 11, color: statusColor,
                          fontWeight: FontWeight.w600)),
                ),
              ]),
            );
          }).toList(),
        ),
      );
    });
  }

  Widget _sectionCard({required String title, required IconData icon, required Widget child}) {
    return Container(
      width: double.infinity, padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, color: _primaryColor, size: 20),
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 14),
        child,
      ]),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(children: [
      Container(width: 36, height: 36,
          decoration: BoxDecoration(color: const Color(0xFFE8E8FF),
              borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: _primaryColor, size: 18)),
      const SizedBox(width: 12),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      ]),
    ]);
  }

  Widget _experienceItem({required IconData icon, required String title,
    required String subtitle, required Color color}) {
    return Row(children: [
      Container(width: 40, height: 40,
          decoration: BoxDecoration(color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: color, size: 20)),
      const SizedBox(width: 12),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ]),
    ]);
  }
}

// ══════════════════════════════════════════════════════════════
//  EDIT PROFILE PAGE
// ══════════════════════════════════════════════════════════════

class EditProfilePage extends StatefulWidget {
  final UserModel user;
  final File? profileImage;
  final Uint8List? webImage;

  const EditProfilePage({
    super.key,
    required this.user,
    this.profileImage,
    this.webImage,
  });

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  static const _primaryColor = Color(0xFF3D3DC4);

  File?      _profileImage;
  Uint8List? _webImage;

  final ImagePicker _picker = ImagePicker();

  late TextEditingController _nameCtrl;
  late TextEditingController _titleCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _locationCtrl;
  late TextEditingController _experienceCtrl;
  late TextEditingController _educationCtrl;
  late TextEditingController _aboutCtrl;
  late TextEditingController _skillsCtrl;

  @override
  void initState() {
    super.initState();
    _profileImage = widget.profileImage;
    _webImage     = widget.webImage;
    _nameCtrl       = TextEditingController(text: widget.user.fullName);
    _titleCtrl      = TextEditingController(text: widget.user.title ?? '');
    _phoneCtrl      = TextEditingController(text: widget.user.phone ?? '');
    _emailCtrl      = TextEditingController(text: widget.user.email);
    _locationCtrl   = TextEditingController(text: widget.user.location ?? '');
    _experienceCtrl = TextEditingController(text: widget.user.experience ?? '');
    _educationCtrl  = TextEditingController(text: widget.user.education ?? '');
    _aboutCtrl      = TextEditingController(text: widget.user.about ?? '');
    _skillsCtrl     = TextEditingController(text: widget.user.skills.join(', '));
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _titleCtrl.dispose(); _phoneCtrl.dispose();
    _emailCtrl.dispose(); _locationCtrl.dispose(); _experienceCtrl.dispose();
    _educationCtrl.dispose(); _aboutCtrl.dispose(); _skillsCtrl.dispose();
    super.dispose();
  }

  void _saveProfile() {
    final skillsList = _skillsCtrl.text.trim().split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    Navigator.pop(context, {
      'full_name':   _nameCtrl.text.trim(),
      'title':       _titleCtrl.text.trim(),
      'phone':       _phoneCtrl.text.trim(),
      'email':       _emailCtrl.text.trim(),
      'location':    _locationCtrl.text.trim(),
      'experience':  _experienceCtrl.text.trim(),
      'education':   _educationCtrl.text.trim(),
      'about':       _aboutCtrl.text.trim(),
      'skills':      skillsList,
      'profileImage': _profileImage,
      'webImage':    _webImage,
    });
  }

  // ── Pick image — web + mobile ──
  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: source, imageQuality: 80, maxWidth: 400, maxHeight: 400,
      );
      if (picked != null) {
        if (kIsWeb) {
          final bytes = await picked.readAsBytes();
          setState(() { _webImage = bytes; _profileImage = null; });
        } else {
          setState(() { _profileImage = File(picked.path); _webImage = null; });
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not access camera/gallery')),
        );
      }
    }
  }

  Widget _buildAvatarImage(double size) {
    if (widget.user.profileImage != null && _profileImage == null && _webImage == null) {
       return ClipOval(child: Image.network(widget.user.profileImage!, width: size, height: size, fit: BoxFit.cover));
    }

    if (kIsWeb && _webImage != null) {
      return ClipOval(child: Image.memory(_webImage!, width: size, height: size, fit: BoxFit.cover));
    } else if (!kIsWeb && _profileImage != null) {
      return ClipOval(child: Image.file(_profileImage!, width: size, height: size, fit: BoxFit.cover));
    }
    
    final initials = _nameCtrl.text.trim().isNotEmpty
        ? _nameCtrl.text.trim().split(' ').take(2).map((e) => e[0]).join().toUpperCase()
        : 'U';
    return Center(
      child: Text(initials,
          style: TextStyle(color: Colors.white, fontSize: size * 0.3,
              fontWeight: FontWeight.bold)),
    );
  }

  void _showImageSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          const Text('Change Photo',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          if (!kIsWeb)
            ListTile(
              leading: const Icon(Icons.camera_alt, color: _primaryColor),
              title: const Text('Take a Photo'),
              onTap: () async { Navigator.pop(context); await _pickImage(ImageSource.camera); },
            ),
          ListTile(
            leading: const Icon(Icons.photo_library, color: Colors.green),
            title: const Text('Choose from Gallery'),
            onTap: () async { Navigator.pop(context); await _pickImage(ImageSource.gallery); },
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Edit Profile',
            style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
        actions: [
          TextButton(
            onPressed: _saveProfile,
            child: const Text('Save',
                style: TextStyle(color: _primaryColor, fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          // ── Avatar ──
          Center(
            child: GestureDetector(
              onTap: _showImageSheet,
              child: Stack(children: [
                Container(
                  width: 100, height: 100,
                  decoration: BoxDecoration(
                    color: _primaryColor, shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: _primaryColor.withValues(alpha: 0.3),
                        blurRadius: 16, offset: const Offset(0, 6))],
                  ),
                  child: _buildAvatarImage(100),
                ),
                Positioned(
                  right: 0, bottom: 0,
                  child: Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(color: _primaryColor, shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2)),
                    child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                  ),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 8),
          const Text('Tap to change photo',
              style: TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 24),

          _buildSection(title: 'Personal Information', icon: Icons.person_outline,
              children: [
                _buildField('Full Name', _nameCtrl, Icons.person_outline),
                _buildField('Job Title', _titleCtrl, Icons.work_outline),
              ]),
          const SizedBox(height: 16),

          _buildSection(title: 'Contact Information', icon: Icons.contact_page_outlined,
              children: [
                _buildField('Phone', _phoneCtrl, Icons.phone_outlined,
                    keyboardType: TextInputType.phone),
                _buildField('Email', _emailCtrl, Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress, readOnly: true),
                _buildField('Location', _locationCtrl, Icons.location_on_outlined),
              ]),
          const SizedBox(height: 16),

          _buildSection(title: 'Education & Experience', icon: Icons.school_outlined,
              children: [
                _buildField('Education', _educationCtrl, Icons.school_outlined),
                _buildField('Experience', _experienceCtrl, Icons.work_history_outlined),
              ]),
          const SizedBox(height: 16),

          _buildSection(title: 'My Skills', icon: Icons.star_outline,
              children: [
                _buildField('Skills (separate with comma)', _skillsCtrl, Icons.star_outline, 
                    hint: 'e.g. Flutter, Dart, UI/UX'),
              ]),
          const SizedBox(height: 16),

          _buildSection(title: 'About Me', icon: Icons.info_outline,
              children: [
                _buildField('About', _aboutCtrl, Icons.notes, maxLines: 4),
              ]),
          const SizedBox(height: 32),

          SizedBox(
            width: double.infinity, height: 54,
            child: ElevatedButton(
              onPressed: _saveProfile,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: const Text('Save Changes',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }

  Widget _buildSection({required String title, required IconData icon,
    required List<Widget> children}) {
    return Container(
      width: double.infinity, padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, color: _primaryColor, size: 20),
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 16),
        ...children,
      ]),
    );
  }

  Widget _buildField(String label, TextEditingController controller, IconData icon,
      {TextInputType keyboardType = TextInputType.text, int maxLines = 1, bool readOnly = false, String? hint}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey,
            fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          readOnly: readOnly,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: maxLines == 1
                ? Icon(icon, color: _primaryColor, size: 18) : null,
            filled: true,
            fillColor: readOnly ? Colors.grey.shade100 : const Color(0xFFF8F8FF),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE8E8FF))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE8E8FF))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: _primaryColor, width: 1.5)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ]),
    );
  }
}
