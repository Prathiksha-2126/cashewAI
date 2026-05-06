// lib/screens/scan_crop_screen.dart
// Replaces existing file — wired to POST /diagnose backend endpoint

import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';

class ScanCropScreen extends StatefulWidget {
  const ScanCropScreen({super.key});

  @override
  State<ScanCropScreen> createState() => _ScanCropScreenState();
}

class _ScanCropScreenState extends State<ScanCropScreen> {
  XFile? _picked;
  Uint8List? _pickedBytes;
  bool _loading = false;
  String _loadingText = '';
  DiagnosisResult? _result;
  String _language = 'konkani';

  final _picker = ImagePicker();

  Future<void> _pickImage(bool fromCamera) async {
    final xfile = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    if (xfile == null) return;
    Uint8List? bytes;
    if (kIsWeb) {
      bytes = await xfile.readAsBytes();
    }
    setState(() {
      _picked = xfile;
      _pickedBytes = bytes;
      _result = null;
    });
    await _runDiagnosis();
  }

  Future<void> _runDiagnosis() async {
    if (_picked == null) return;
    setState(() {
      _loading = true;
      _loadingText = 'Analysing with Gemini Vision AI...';
    });
    final result = await ApiService.diagnoseCrop(
      imageFile: kIsWeb ? null : File(_picked!.path),
      imageBytes: kIsWeb ? _pickedBytes : null,
      fileName: _picked!.name,
      language: _language,
    );
    setState(() {
      _result = result;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9F0),
      appBar: AppBar(
        title: const Text('Identify Crop Health'),
        backgroundColor: const Color(0xFF1B3A2D),
        foregroundColor: Colors.white,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: DropdownButton<String>(
              value: _language,
              dropdownColor: const Color(0xFF1B3A2D),
              style: const TextStyle(color: Colors.white, fontSize: 13),
              underline: const SizedBox(),
              icon: const Icon(Icons.language, color: Colors.white, size: 18),
              items: const [
                DropdownMenuItem(value: 'konkani', child: Text('Konkani')),
                DropdownMenuItem(value: 'hindi',   child: Text('Hindi')),
                DropdownMenuItem(value: 'english', child: Text('English')),
              ],
              onChanged: (v) => setState(() => _language = v!),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            // ── Image preview / upload area ──────────────────
            GestureDetector(
              onTap: () => _showSourceDialog(),
              child: Container(
                height: 220,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF2C5F2D).withOpacity(0.3),
                    width: 1.5,
                    style: BorderStyle.solid,
                  ),
                ),
                child: _picked == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.eco, size: 52,
                              color: const Color(0xFF2C5F2D).withOpacity(0.4)),
                          const SizedBox(height: 10),
                          const Text('Drag & Drop Image',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w600,
                                  color: Color(0xFF1B3A2D))),
                          const SizedBox(height: 4),
                          Text('JPG or PNG supported',
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey[500])),
                        ],
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: kIsWeb
                            ? Image.network(
                                _picked!.path,
                                fit: BoxFit.cover,
                                width: double.infinity,
                              )
                            : Image.file(
                                File(_picked!.path),
                                fit: BoxFit.cover,
                                width: double.infinity,
                              ),
                      ),
              ),
            ),

            const SizedBox(height: 16),

            // ── Buttons ──────────────────────────────────────
            ElevatedButton.icon(
              onPressed: _loading ? null : () => _pickImage(true),
              icon: const Icon(Icons.camera_alt),
              label: const Text('Take Photo'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B3A2D),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _loading ? null : () => _pickImage(false),
              icon: const Icon(Icons.upload),
              label: const Text('Upload from Gallery'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF1B3A2D),
                side: const BorderSide(color: Color(0xFF1B3A2D)),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),

            const SizedBox(height: 12),

            // ── Tip card ─────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lightbulb, color: Color(0xFFE8A838), size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Point camera at leaf, trunk, or nut. Ensure area is well-lit.',
                      style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                    ),
                  ),
                ],
              ),
            ),

            // ── Loading ───────────────────────────────────────
            if (_loading) ...[
              const SizedBox(height: 24),
              const Center(child: CircularProgressIndicator(
                  color: Color(0xFF2C5F2D))),
              const SizedBox(height: 8),
              Center(child: Text(_loadingText,
                  style: TextStyle(color: Colors.grey[600], fontSize: 13))),
            ],

            // ── Result card ───────────────────────────────────
            if (_result != null && !_loading) ...[
              const SizedBox(height: 24),
              _ResultCard(result: _result!),
            ],
          ],
        ),
      ),
    );
  }

  void _showSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Color(0xFF1B3A2D)),
              title: const Text('Take Photo'),
              onTap: () { Navigator.pop(context); _pickImage(true); },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Color(0xFF1B3A2D)),
              title: const Text('Upload from Gallery'),
              onTap: () { Navigator.pop(context); _pickImage(false); },
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final DiagnosisResult result;
  const _ResultCard({required this.result});

  Color get _severityColor {
    switch (result.severity) {
      case 'HIGH':   return const Color(0xFFC0392B);
      case 'MEDIUM': return const Color(0xFFE8A838);
      default:       return const Color(0xFF2C5F2D);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _severityColor.withOpacity(0.3)),
        boxShadow: [BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Header
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(result.diseaseName,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold,
                            color: Color(0xFF1B3A2D))),
                    const SizedBox(height: 4),
                    Text('SEVERITY: ${result.severity}',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600,
                            color: _severityColor, letterSpacing: 1)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Vertex AI: ${result.confidence.toStringAsFixed(1)}%',
                  style: const TextStyle(
                      fontSize: 11, fontWeight: FontWeight.w600,
                      color: Color(0xFF2C5F2D)),
                ),
              ),
            ],
          ),

          // Severity bar
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: result.confidence / 100,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation(_severityColor),
              minHeight: 6,
            ),
          ),

          if (result.symptomsObserved.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(result.symptomsObserved,
                style: TextStyle(fontSize: 13, color: Colors.grey[600])),
          ],

          // Treatment steps (Konkani)
          if (result.treatmentKonkani.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF1B3A2D),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(Icons.healing, color: Color(0xFF97BC62), size: 16),
                    const SizedBox(width: 6),
                    const Text('पिडा निवारण उपाय (Treatment)',
                        style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold,
                            fontSize: 14)),
                  ]),
                  const SizedBox(height: 10),
                  ...result.treatmentKonkani.asMap().entries.map((e) =>
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 22, height: 22,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0xFF97BC62).withOpacity(0.3),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text('${e.key + 1}',
                                style: const TextStyle(
                                    color: Color(0xFF97BC62),
                                    fontSize: 11, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(e.value,
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 13,
                                    height: 1.4)),
                          ),
                        ],
                      ),
                    )),
                ],
              ),
            ),
          ],

          // English steps
          if (result.treatmentSteps.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...result.treatmentSteps.asMap().entries.map((e) =>
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${e.key + 1}. ',
                        style: TextStyle(
                            color: _severityColor,
                            fontWeight: FontWeight.bold)),
                    Expanded(child: Text(e.value,
                        style: const TextStyle(fontSize: 13, height: 1.4))),
                  ],
                ),
              )),
          ],

          // Ask follow up
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => Navigator.pushNamed(context, '/ai-saathi'),
            icon: const Icon(Icons.chat, size: 16),
            label: const Text('Ask Follow-up Question'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF1B3A2D),
              side: const BorderSide(color: Color(0xFF1B3A2D)),
              minimumSize: const Size(double.infinity, 44),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          ),

          if (result.isOffline)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('⚠ Offline — showing cached result',
                  style: TextStyle(fontSize: 11, color: Colors.orange[600])),
            ),
        ],
      ),
    );
  }
}
