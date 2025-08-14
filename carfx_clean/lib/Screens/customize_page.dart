import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import 'select_customization_page.dart';

class CustomizeCarPage extends StatefulWidget {
  final String username;

  const CustomizeCarPage({super.key, required this.username});

  @override
  State<CustomizeCarPage> createState() => _CustomizeCarPageState();
}

class _CustomizeCarPageState extends State<CustomizeCarPage>
    with SingleTickerProviderStateMixin {
  String searchQuery = "";
  String? selectedMake;
  String? selectedModel;
  Map<String, String>? selectedCar;

  List<Map<String, String>> cars = [];
  List<Map<String, String>> filteredCars = [];
  List<String> makes = [];
  List<String> models = [];

  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;
  bool showAnimation = false;

  @override
  void initState() {
    super.initState();

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    fetchCars().then((fetchedCars) {
      if (!mounted) return;
      setState(() {
        cars = fetchedCars;
        filteredCars = cars;
        makes = cars.map((car) => car['brand']!).toSet().toList();
      });
    });

    _controller = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    );

    _offsetAnimation = Tween<Offset>(
      begin: const Offset(-1.5, 0.0),
      end: const Offset(1.5, 0.0),
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && selectedCar != null) {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => SelectCustomizationPage(
              car: selectedCar!,
              username: widget.username,
            ),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  Future<List<Map<String, String>>> fetchCars() async {
    try {
      final response =
          await http.get(Uri.parse('http://10.176.218.62:3000/api/dataset/cars'));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map<Map<String, String>>((car) {
          final assetPath = "assets/pictures/${car['pictureFilePath']}";
          return {
            'modelName': car['modelName'].toString(),
            'brand': car['brand'].toString(),
            'year': car['year'].toString(),
            'modelFilePath': car['modelFilePath'].toString(),
            'pictureFilePath': assetPath,
            'format': car['format'].toString(),
          };
        }).toList();
      } else {
        debugPrint("Failed to load cars: ${response.statusCode}");
        return [];
      }
    } catch (e) {
      debugPrint("Fetch error: $e");
      return [];
    }
  }

  void filterCars() {
    setState(() {
      filteredCars = cars.where((car) {
        final matchesSearch = searchQuery.isEmpty ||
            car['modelName']!.toLowerCase().contains(searchQuery.toLowerCase());
        final matchesMake = selectedMake == null || car['brand'] == selectedMake;
        final matchesModel = selectedModel == null || car['year'] == selectedModel;
        return matchesSearch && matchesMake && matchesModel;
      }).toList();
    });
  }

  void clearFilters() {
    setState(() {
      searchQuery = "";
      selectedMake = null;
      selectedModel = null;
      filteredCars = cars;
      models = [];
    });
  }

  void clearSelection() {
    setState(() {
      selectedCar = null;
    });
  }

  void playAnimation(Map<String, String> car) {
    setState(() {
      selectedCar = car;
      showAnimation = true;
    });
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        backgroundColor: Color(0xFF01152e),
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        title: const Text(
          'Select Your Car',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  style: TextStyle(color: colorScheme.onSurface),
                  decoration: InputDecoration(
                    hintText: 'Search by Car Name',
                    hintStyle: const TextStyle(color: Colors.grey),
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    filled: true,
                    fillColor: colorScheme.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value;
                      filterCars();
                    });
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: clearFilters,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey,
                        ),
                        child: const Text('Clear Filters'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: clearSelection,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey,
                        ),
                        child: const Text('Clear Selection'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: filteredCars.isNotEmpty
                      ? GridView.builder(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 2 / 3,
                          ),
                          itemCount: filteredCars.length,
                          itemBuilder: (context, index) {
                            final car = filteredCars[index];
                            final isSelected = car == selectedCar;

                            return GestureDetector(
                              onTap: () => playAnimation(car),
                              child: Card(
                                color: isSelected
                                    ? colorScheme.primary
                                    : colorScheme.surface,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 4,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    AspectRatio(
                                      aspectRatio: 1.2,
                                      child: ClipRRect(
                                        borderRadius: const BorderRadius.vertical(
                                            top: Radius.circular(12)),
                                        child: Image.asset(
                                          car['pictureFilePath']!,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            car['modelName']!,
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: colorScheme.onSurface,
                                            ),
                                          ),
                                          Text(
                                            car['brand']!,
                                            style: TextStyle(
                                              color: colorScheme.onSurface,
                                            ),
                                          ),
                                          Text(
                                            car['year']!,
                                            style: TextStyle(
                                              color: colorScheme.onSurface
                                                  .withOpacity(0.8),
                                              fontStyle: FontStyle.italic,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        )
                      : Center(
                          child: Text(
                            'No cars found.',
                            style: TextStyle(
                              color: colorScheme.onSurface,
                              fontSize: 18,
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
          if (showAnimation)
            Positioned.fill(
              child: SlideTransition(
                position: _offsetAnimation,
                child: Center(
                  child: Image.asset(
                    'assets/animations/car_anim.png',
                    width: 200,
                    height: 100,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
