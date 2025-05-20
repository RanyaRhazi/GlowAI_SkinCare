import 'package:flutter/material.dart';
import '../constants/colors.dart';
import 'analysis_screen.dart';

class AnalysisHistoryScreen extends StatelessWidget {
  const AnalysisHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Sample history data
    final List<Map<String, dynamic>> historyItems = [
      {
        'date': 'April 24',
        'result': 'Blemishes detected',
        'imageUrl': 'https://via.placeholder.com/150',
        'analysisData': {
          'success': true,
          'detections': [
            {
              'class_name': 'acne',
              'confidence': 0.92,
            }
          ],
          'processed_image': 'uploads/processed/historical-image-1.jpg',
          'original_image': 'uploads/historical-image-1.jpg',
          'message': 'Image analyzed and processed successfully'
        }
      },
      {
        'date': 'April 20',
        'result': 'Blemishes detected',
        'imageUrl': 'https://via.placeholder.com/150',
        'analysisData': {
          'success': true,
          'detections': [
            {
              'class_name': 'acne',
              'confidence': 0.85,
            },
            {
              'class_name': 'dryness',
              'confidence': 0.78,
            }
          ],
          'processed_image': 'uploads/processed/historical-image-2.jpg',
          'original_image': 'uploads/historical-image-2.jpg',
          'message': 'Image analyzed and processed successfully'
        }
      },
      {
        'date': 'April 15',
        'result': 'Blemishes detected',
        'imageUrl': 'https://via.placeholder.com/150',
        'analysisData': {
          'success': true,
          'detections': [
            {
              'class_name': 'acne',
              'confidence': 0.75,
            }
          ],
          'processed_image': 'uploads/processed/historical-image-3.jpg',
          'original_image': 'uploads/historical-image-3.jpg',
          'message': 'Image analyzed and processed successfully'
        }
      },
      {
        'date': 'April 8',
        'result': 'Blemishes detected',
        'imageUrl': 'https://via.placeholder.com/150',
        'analysisData': {
          'success': true,
          'detections': [
            {
              'class_name': 'rosacea',
              'confidence': 0.88,
            }
          ],
          'processed_image': 'uploads/processed/historical-image-4.jpg',
          'original_image': 'uploads/historical-image-4.jpg',
          'message': 'Image analyzed and processed successfully'
        }
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFE6F2FF), // Light blue background
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Analysis History',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: historyItems.length,
              itemBuilder: (context, index) {
                final item = historyItems[index];
                return _buildHistoryItem(
                  context,
                  date: item['date'],
                  result: item['result'],
                  imageUrl: item['imageUrl'],
                  analysisData: item['analysisData'],
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: _buildResultDatesButton(),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryItem(
    BuildContext context, {
    required String date,
    required String result,
    required String imageUrl,
    required Map<String, dynamic> analysisData,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: InkWell(
          onTap: () {
            // Navigate to detailed analysis screen with the analysis data
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) =>
                    AnalysisScreen(analysisData: analysisData),
              ),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // User face image
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    imageUrl,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 80,
                        height: 80,
                        color: Colors.grey.shade300,
                        child: Icon(
                          Icons.image_not_supported,
                          color: Colors.grey.shade700,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 16),
                // Date and result
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        date,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        result,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
                // Arrow icon
                Icon(
                  Icons.arrow_forward_ios,
                  color: AppColors.blueGray,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultDatesButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: () {
          // TODO: Implement result dates functionality
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF4A90E2), // Blue button color
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        child: const Text(
          'Result dates',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
