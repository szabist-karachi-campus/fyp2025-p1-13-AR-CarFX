import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:http/http.dart' as http;
import 'package:carfx_clean/Screens/welcome.dart';

class CarCustomizerWebView extends StatefulWidget {
  final String modelFilePath;
  final String rimFilePath;
  final String spoilerFilePath;
  final String username;
  final String modelName;
  final String rimName;
  final String spoilerName;

  const CarCustomizerWebView({
    super.key,
    required this.modelFilePath,
    required this.rimFilePath,
    required this.spoilerFilePath,
    required this.username,
    required this.modelName,
    required this.rimName,
    required this.spoilerName,
  });

  @override
  State<CarCustomizerWebView> createState() => _CarCustomizerWebViewState();
}

class _CarCustomizerWebViewState extends State<CarCustomizerWebView> {
  final String ngrokUrl = 'https://1f7fe5828d4e.ngrok-free.app';
  final String backendUrl = 'http://10.176.218.62:3000/api/customizations';

  late InAppWebViewController webViewController;
  late String selectedCarModel;

  @override
  void initState() {
    super.initState();
    selectedCarModel = widget.modelFilePath;

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  void loadAssetsToWebView() {
    final rimPath = widget.rimFilePath;
    final spoilerPath = widget.spoilerFilePath;

    final jsCode = """
      console.log('JS: Loading car model: "$selectedCarModel"');
      console.log('JS: Loading rim path: "$rimPath"');
      console.log('JS: Loading spoiler path: "$spoilerPath"');

      if (typeof loadCarModel === 'function') {
        selectedRimModelFile = "$rimPath";
        selectedSpoilerModelFile = "$spoilerPath";

        loadCarModel("$selectedCarModel");

        // Wait for 1 second after model loads before applying custom parts
        setTimeout(() => {
          if (typeof addRims === 'function') addRims("$rimPath");
          if (typeof addSpoiler === 'function') addSpoiler("$spoilerPath");
        }, 1000);
      } else {
        console.error('JS: loadCarModel is not defined!');
      }
    """;

    webViewController.evaluateJavascript(source: jsCode);
  }

  Future<void> saveCustomizationToBackend(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse(backendUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Customization saved successfully')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${response.body}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save customization: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Car Customizer'),
        backgroundColor: const Color.fromARGB(0, 68, 137, 255),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Going back to Welcome Page"),
                duration: Duration(seconds: 1),
              ),
            );

            Future.delayed(const Duration(milliseconds: 1200), () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => WelcomePage(
                    username: widget.username,
                    email: '', // optional, update if available
                  ),
                ),
              );
            });
          },
        ),
      ),
      body: SafeArea(
        child: InAppWebView(
          initialUrlRequest: URLRequest(url: WebUri(ngrokUrl)),
          initialSettings: InAppWebViewSettings(
            javaScriptEnabled: true,
            mediaPlaybackRequiresUserGesture: false,
            supportZoom: true,
            builtInZoomControls: true,
            displayZoomControls: false,
            useWideViewPort: true,
            allowsBackForwardNavigationGestures: true,
          ),
          onWebViewCreated: (controller) {
            webViewController = controller;

            controller.addJavaScriptHandler(
              handlerName: 'saveCustomization',
              callback: (args) async {
                final customization = Map<String, dynamic>.from(args[0]);

                customization['username'] = widget.username;
                customization['carModel'] = widget.modelFilePath;
                customization['rimPath'] = widget.rimFilePath;
                customization['spoilerPath'] = widget.spoilerFilePath;
                customization['modelName'] = widget.modelName;
                customization['rimName'] = widget.rimName;
                customization['spoilerName'] = widget.spoilerName;

                await saveCustomizationToBackend(customization);
                debugPrint('FINAL payload to backend: ${jsonEncode(customization)}');
              },
            );
          },
          onLoadStop: (controller, url) async {
            await controller.evaluateJavascript(
              source: "document.body.style.touchAction = 'auto';",
            );
            loadAssetsToWebView();
          },
          onConsoleMessage: (controller, consoleMessage) {
            debugPrint("WebView Console: ${consoleMessage.message}");
          },
        ),
      ),
    );
  }
}
