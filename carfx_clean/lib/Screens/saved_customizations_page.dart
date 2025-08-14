import 'dart:convert';
import 'package:carfx_clean/Screens/car_customizer_webview.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class SavedCustomizationsPage extends StatefulWidget {
  final String username;

  const SavedCustomizationsPage({super.key, required this.username});

  @override
  State<SavedCustomizationsPage> createState() => _SavedCustomizationsPageState();
}

class _SavedCustomizationsPageState extends State<SavedCustomizationsPage> {
  List<dynamic> customizations = [];
  bool isLoading = true;

  final String apiUrl = 'http://192.168.13.227:3000/api/customizations';

  final Map<String, String> paintColorNames = {
    "#ff0000": "Gloss Red",
    "#0000ff": "Ocean Blue",
    "#00ff00": "Lime Green",
    "#ffffff": "Pearl White",
    "#000000": "Midnight Black",
    "#ffa500": "Sunset Orange",
    "#800080": "Royal Purple",
    "#008080": "Teal Storm",
  };

  @override
  void initState() {
    super.initState();
    fetchCustomizations();
  }

  Future<void> fetchCustomizations() async {
    try {
      final response = await http.get(Uri.parse('$apiUrl/${widget.username}'));

      if (response.statusCode == 200) {
        setState(() {
          customizations = jsonDecode(response.body);
          isLoading = false;
        });
      } else {
        throw Exception('Failed to load');
      }
    } catch (e) {
      debugPrint("Error: $e");
      setState(() => isLoading = false);
    }
  }

  void openCustomization(Map<String, dynamic> customization) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CarCustomizerWebView(
          modelFilePath: customization['carModel'] ?? '',
          rimFilePath: customization['rimFilePath'] ?? '',
          spoilerFilePath: customization['spoilerFilePath'] ?? '',
          modelName: customization['modelName'] ?? 'Unknown Model',
          rimName: customization['rimName'] ?? 'Default Rim',
          spoilerName: customization['spoilerName'] ?? 'Default Spoiler',
          username: widget.username,
        ),
      ),
    );
  }

  Future<void> deleteCustomization(String carModel) async {
    final deleteUrl = Uri.parse('$apiUrl/${widget.username}/${Uri.encodeComponent(carModel)}');

    try {
      final response = await http.delete(deleteUrl);

      if (response.statusCode == 200) {
        setState(() {
          customizations.removeWhere((c) => c['carModel'] == carModel);
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Customization deleted successfully')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete: ${response.body}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).popUntil((route) => route.isFirst);
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Saved Customizations'),
          backgroundColor: Color(0xFF01152e),
          foregroundColor: Colors.white,
          iconTheme: const IconThemeData(color: Colors.white),
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                // Optional: Navigate to another screen
              },
            ),
          ],
        ),
        body: isLoading
            ? const Center(child: CircularProgressIndicator())
            : customizations.isEmpty
                ? const Center(child: Text("No saved customizations."))
                : ListView.builder(
                    itemCount: customizations.length,
                    itemBuilder: (context, index) {
                      final customization = customizations[index];
                      return Card(
                        margin: const EdgeInsets.all(10),
                        child: ListTile(
                          title: Text("Model: ${customization['modelName'] ?? customization['carModel']}"),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Paint: ${paintColorNames[customization['paintColor']] ?? 'unknown model'}"),
                              Text("Rim: ${customization['rimName'] ?? 'Not selected'}"),
                              Text("Spoiler: ${customization['spoilerName'] ?? 'Not selected'}"),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  ElevatedButton.icon(
                                    onPressed: () => openCustomization(customization),
                                    icon: const Icon(Icons.visibility),
                                    label: const Text('View'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.blueAccent,
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  ElevatedButton.icon(
                                    onPressed: () => deleteCustomization(customization['carModel']),
                                    icon: const Icon(Icons.delete),
                                    label: const Text('Delete'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.redAccent,
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
