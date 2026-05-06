import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';

class DetectionScreen extends StatefulWidget {
  @override
  _DetectionScreenState createState() => _DetectionScreenState();
}

class _DetectionScreenState extends State<DetectionScreen> {
  File? _image;
  bool _isLoading = false;
  Map<String, dynamic>? _result;
  final ApiService _apiService = ApiService();
  final ImagePicker _picker = ImagePicker();
  String _currentLanguage = 'EN'; // EN or MR

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        _result = null;
      });
      _predictDisease();
    }
  }

  Future<void> _predictDisease() async {
    if (_image == null) return;
    setState(() => _isLoading = true);
    try {
      final result = await _apiService.predictDisease(_image!);
      setState(() {
        _result = result;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }
  }

  void _speak() {
    if (_result == null) return;
    String text = _currentLanguage == 'EN' 
        ? _result!['explanation_en'] 
        : _result!['explanation_mr'];
    String langCode = _currentLanguage == 'EN' ? 'en-US' : 'hi-IN'; // Fallback to Hindi if Marathi not supported
    _apiService.speak(text, langCode);
  }

  Color _getSeverityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'high': return Colors.red;
      case 'medium': return Colors.orange;
      case 'low': return Colors.green;
      default: return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('CashewAI Disease Detector'),
        backgroundColor: Colors.green[800],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image Display
            Container(
              height: 250,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: _image == null
                  ? Icon(Icons.image, size: 80, color: Colors.grey[400])
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(_image!, fit: BoxFit.cover),
                    ),
            ),
            SizedBox(height: 20),
            
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _pickImage(ImageSource.camera),
                    icon: Icon(Icons.camera_alt),
                    label: Text('Camera'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _pickImage(ImageSource.gallery),
                    icon: Icon(Icons.photo_library),
                    label: Text('Gallery'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  ),
                ),
              ],
            ),
            
            if (_isLoading)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: CircularProgressIndicator()),
              ),

            if (_result != null && !_isLoading) ...[
              SizedBox(height: 20),
              Card(
                elevation: 4,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        _result!['disease'],
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Chip(
                            label: Text('Confidence: ${(_result!['confidence'] * 100).toInt()}%'),
                            backgroundColor: Colors.blue[100],
                          ),
                          SizedBox(width: 10),
                          Chip(
                            label: Text('Severity: ${_result!['severity'].toUpperCase()}'),
                            backgroundColor: _getSeverityColor(_result!['severity']).withOpacity(0.2),
                          ),
                        ],
                      ),
                      Divider(height: 30),
                      
                      // Language Toggle and Speak Button
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          ToggleButtons(
                            borderRadius: BorderRadius.circular(8),
                            isSelected: [_currentLanguage == 'EN', _currentLanguage == 'MR'],
                            onPressed: (index) {
                              setState(() {
                                _currentLanguage = index == 0 ? 'EN' : 'MR';
                              });
                            },
                            children: [
                              Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('English')),
                              Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('मराठी')),
                            ],
                          ),
                          IconButton(
                            onPressed: _speak,
                            icon: Icon(Icons.volume_up, size: 32, color: Colors.green),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),
                      Text(
                        _currentLanguage == 'EN' 
                          ? _result!['explanation_en'] 
                          : _result!['explanation_mr'],
                        style: TextStyle(fontSize: 16, height: 1.5),
                      ),
                    ],
                  ),
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
