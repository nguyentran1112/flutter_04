import 'package:flutter/material.dart';

class SettingPage extends StatefulWidget {
  const SettingPage({super.key});

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  // State variables for settings
  bool _notificationsEnabled = true;
  String _currentTheme = 'Hệ thống'; // 'System', 'Light', 'Dark'

  // List of theme options
  final List<String> _themeOptions = ['Hệ thống', 'Sáng', 'Tối'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cài đặt'), // Settings Title
        centerTitle: false,
        backgroundColor: Colors.teal,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: <Widget>[
          // --- General Settings Section ---
          const Padding(
            padding: EdgeInsets.only(top: 8.0, bottom: 8.0),
            child: Text(
              'Cài đặt chung', // General Settings
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
          ),

          // 1. Notifications Toggle
          ListTile(
            leading: const Icon(Icons.notifications_active),
            title: const Text('Thông báo'), // Notifications
            subtitle: Text(_notificationsEnabled ? 'Đã bật' : 'Đã tắt'), // Enabled / Disabled
            trailing: Switch(
              value: _notificationsEnabled,
              onChanged: (bool value) {
                setState(() {
                  _notificationsEnabled = value;
                });
              },
              activeColor: Colors.teal,
            ),
          ),
          const Divider(),

          // 2. Theme Selection
          ListTile(
            leading: const Icon(Icons.palette),
            title: const Text('Giao diện'), // Theme
            trailing: DropdownButton<String>(
              value: _currentTheme,
              icon: const Icon(Icons.arrow_drop_down),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  setState(() {
                    _currentTheme = newValue;
                  });
                  // TODO: Apply theme change logic here
                }
              },
              items: _themeOptions.map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
            ),
          ),
          const Divider(),

          // --- App Information Section ---
          const Padding(
            padding: EdgeInsets.only(top: 16.0, bottom: 8.0),
            child: Text(
              'Thông tin ứng dụng', // App Information
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
          ),

          // 3. About
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Về chúng tôi'), // About
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              // TODO: Navigate to About Screen
              _showSimpleDialog(context, 'Thông tin', 'Phiên bản: 1.0.0');
            },
          ),
          const Divider(),

          // 4. Privacy Policy
          ListTile(
            leading: const Icon(Icons.policy_outlined),
            title: const Text('Chính sách bảo mật'), // Privacy Policy
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              _showSimpleDialog(context, 'Chính sách', 'Nội dung chính sách bảo mật...');
              // TODO: Open a web view or detailed policy page
            },
          ),
          OutlinedButton(onPressed: () => Navigator.pop(context), child: Text('Back'))
        ],
      ),
    );
  }

  // Helper function to show a simple dialog
  void _showSimpleDialog(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Đóng'),
            ),
          ],
        );
      },
    );
  }
}
