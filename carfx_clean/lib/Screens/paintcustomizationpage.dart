import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PaintCustomizationPage extends StatefulWidget {
  final Map<String, dynamic> car;

  const PaintCustomizationPage({super.key, required this.car});

  @override
  State<PaintCustomizationPage> createState() => _PaintCustomizationPageState();
}

class _PaintCustomizationPageState extends State<PaintCustomizationPage> {
  @override
  void initState() {
    super.initState();
    // Lock orientation to landscape
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeRight,
      DeviceOrientation.landscapeLeft,
    ]);
  }

  @override
  void dispose() {
    // Reset orientation to portrait on page exit
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Car Customization"),
      ),
      body: Center(
        child: Text(
          "Paint customization for ${widget.car['name'] ?? 'your car'}",
          style: const TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}
