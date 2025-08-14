import 'package:flutter/material.dart';

class ViewCustomizationsPage extends StatefulWidget {
  const ViewCustomizationsPage({super.key});

  @override
  _ViewCustomizationsPageState createState() => _ViewCustomizationsPageState();
}

class _ViewCustomizationsPageState extends State<ViewCustomizationsPage> {
  final List<String> cars = ['Sedan', 'SUV', 'Truck', 'Convertible', 'Hatchback'];
  final Map<String, List<String>> carParts = {
    'Sedan': ['Hood', 'Wheels', 'Roof', 'Doors'],
    'SUV': ['Bumper', 'Wheels', 'Roof Rack', 'Doors'],
    // Add more cars and parts as needed
  };

  String? _selectedCar;
  String? _selectedPart;

  void _navigateToCustomizationPage() {
    if (_selectedCar != null && _selectedPart != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => Car3DCustomizationPage(
            car: _selectedCar!,
            part: _selectedPart!,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF01152e), // Navy Blue background
      appBar: AppBar(
        backgroundColor: const Color(0xFF01152e),
        title: const Text(
          'View Customizations',
          style: TextStyle(color: Colors.white, fontSize: 24),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            DropdownButton<String>(
              dropdownColor: const Color(0xFF01416F), // Lighter navy blue
              value: _selectedCar,
              hint: const Text(
                'Select a Car',
                style: TextStyle(color: Colors.white),
              ),
              items: cars.map((String car) {
                return DropdownMenuItem<String>(
                  value: car,
                  child: Text(car, style: const TextStyle(color: Colors.white)),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCar = value;
                  _selectedPart = null; // Reset part selection
                });
              },
            ),
            const SizedBox(height: 20),
            if (_selectedCar != null)
              DropdownButton<String>(
                dropdownColor: const Color(0xFF01416F), // Lighter navy blue
                value: _selectedPart,
                hint: const Text(
                  'Select a Part to Customize',
                  style: TextStyle(color: Colors.white),
                ),
                items: carParts[_selectedCar]!.map((String part) {
                  return DropdownMenuItem<String>(
                    value: part,
                    child: Text(part, style: const TextStyle(color: Colors.white)),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedPart = value;
                  });
                },
              ),
            const SizedBox(height: 30),
            if (_selectedCar != null && _selectedPart != null)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6D5E), // Orange button
                  padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: _navigateToCustomizationPage,
                child: const Text(
                  'Customize Part',
                  style: TextStyle(color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class Car3DCustomizationPage extends StatelessWidget {
  final String car;
  final String part;

  const Car3DCustomizationPage({super.key, required this.car, required this.part});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF01152e), // Navy Blue background
      appBar: AppBar(
        backgroundColor: const Color(0xFF01152e),
        title: Text(
          'Customize $part of $car',
          style: const TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              color: const Color(0xFF01416F), // Placeholder background
              height: 300,
              width: 300,
              child: const Center(
                child: Text(
                  '3D Car Model\n(Work in Progress)',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Customizing $part of $car')),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6D5E), // Orange button
                padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Apply Customization',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
