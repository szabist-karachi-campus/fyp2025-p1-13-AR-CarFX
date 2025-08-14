import 'dart:convert';
import 'package:carfx_clean/Screens/edit_password_page.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AccountManagementPage extends StatelessWidget {
  final String username;
  final String email;

  const AccountManagementPage({super.key, required this.username, required this.email});

  Future<void> _updateAccountField(
      BuildContext context, String field, String newValue) async {
    String url = '';

    if (field == 'email') {
      url = 'http://192.168.100.5:3000/api/changeemail';
    } else if (field == 'username') {
      url = 'http://192.168.100.5:3000/api/changeusername';
    } else {
      return;
    }

    final Map<String, dynamic> requestBody = (field == 'email')
        ? {'email': newValue}
        : {'username': newValue};

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$field updated successfully!')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update. Try again.')),
        );
      }
    } catch (e) {
      debugPrint('Error during update: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error occurred. Please try again later.')),
      );
    }
  }

  void _showChangeDialog(BuildContext context, String field) {
    final TextEditingController controller = TextEditingController();
    final colorScheme = Theme.of(context).colorScheme;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: colorScheme.surface,
          title: Text('Change $field', style: TextStyle(color: colorScheme.onSurface)),
          content: TextField(
            controller: controller,
            style: TextStyle(color: colorScheme.onSurface),
            decoration: InputDecoration(
              filled: true,
              fillColor: colorScheme.background,
              hintText: 'Enter new $field',
              hintStyle: const TextStyle(color: Colors.grey),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10.0),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel', style: TextStyle(color: Colors.redAccent)),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Save', style: TextStyle(color: Colors.greenAccent)),
              onPressed: () {
                if (controller.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Field cannot be empty')),
                  );
                } else {
                  _updateAccountField(context, field, controller.text);
                  Navigator.of(context).pop();
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final iconColor = colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF01152e),
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Account Management'),
        centerTitle: true,
      ),
      backgroundColor: colorScheme.background,
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Text(
            'Manage your account settings and update your details below.',
            style: TextStyle(color: colorScheme.onSurface.withOpacity(0.7), fontSize: 16),
          ),
          const SizedBox(height: 20),
          ListTile(
            leading: Icon(Icons.person, color: iconColor),
            title: Text('Change Username', style: TextStyle(color: colorScheme.primary)),
            trailing: Icon(Icons.arrow_forward_ios, color: iconColor),
            onTap: () => _showChangeDialog(context, 'username'),
          ),
          Divider(color: Colors.grey[700]),
          ListTile(
            leading: Icon(Icons.email, color: iconColor),
            title: Text('Change Email', style: TextStyle(color: colorScheme.primary)),
            trailing: Icon(Icons.arrow_forward_ios, color: iconColor),
            onTap: () => _showChangeDialog(context, 'email'),
          ),
          Divider(color: Colors.grey[700]),
          ListTile(
            leading: Icon(Icons.lock, color: iconColor),
            title: Text('Change Password', style: TextStyle(color: colorScheme.primary)),
            trailing: Icon(Icons.arrow_forward_ios, color: iconColor),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const EditPasswordPage()),
            ),
          ),
        ],
      ),
    );
  }
}
