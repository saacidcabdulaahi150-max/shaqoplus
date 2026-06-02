import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:job_finder/presentation/controllers/auth_controller.dart';
import 'package:job_finder/core/services/local_storage_service.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final AuthController authController = Get.find<AuthController>();
  final LocalStorageService _storage = Get.find<LocalStorageService>();
  
  bool _isDarkMode = Get.isDarkMode;
  String _selectedLanguage = 'English';

  static const primaryColor = Color(0xFF3D3DC4);

  void _toggleTheme(bool value) {
    setState(() {
      _isDarkMode = value;
    });
    Get.changeThemeMode(value ? ThemeMode.dark : ThemeMode.light);
    _storage.setBool('is_dark_mode', value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).cardColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Theme.of(context).iconTheme.color, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Settings',
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            _buildSection(
              title: 'Account',
              items: [
                _settingsTile(Icons.person_outline, 'Profile Information', () {
                  Get.snackbar('Account', 'Coming soon: View your full profile details.');
                }),
                _settingsTile(Icons.lock_outline, 'Security & Password', () {
                  Get.snackbar('Security', 'Coming soon: Change password and 2FA.');
                }),
                _settingsTile(Icons.notifications_none, 'Notifications', () {
                  Get.snackbar('Notifications', 'Coming soon: Notification preferences.');
                }),
              ],
            ),
            const SizedBox(height: 20),
            _buildSection(
              title: 'General',
              items: [
                _settingsTile(Icons.language_outlined, 'Language', _showLanguageDialog, trailing: _selectedLanguage),
                _settingsTile(
                  Icons.dark_mode_outlined, 
                  'Dark Mode', 
                  () {}, 
                  isSwitch: true, 
                  switchValue: _isDarkMode, 
                  onSwitchChanged: _toggleTheme
                ),
                _settingsTile(Icons.help_outline, 'Help & Support', () {
                  Get.snackbar('Support', 'Contact: support@shaqoplus.com');
                }),
              ],
            ),
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ListTile(
                onTap: () => _showLogoutDialog(context, authController),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                tileColor: Colors.red.withValues(alpha: 0.1),
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text(
                  'Log Out',
                  style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.red),
              ),
            ),
            const SizedBox(height: 40),
            Text(
              'App Version 1.0.0',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required List<Widget> items}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Text(
            title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(children: items),
        ),
      ],
    );
  }

  Widget _settingsTile(IconData icon, String title, VoidCallback onTap,
      {String? trailing, bool isSwitch = false, bool? switchValue, Function(bool)? onSwitchChanged}) {
    return ListTile(
      onTap: isSwitch ? null : onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: primaryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: primaryColor, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      trailing: isSwitch
          ? Switch(
              value: switchValue ?? false, 
              onChanged: onSwitchChanged, 
              activeColor: primaryColor
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (trailing != null)
                  Text(trailing, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
              ],
            ),
    );
  }

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Language'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _languageOption('English'),
            _languageOption('Somali'),
            _languageOption('Arabic'),
          ],
        ),
      ),
    );
  }

  Widget _languageOption(String lang) {
    return ListTile(
      title: Text(lang),
      onTap: () {
        setState(() {
          _selectedLanguage = lang;
        });
        Navigator.pop(context);
        Get.snackbar('Language', 'Language changed to $lang');
      },
    );
  }

  void _showLogoutDialog(BuildContext context, AuthController controller) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Log Out'),
        content: const Text('Ma hubtaa inaad ka baxdo akoonkaaga?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Maya', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              controller.logout();
            },
            child: const Text('Haa, Bax', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
