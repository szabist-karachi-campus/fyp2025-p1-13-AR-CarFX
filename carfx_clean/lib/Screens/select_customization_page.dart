import 'package:carfx_clean/Screens/car_customizer_webview.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class SelectCustomizationPage extends StatefulWidget {
  final Map<String, String> car;
  final String username;

  const SelectCustomizationPage({
    super.key,
    required this.car,
    required this.username,
  });

  @override
  State<SelectCustomizationPage> createState() => _SelectCustomizationPageState();
}

class _SelectCustomizationPageState extends State<SelectCustomizationPage> {
  List<Map<String, dynamic>> rims = [];
  List<Map<String, dynamic>> spoilers = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    setState(() {
      isLoading = true;
    });

    await Future.wait([
      fetchRims(),
      fetchSpoilers(),
      Future.delayed(const Duration(seconds: 3)),
    ]);

    setState(() {
      isLoading = false;
    });
  }

  Future<void> fetchRims() async {
    try {
      final response = await http.get(Uri.parse('http://10.176.218.62:3000/api/Rim'));
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        rims = data.map((e) => {
              "rimName": e['rimName'],
              "rimFilePath": e['rimFilePath'],
            }).toList();
      }
    } catch (e) {
      debugPrint("Error fetching rims: $e");
    }
  }

  Future<void> fetchSpoilers() async {
    try {
      final response = await http.get(Uri.parse('http://10.176.218.62:3000/api/Spoiler'));
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        spoilers = data.map((e) => {
              "spoilerName": e['spoilerName'],
              "spoilerFilePath": e['spoilerFilePath'],
            }).toList();
      }
    } catch (e) {
      debugPrint("Error fetching spoilers: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context);
        return false;
      },
      child: Scaffold(
        backgroundColor: colorScheme.background,
        appBar: AppBar(
          backgroundColor: Color(0xFF01152e),
          foregroundColor: Colors.white,
          iconTheme: const IconThemeData(color: Colors.white),
          elevation: 0,
          title: Text(
            'Your Car: ${widget.car['modelName']}',
            style: TextStyle(
              color: Colors.white,
            ),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  widget.car['pictureFilePath'] ?? 'assets/images/default_car.png',
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                '${widget.car['brand']} ${widget.car['modelName']}',
                style: TextStyle(
                  color: colorScheme.onBackground,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              Text(
                'Ready to customize your car in 3D?',
                style: TextStyle(
                  color: colorScheme.onSurface.withOpacity(0.7),
                  fontSize: 18,
                ),
                textAlign: TextAlign.center,
              ),
              if (isLoading) ...[
                const SizedBox(height: 20),
                const CircularProgressIndicator(color: Colors.orangeAccent),
                const SizedBox(height: 10),
                Text(
                  'Please wait while your car is being ready',
                  style: TextStyle(
                    color: colorScheme.onSurface.withOpacity(0.7),
                    fontSize: 18,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              const Spacer(),
              if (!isLoading)
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CarCustomizerWebView(
                          modelFilePath: widget.car['modelFilePath']!,
                          rimFilePath: rims.isNotEmpty ? rims.first['rimFilePath'] : '',
                          spoilerFilePath:
                              spoilers.isNotEmpty ? spoilers.first['spoilerFilePath'] : '',
                          username: widget.username,
                          modelName: widget.car['modelName'] ?? 'Unknown Model',
                          rimName: rims.isNotEmpty ? rims.first['rimName'] : 'Default Rim',
                          spoilerName: spoilers.isNotEmpty
                              ? spoilers.first['spoilerName']
                              : 'Default Spoiler',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.build, size: 24),
                  label: const Text('Start Customizing'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
