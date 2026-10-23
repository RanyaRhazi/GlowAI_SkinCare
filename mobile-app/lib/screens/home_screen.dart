// HomeScreen.dart
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import '../constants/colors.dart';
import 'analysis_screen.dart';
import 'dashboard_screen.dart';
import '../widgets/app_drawer.dart';
import 'package:http_parser/http_parser.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  final String baseUrl = 'https://api.yourglow.ai/api';
  // Function to upload the captured image to localhost:5000
  Future<Map<String, dynamic>> _uploadPhoto(XFile photo) async {
    final bytes = await photo.readAsBytes();
    final uri = Uri.parse('$baseUrl/analysis/predict');
    // Get the mime type from the file extension
    final String mimeType = photo.path.endsWith('.png')
        ? 'image/png'
        : photo.path.endsWith('.gif')
            ? 'image/gif'
            : 'image/jpeg'; // Default to jpeg for jpg and other formats

    final request = http.MultipartRequest('POST', uri)
      ..files.add(
        http.MultipartFile.fromBytes(
          'image', // key expected by the backend
          bytes,
          filename: 'selfie.jpg',
          contentType: MediaType.parse(mimeType), // Add content type
        ),
      );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      debugPrint('Upload successful! Response: ${response.body}');
      return responseData;
    } else {
      throw Exception(
          'Failed to upload image. Status Code: ${response.statusCode} - Response: ${response.body}');
    }
  }

  // Function to handle image capture, upload, and navigation to AnalysisScreen.
  Future<void> _startAnalysis(BuildContext context) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      // Show a loading indicator while the image is uploading and processing.
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text(
                'Processing image...',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
      );

      try {
        // Upload the image and wait for processing to complete
        final analysisData = await _uploadPhoto(image);

        // Remove the loading indicator
        Navigator.of(context).pop();

        // Navigate to the AnalysisScreen with the response data
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => AnalysisScreen(analysisData: analysisData),
          ),
        );
      } catch (e) {
        Navigator.of(context).pop(); // Remove the loading indicator
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error processing image: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightGray,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.darkBlue),
      ),
      drawer: const AppDrawer(),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.blueGray, AppColors.lightBlue],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(60),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.darkBlue.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  FontAwesomeIcons.handSparkles,
                  size: 50,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'GlowAI',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkBlue,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Beauty Tailored to You',
                style: TextStyle(
                  fontSize: 18,
                  color: AppColors.darkBlue.withOpacity(0.8),
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 48),
              ElevatedButton.icon(
                onPressed: () async {
                  await _startAnalysis(context);
                },
                icon: const Icon(
                  FontAwesomeIcons.camera,
                  size: 18,
                ),
                label: const Text(
                  'Start Analysis',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.blueGray,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 3,
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const DashboardScreen(),
                    ),
                  );
                },
                child: Text(
                  'View Dashboard',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.darkBlue,
                    fontWeight: FontWeight.w500,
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
