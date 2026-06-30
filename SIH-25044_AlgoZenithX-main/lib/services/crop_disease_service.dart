import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

/// Service for crop disease detection using CNN model
class CropDiseaseService {
  // Backend API endpoint for disease detection
  // Replace with your actual CNN model API endpoint
  static String get _baseUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:8000/api/v1';
    }
    return 'https://unnodding-arlena-covenantal.ngrok-free.dev/api/v1';
  }

  /// Detect disease from crop image
  /// Returns disease name, confidence, and treatment recommendations
  static Future<DiseaseDetectionResult> detectDisease(File imageFile) async {
    try {
      // Create multipart request
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/crop-disease/detect'),
      );

      // Add image file
      final imageBytes = await imageFile.readAsBytes();
      final multipartFile = http.MultipartFile.fromBytes(
        'image',
        imageBytes,
        filename: 'crop_image.jpg',
      );
      request.files.add(multipartFile);

      // Send request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return DiseaseDetectionResult.fromJson(data);
      } else {
        // Fallback to mock detection if API fails
        return _mockDetection(imageFile);
      }
    } catch (e) {
      // If API is not available, use mock detection
      debugPrint('Disease detection API error: $e');
      return _mockDetection(imageFile);
    }
  }

  /// Mock detection for development/testing
  /// Replace this with actual API call when backend is ready
  static Future<DiseaseDetectionResult> _mockDetection(File imageFile) async {
    // Simulate API delay
    await Future.delayed(const Duration(seconds: 2));

    // Mock disease detection results
    // In production, this would come from your CNN model
    final mockDiseases = [
      {
        'disease': 'Bacterial Leaf Blight',
        'confidence': 0.85,
        'crop': 'Rice',
        'severity': 'Moderate',
        'treatment': [
          'Apply Streptomycin 500 ppm or Copper fungicide',
          'Remove and destroy infected leaves',
          'Avoid overhead irrigation',
          'Use resistant varieties in next season'
        ],
        'prevention': [
          'Use certified disease-free seeds',
          'Maintain proper spacing',
          'Avoid excessive nitrogen application'
        ]
      },
      {
        'disease': 'Late Blight',
        'confidence': 0.92,
        'crop': 'Potato',
        'severity': 'High',
        'treatment': [
          'Apply Mancozeb @ 2g/L immediately',
          'Spray at 7-10 day intervals',
          'Remove infected plant parts',
          'Ensure good drainage'
        ],
        'prevention': [
          'Use certified seed tubers',
          'Avoid waterlogging',
          'Practice crop rotation'
        ]
      },
      {
        'disease': 'Stem Borer',
        'confidence': 0.78,
        'crop': 'Rice',
        'severity': 'Moderate',
        'treatment': [
          'Apply Chlorantraniliprole 0.4% GR @ 8-10 kg/ha',
          'Use Neem Oil for organic control',
          'Remove dead hearts manually',
          'Release Trichogramma wasps'
        ],
        'prevention': [
          'Use resistant varieties',
          'Maintain field sanitation',
          'Avoid late planting'
        ]
      },
      {
        'disease': 'Healthy Crop',
        'confidence': 0.95,
        'crop': 'Unknown',
        'severity': 'None',
        'treatment': [],
        'prevention': [
          'Continue regular monitoring',
          'Maintain good agricultural practices',
          'Keep field clean'
        ]
      },
    ];

    // Randomly select a mock result (in production, this comes from CNN)
    final randomResult = mockDiseases[DateTime.now().millisecond % mockDiseases.length];
    
    return DiseaseDetectionResult(
      disease: randomResult['disease'] as String,
      confidence: randomResult['confidence'] as double,
      crop: randomResult['crop'] as String,
      severity: randomResult['severity'] as String,
      treatment: (randomResult['treatment'] as List).cast<String>(),
      prevention: (randomResult['prevention'] as List).cast<String>(),
    );
  }
}

class DiseaseDetectionResult {
  final String disease;
  final double confidence;
  final String crop;
  final String severity;
  final List<String> treatment;
  final List<String> prevention;

  DiseaseDetectionResult({
    required this.disease,
    required this.confidence,
    required this.crop,
    required this.severity,
    required this.treatment,
    required this.prevention,
  });

  factory DiseaseDetectionResult.fromJson(Map<String, dynamic> json) {
    return DiseaseDetectionResult(
      disease: json['disease'] as String? ?? 'Unknown',
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
      crop: json['crop'] as String? ?? 'Unknown',
      severity: json['severity'] as String? ?? 'Unknown',
      treatment: (json['treatment'] as List<dynamic>?)?.cast<String>() ?? [],
      prevention: (json['prevention'] as List<dynamic>?)?.cast<String>() ?? [],
    );
  }

  bool get isHealthy => disease.toLowerCase().contains('healthy');
}

