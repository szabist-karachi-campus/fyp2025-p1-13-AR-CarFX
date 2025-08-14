import 'package:flutter/material.dart';

class HelpAndSupportPage extends StatelessWidget {
  const HelpAndSupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF01152e),
        title: const Text('Help & Support', style: TextStyle(color: Colors.white)),
        elevation: 0, // Remove app bar shadow
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      backgroundColor: const Color(0xFF01152e),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            // Title for help and support
            const Text(
              'Welcome to Help & Support',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 10),
            Divider(color: const Color(0xFFFF6D5E), thickness: 1.5), // Orange divider
            const SizedBox(height: 20),
            
            
            // Introduction Text
            const Text(
              'If you have any questions or issues, feel free to reach out to us. Below are some common support options:',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 20),

            // Contact Us Section
            _buildSupportOption(
              context,
              icon: Icons.phone,
              title: 'Contact Us',
              description: 'Call us at +92 319 0009110 or email us at support@carfx.com',
              onTap: () {
              
              },
            ),
            const SizedBox(height: 20),

            // FAQ Section
            _buildSupportOption(
              context,
              icon: Icons.help,
              title: 'FAQ',
              description: 'Visit our Frequently Asked Questions section for quick solutions.',
              onTap: () {
              
              },
            ),
            const SizedBox(height: 20),

            // Feedback Section
            _buildSupportOption(
              context,
              icon: Icons.feedback,
              title: 'Give Feedback',
              description: 'We value your feedback. Let us know how we can improve.',
              onTap: () {
              
              },
            ),
            const SizedBox(height: 20),

            // Support Page Footer
            const Divider(color: Colors.white30),
            const SizedBox(height: 10),
            const Text(
              'Your feedback is important to us!',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSupportOption(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String description,
        required Function onTap,
      }) {
    return GestureDetector(
      onTap: () => onTap(),
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: const Color(0xFF021F44),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              offset: const Offset(0, 4),
              blurRadius: 6,
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 30),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
