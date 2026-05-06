// lib/services/storage_service.dart
//
// Handles image upload to Firebase Storage
// Flow: Flutter picks image → uploads to Firebase → gets URL → sends URL to backend
//
// pubspec.yaml:
//   firebase_storage: ^12.1.3
//   image_picker: ^1.1.2
//   image: ^4.1.7  (for compression)

import 'dart:io';
import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'firebase_auth_service.dart';
import 'api_service.dart';

class StorageService {
  static final FirebaseStorage _storage = FirebaseStorage.instance;
  static final ImagePicker _picker = ImagePicker();

  // ── Pick image from camera or gallery ─────────────────────────
  static Future<File?> pickImage({bool fromCamera = true}) async {
    final XFile? xFile = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85, // Compress to reduce upload time
    );
    if (xFile == null) return null;
    return File(xFile.path);
  }

  // ── Upload image and get diagnosis ────────────────────────────
  // This is the MAIN function Prathiksha calls from the scan screen
  // Returns both the Firebase URL (for saving) and the AI diagnosis
  static Future<ScanUploadResult> uploadAndDiagnose({
    required File imageFile,
    String language = 'konkani',
    Function(double progress)? onProgress,
  }) async {
    final uid = FirebaseAuthService.currentUserId;
    if (uid == null) {
      return ScanUploadResult.error('Not logged in');
    }

    String? imageUrl;

    // ── Upload to Firebase Storage ─────────────────────────────
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage.ref('scans/$uid/$fileName');

      final uploadTask = ref.putFile(
        imageFile,
        SettableMetadata(contentType: 'image/jpeg'),
      );

      // Track progress
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        if (onProgress != null) {
          final progress = snapshot.bytesTransferred / snapshot.totalBytes;
          onProgress(progress);
        }
      });

      await uploadTask;
      imageUrl = await ref.getDownloadURL();
    } catch (e) {
      // Storage upload failed — still try diagnosis with local file
      print('Storage upload failed: $e');
    }

    // ── Send to Gemini Vision backend ──────────────────────────
    final diagnosis = await ApiService.diagnoseCrop(
      imageFile: imageFile,
      language: language,
    );

    return ScanUploadResult.success(
      diagnosis: diagnosis,
      imageUrl: imageUrl ?? '',
    );
  }

  // ── Full scan flow: pick → upload → diagnose → save ──────────
  // Single function that does everything
  static Future<ScanUploadResult> fullScanFlow({
    bool fromCamera = true,
    String language = 'konkani',
    Function(String step)? onStep,
    Function(double progress)? onProgress,
  }) async {
    // Step 1: Pick image
    onStep?.call('Selecting image...');
    final image = await pickImage(fromCamera: fromCamera);
    if (image == null) return ScanUploadResult.cancelled();

    // Step 2: Upload + diagnose
    onStep?.call('Analysing with Gemini Vision AI...');
    final result = await uploadAndDiagnose(
      imageFile: image,
      language: language,
      onProgress: onProgress,
    );

    return result;
  }
}

// Result wrapper
class ScanUploadResult {
  final bool success;
  final bool cancelled;
  final String? error;
  final Map<String, dynamic>? diagnosis;
  final String imageUrl;

  ScanUploadResult._({
    required this.success,
    this.cancelled = false,
    this.error,
    this.diagnosis,
    this.imageUrl = '',
  });

  factory ScanUploadResult.success({
    required Map<String, dynamic> diagnosis,
    required String imageUrl,
  }) => ScanUploadResult._(
        success: true,
        diagnosis: diagnosis,
        imageUrl: imageUrl,
      );

  factory ScanUploadResult.error(String message) =>
      ScanUploadResult._(success: false, error: message);

  factory ScanUploadResult.cancelled() =>
      ScanUploadResult._(success: false, cancelled: true);

  // Convenience getters for UI
  String get diseaseName => diagnosis?['disease_name'] ?? 'Unknown';
  String get severity => diagnosis?['severity'] ?? 'UNKNOWN';
  double get confidence => (diagnosis?['confidence'] ?? 0).toDouble();
  bool get isHealthy => diagnosis?['healthy'] == true;
  List<String> get treatmentSteps =>
      List<String>.from(diagnosis?['treatment_steps'] ?? []);
  List<String> get treatmentKonkani =>
      List<String>.from(diagnosis?['treatment_konkani'] ?? []);
  int get urgencyDays => diagnosis?['urgency_days'] ?? 7;
}

// ── Usage in ScanScreen ────────────────────────────────────────────
//
// // When farmer taps "Take Photo":
// setState(() => _isLoading = true);
//
// final result = await StorageService.fullScanFlow(
//   fromCamera: true,
//   language: 'konkani',
//   onStep: (step) => setState(() => _loadingText = step),
//   onProgress: (p) => setState(() => _uploadProgress = p),
// );
//
// setState(() => _isLoading = false);
//
// if (result.success) {
//   // Navigate to results screen
//   Navigator.pushNamed(context, '/scan-result', arguments: result);
// } else if (!result.cancelled) {
//   showSnackBar(result.error ?? 'Scan failed');
// }
