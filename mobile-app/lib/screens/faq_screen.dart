import 'package:flutter/material.dart';
import '../constants/colors.dart';

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFE6F2FF), // Light blue background
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'FAQ',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
        iconTheme: IconThemeData(color: AppColors.darkBlue),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            _buildFaqItem(
              'How does the skin analysis work?',
              'Our AI analyzes your photo using deep learning to detect skin issues like blemishes, dryness, and redness.',
            ),
            SizedBox(height: 16),
            _buildFaqItem(
              'Is my data and photo safe?',
              'Absolutely. All data is encrypted and never shared without consent.',
            ),
            SizedBox(height: 16),
            _buildFaqItem(
              'How often should I scan my face?',
              'For best results, we suggest scanning once every 3–4 days.',
            ),
            SizedBox(height: 16),
            _buildFaqItem(
              'Can I use GlowAI if I have sensitive skin?',
              'Yes! GlowAI tailors recommendations to your skin type, including sensitive skin.',
            ),
            SizedBox(height: 24),
            _buildContactSupportButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildFaqItem(String question, String answer) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Question mark icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  Icons.question_mark,
                  color: Colors.blue.shade700,
                  size: 24,
                ),
              ),
            ),
            SizedBox(width: 16),
            // Question and answer text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    question,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    answer,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactSupportButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: () {
          // TODO: Implement contact support functionality
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Color(0xFF4A90E2), // Blue button color
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        child: Text(
          'Contact Support',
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
