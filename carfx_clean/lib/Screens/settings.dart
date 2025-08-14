import 'package:carfx_clean/Screens/AccountManagement.dart';
import 'package:carfx_clean/Screens/about.dart';
import 'package:carfx_clean/Screens/helpandsupportpage.dart';
import 'package:carfx_clean/Screens/welcome.dart';
import 'package:carfx_clean/theme/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SettingsPage extends StatefulWidget {
  final String username;
  final String email;

  const SettingsPage({
    super.key,
    required this.email,
    required this.username,
  });

  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool notificationsEnabled = true;

  void _showOptionDialog(BuildContext context, String title, List<String> options) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          title: Text(
            title,
            style: TextStyle(color: Theme.of(context).colorScheme.onBackground),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: options.map((option) {
              return ListTile(
                title: Text(option, style: TextStyle(color: Theme.of(context).colorScheme.onBackground)),
                onTap: () {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '$option selected',
                        style: const TextStyle(color: Colors.white),
                      ),
                      backgroundColor: const Color(0xFFFF6D5E),
                    ),
                  );
                },
              );
            }).toList(),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel', style: TextStyle(color: Color(0xFFFF6D5E))),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => WelcomePage(
                  username: widget.username,
                  email: widget.email,
                ),
              ),
            );
          },
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10.0),
            child: Text('Account Settings', style: TextStyle(fontSize: 16, color: Color(0xFFFF6D5E))),
          ),
          ListTile(
            leading: const Icon(Icons.person, color: Color(0xFFFF6D5E)),
            title: const Text('Manage Account', style: TextStyle(color: Color(0xFFFF6D5E))),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AccountManagementPage(
                    username: widget.username,
                    email: widget.email,
                  ),
                ),
              );
            },
          ),
          Divider(color: Theme.of(context).dividerColor),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10.0),
            child: Text('App Preferences', style: TextStyle(fontSize: 16, color: Color(0xFFFF6D5E))),
          ),

          ListTile(
            leading: const Icon(Icons.brightness_6, color: Color(0xFFFF6D5E)),
            title: const Text('Light Mode', style: TextStyle(color: Color(0xFFFF6D5E))),
            trailing: Switch(
              value: !themeProvider.isDarkMode,
              onChanged: (bool value) {
                themeProvider.toggleTheme(!value);
              },
              activeColor: const Color(0xFFFF6D5E),
            ),
          ),
          Divider(color: Theme.of(context).dividerColor),

          ListTile(
            leading: const Icon(Icons.notifications, color: Color(0xFFFF6D5E)),
            title: const Text('Notifications', style: TextStyle(color: Color(0xFFFF6D5E))),
            trailing: Switch(
              value: notificationsEnabled,
              onChanged: (bool value) {
                setState(() {
                  notificationsEnabled = value;
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      notificationsEnabled ? 'Notifications Enabled' : 'Notifications Disabled',
                      style: const TextStyle(color: Colors.white),
                    ),
                    backgroundColor: const Color(0xFFFF6D5E),
                  ),
                );
              },
              activeColor: const Color(0xFFFF6D5E),
            ),
          ),
          Divider(color: Theme.of(context).dividerColor),

          ListTile(
            leading: const Icon(Icons.language, color: Color(0xFFFF6D5E)),
            title: const Text('Language', style: TextStyle(color: Color(0xFFFF6D5E))),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              _showOptionDialog(context, 'Select Language', ['English', 'Spanish', 'French']);
            },
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10.0),
            child: Text('Support', style: TextStyle(fontSize: 16, color: Color(0xFFFF6D5E))),
          ),

          ListTile(
            leading: const Icon(Icons.help, color: Color(0xFFFF6D5E)),
            title: const Text('Help & Support', style: TextStyle(color: Color(0xFFFF6D5E))),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HelpAndSupportPage()),
              );
            },
          ),
          Divider(color: Theme.of(context).dividerColor),

          ListTile(
            leading: const Icon(Icons.info, color: Color(0xFFFF6D5E)),
            title: const Text('About', style: TextStyle(color: Color(0xFFFF6D5E))),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AboutPage()),
              );
            },
          ),
        ],
      ),
    );
  }
}
