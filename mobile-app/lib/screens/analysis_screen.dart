// AnalysisScreen.dart
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../constants/colors.dart';

class AnalysisScreen extends StatelessWidget {
  final Map<String, dynamic> analysisData;
  final String baseUrl = 'https://api.yourglow.ai/api';

  const AnalysisScreen({super.key, required this.analysisData});

  @override
  Widget build(BuildContext context) {
    // Extract data from response
    final processedImagePath = analysisData['processed_image'] as String;
    final detections = (analysisData['detections'] as List<dynamic>?) ?? [];
    final deepSeekAnalysis = analysisData['deepSeekAnalysis'] as String?;
    final imageName = processedImagePath.split('/').last;

    // Group detections by class name
    final Map<String, double> groupedDetections = {};
    final Map<String, int> detectionCounts = {};

    for (var detection in detections) {
      final className =
          (detection['class_name'] ?? detection['class'] ?? 'Unknown')
              .toString();
      final confidence = detection['confidence'] ?? 0.0;

      if (groupedDetections.containsKey(className)) {
        groupedDetections[className] =
            groupedDetections[className]! + confidence;
        detectionCounts[className] = detectionCounts[className]! + 1;
      } else {
        groupedDetections[className] = confidence;
        detectionCounts[className] = 1;
      }
    }

    // Calculate average confidence for each class
    final Map<String, double> averageConfidence = {};
    groupedDetections.forEach((key, value) {
      averageConfidence[key] = value / detectionCounts[key]!;
    });

    // Extract products from AI analysis or use defaults
    List<Map<String, dynamic>> recommendedProducts = [];

    if (deepSeekAnalysis != null && deepSeekAnalysis.isNotEmpty) {
      // Look for product recommendations in the AI response
      final productLines = deepSeekAnalysis
          .split('\n')
          .where((line) =>
              line.contains(':') &&
              (line.contains('Cleanser') ||
                  line.contains('Moisturizer') ||
                  line.contains('Serum') ||
                  line.contains('SPF') ||
                  line.contains('Acid') ||
                  line.contains('Cream')))
          .toList();

      for (var line in productLines) {
        if (line.contains(':')) {
          final parts = line.split(':');
          if (parts.length > 1) {
            final name = parts[0].trim().replaceAll(RegExp(r'^[\d\.\s]+'), '');
            final desc = parts[1].trim();

            // Determine icon based on product name
            IconData icon = FontAwesomeIcons.bottleWater; // default
            if (name.toLowerCase().contains('cleanser') ||
                name.toLowerCase().contains('wash')) {
              icon = FontAwesomeIcons.pumpSoap;
            } else if (name.toLowerCase().contains('moisturizer') ||
                name.toLowerCase().contains('cream')) {
              icon = FontAwesomeIcons.droplet;
            } else if (name.toLowerCase().contains('spf') ||
                name.toLowerCase().contains('sun')) {
              icon = FontAwesomeIcons.sun;
            } else if (name.toLowerCase().contains('serum') ||
                name.toLowerCase().contains('acid')) {
              icon = FontAwesomeIcons.vial;
            }

            recommendedProducts.add({
              'name': name,
              'description': desc,
              'icon': icon,
            });
          }
        }
      }
    }

    // Use default products if none extracted from AI
    if (recommendedProducts.isEmpty) {
      if (averageConfidence.keys.any((k) => k.toLowerCase() == 'acne')) {
        recommendedProducts = [
          {
            'name': 'Salicylic Acid Cleanser',
            'description': 'Helps reduce acne and prevent breakouts',
            'icon': FontAwesomeIcons.pumpSoap
          },
          {
            'name': 'Oil-Free Moisturizer',
            'description': 'Hydrates without clogging pores',
            'icon': FontAwesomeIcons.droplet
          },
          {
            'name': 'Niacinamide Serum',
            'description': 'Reduces inflammation and oil production',
            'icon': FontAwesomeIcons.vial
          },
          {
            'name': 'Broad Spectrum SPF 30',
            'description': 'Daily sun protection',
            'icon': FontAwesomeIcons.sun
          },
        ];
      } else {
        recommendedProducts = [
          {
            'name': 'Gentle Cleanser',
            'description': 'Perfect for sensitive skin',
            'icon': FontAwesomeIcons.pumpSoap
          },
          {
            'name': 'Hydrating Moisturizer',
            'description': 'Maintains skin moisture balance',
            'icon': FontAwesomeIcons.droplet
          },
          {
            'name': 'Broad Spectrum SPF 30',
            'description': 'Daily sun protection',
            'icon': FontAwesomeIcons.sun
          },
        ];
      }
    }

    // Clean up the AI response to remove conversational elements
    String? cleanedAnalysis;
    if (deepSeekAnalysis != null) {
      cleanedAnalysis = deepSeekAnalysis
          .replaceAll(RegExp(r'Let me know if.*'), '')
          .replaceAll(RegExp(r'Hope this helps.*'), '')
          .replaceAll(RegExp(r'Feel free to.*'), '')
          .replaceAll('😊', '')
          .replaceAll('☺️', '')
          .trim();
    }

    return Scaffold(
      backgroundColor: AppColors.lightGray,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          color: AppColors.darkBlue,
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Skin Analysis',
          style: TextStyle(color: AppColors.darkBlue),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Processed image with analyzed skin
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxHeight: 350),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.darkBlue.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
                color: Colors.white,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.network(
                  '$baseUrl/analysis/files/processed/$imageName',
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return SizedBox(
                      height: 300,
                      child: Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                              : null,
                        ),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    debugPrint("Error loading image: $error");
                    return SizedBox(
                      height: 300,
                      child: const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.error_outline,
                                size: 48, color: Colors.red),
                            SizedBox(height: 16),
                            Text('Failed to load image'),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Analysis Results - grouped by class
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.darkBlue.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Analysis Results',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Display grouped detections
                  if (averageConfidence.isNotEmpty)
                    ...averageConfidence.entries.map((entry) {
                      final className = entry.key;
                      final confidence = entry.value;
                      final confidencePercentage =
                          (confidence * 100).toStringAsFixed(1);
                      final count = detectionCounts[className];

                      // Determine color based on confidence
                      Color confidenceColor;
                      if (confidence > 0.8) {
                        confidenceColor = Colors.red;
                      } else if (confidence > 0.5) {
                        confidenceColor = Colors.orange;
                      } else {
                        confidenceColor = Colors.green;
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    className.toString().toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: confidenceColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    children: [
                                      Text(
                                        "$confidencePercentage%",
                                        style: TextStyle(
                                          color: confidenceColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      if (count! > 1)
                                        Text(
                                          " ($count)",
                                          style: TextStyle(
                                            color: confidenceColor,
                                            fontSize: 12,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (count! > 1)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  "$count instances detected",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.darkBlue.withOpacity(0.6),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    })
                  else
                    const Text(
                      'No skin conditions detected',
                      style: TextStyle(fontSize: 16),
                    ),
                ],
              ),
            ),

            // AI Expert Analysis
            if (cleanedAnalysis != null && cleanedAnalysis.isNotEmpty) ...[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.darkBlue.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Expert Recommendations',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Use markdown to render the formatted analysis
                    MarkdownBody(
                      data: cleanedAnalysis,
                      styleSheet: MarkdownStyleSheet(
                        p: TextStyle(
                          fontSize: 14,
                          color: AppColors.darkBlue.withOpacity(0.8),
                          height: 1.5,
                        ),
                        h1: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkBlue,
                        ),
                        h2: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkBlue,
                        ),
                        h3: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkBlue,
                        ),
                        listBullet: TextStyle(
                          color: AppColors.blueGray,
                        ),
                        strong: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkBlue,
                        ),
                        em: TextStyle(
                          fontStyle: FontStyle.italic,
                          color: AppColors.darkBlue,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 20),

            // Recommended Products from AI or defaults
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.darkBlue.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Recommended Products',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Display dynamically generated product recommendations
                  ...recommendedProducts.map((product) => Column(
                        children: [
                          _buildProductCard(
                            product['name'],
                            product['description'],
                            product['icon'],
                          ),
                          if (product != recommendedProducts.last)
                            const SizedBox(height: 10),
                        ],
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(String title, String description, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.lightGray.withOpacity(0.3),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.blueGray,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(
                    color: AppColors.darkBlue.withOpacity(0.7),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
