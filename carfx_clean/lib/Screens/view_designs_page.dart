import 'package:flutter/material.dart';

class ViewDesignsPage extends StatelessWidget {
  const ViewDesignsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Built-In Designs'),
        backgroundColor: Colors.black,
      ),
      body: Center(
        child: const Text(
          'Here you can browse built-in car designs!',
          style: TextStyle(fontSize: 18, color: Colors.white),
        ),
      ),
      backgroundColor: Colors.black,
    );
  }
}
