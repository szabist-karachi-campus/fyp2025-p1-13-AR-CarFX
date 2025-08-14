import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        backgroundColor: Color(0xFF01152e),
        centerTitle: true,
        title: const Text(
          '',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
        ),
        elevation: 0,
        iconTheme: IconThemeData(color:Color(0xFFFFFFFF)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'About CarFX',
                style: TextStyle(
                  color: colorScheme.onBackground,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Divider(color: colorScheme.primary, thickness: 1.5),
              const SizedBox(height: 20),
              Text(
                'CarFX is an innovative platform designed for car enthusiasts and individuals who love to customize their vehicles. '
                'Our app provides a virtual environment to experiment with different car designs, ensuring you find the perfect look for your vehicle. '
                'From colors to accessories, CarFX has it all!',
                style: TextStyle(color: colorScheme.onSurface, fontSize: 16, height: 1.5),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Icon(Icons.star, color: colorScheme.primary, size: 28),
                  const SizedBox(width: 10),
                  Text(
                    'Version 1.0.0',
                    style: TextStyle(color: colorScheme.onSurface, fontSize: 16),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                decoration: BoxDecoration(
                  color: colorScheme.surface.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Features:',
                      style: TextStyle(
                        color: colorScheme.primary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '• Real-time car customization\n'
                      '• Extensive selection of colors, wheels, and accessories\n'
                      '• High-quality 3D visualizations\n'
                      '• User-friendly and intuitive design\n'
                      '• Seamless sharing to social media\n'
                      '• Future-proof with frequent updates and new features',
                      style: TextStyle(color: colorScheme.onSurface, fontSize: 16),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              Center(
                child: Column(
                  children: [
                    Text(
                      'Made with ❤️ by',
                      style: TextStyle(
                        color: colorScheme.onSurface.withOpacity(0.7),
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Talal Hussain and Nancy Rohera',
                      style: TextStyle(
                        color: colorScheme.primary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Contact Support'),
              content: const Text('For support, please contact us at:\nsupport@carfx.com'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            ),
          );
        },
        backgroundColor: colorScheme.primary,
        child: const Icon(Icons.support_agent),
      ),
    );
  }
}
