// lib/services/firestore_service.dart
//
// All Firestore database operations for CashewAI
//
// pubspec.yaml:
//   cloud_firestore: ^5.2.1

import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_auth_service.dart';

class FirestoreService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── Collection references ─────────────────────────────────────
  static CollectionReference get _farmers => _db.collection('farmers');
  static CollectionReference get _scans => _db.collection('scans');
  static CollectionReference get _pestAlerts => _db.collection('pest_alerts');
  static CollectionReference get _forum => _db.collection('forum_posts');

  // ─────────────────────────────────────────────────────────────
  // FARMER PROFILE
  // ─────────────────────────────────────────────────────────────

  /// Create or update farmer profile after first login
  static Future<void> saveProfile(FarmerProfile profile) async {
    final uid = FirebaseAuthService.currentUserId;
    if (uid == null) return;
    await _farmers.doc(uid).set(profile.toMap(), SetOptions(merge: true));
  }

  /// Get farmer profile
  static Future<FarmerProfile?> getProfile() async {
    final uid = FirebaseAuthService.currentUserId;
    if (uid == null) return null;
    final doc = await _farmers.doc(uid).get();
    if (!doc.exists) return null;
    return FarmerProfile.fromMap(doc.data() as Map<String, dynamic>);
  }

  /// Stream profile (live updates)
  static Stream<FarmerProfile?> profileStream() {
    final uid = FirebaseAuthService.currentUserId;
    if (uid == null) return Stream.value(null);
    return _farmers.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return FarmerProfile.fromMap(doc.data() as Map<String, dynamic>);
    });
  }

  // ─────────────────────────────────────────────────────────────
  // SCAN HISTORY
  // ─────────────────────────────────────────────────────────────

  /// Save a disease detection result
  static Future<String> saveScan(ScanResult scan) async {
    final uid = FirebaseAuthService.currentUserId;
    if (uid == null) throw Exception('Not logged in');
    final doc = await _scans.add({
      ...scan.toMap(),
      'userId': uid,
      'timestamp': FieldValue.serverTimestamp(),
    });
    // Update farmer's scan count
    await _farmers.doc(uid).update({
      'totalScans': FieldValue.increment(1),
      'lastScanAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  /// Get farmer's scan history (last 20)
  static Future<List<ScanResult>> getScanHistory() async {
    final uid = FirebaseAuthService.currentUserId;
    if (uid == null) return [];
    final query = await _scans
        .where('userId', isEqualTo: uid)
        .orderBy('timestamp', descending: true)
        .limit(20)
        .get();
    return query.docs
        .map((d) => ScanResult.fromMap(d.data() as Map<String, dynamic>, d.id))
        .toList();
  }

  // ─────────────────────────────────────────────────────────────
  // PEST ALERTS
  // ─────────────────────────────────────────────────────────────

  /// Get latest pest alerts for a region
  static Future<List<PestAlertData>> getPestAlerts(String region) async {
    final query = await _pestAlerts
        .where('region', isEqualTo: region)
        .orderBy('timestamp', descending: true)
        .limit(5)
        .get();
    return query.docs
        .map((d) => PestAlertData.fromMap(d.data() as Map<String, dynamic>))
        .toList();
  }

  // ─────────────────────────────────────────────────────────────
  // FORUM
  // ─────────────────────────────────────────────────────────────

  /// Get forum posts (paginated)
  static Stream<List<ForumPost>> forumStream({int limit = 20}) {
    return _forum
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((s) => s.docs
            .map((d) => ForumPost.fromMap(d.data() as Map<String, dynamic>, d.id))
            .toList());
  }

  /// Post to forum
  static Future<void> addForumPost(String content, String category) async {
    final uid = FirebaseAuthService.currentUserId;
    if (uid == null) return;
    final profile = await getProfile();
    await _forum.add({
      'content': content,
      'category': category,
      'authorId': uid,
      'authorName': profile?.name ?? 'Farmer',
      'authorRegion': profile?.region ?? 'Goa',
      'timestamp': FieldValue.serverTimestamp(),
      'likes': 0,
      'comments': 0,
    });
  }
}

// ─────────────────────────────────────────────────────────────────
// DATA MODELS
// ─────────────────────────────────────────────────────────────────

class FarmerProfile {
  final String name;
  final String phone;
  final String region;      // Goa taluka
  final int totalTrees;
  final int totalScans;
  final String language;    // 'konkani', 'hindi', 'english'
  final int aiHealthScore;

  FarmerProfile({
    required this.name,
    required this.phone,
    required this.region,
    this.totalTrees = 0,
    this.totalScans = 0,
    this.language = 'konkani',
    this.aiHealthScore = 0,
  });

  Map<String, dynamic> toMap() => {
        'name': name,
        'phone': phone,
        'region': region,
        'totalTrees': totalTrees,
        'totalScans': totalScans,
        'language': language,
        'aiHealthScore': aiHealthScore,
        'updatedAt': FieldValue.serverTimestamp(),
      };

  factory FarmerProfile.fromMap(Map<String, dynamic> map) => FarmerProfile(
        name: map['name'] ?? '',
        phone: map['phone'] ?? '',
        region: map['region'] ?? 'Ponda',
        totalTrees: map['totalTrees'] ?? 0,
        totalScans: map['totalScans'] ?? 0,
        language: map['language'] ?? 'konkani',
        aiHealthScore: map['aiHealthScore'] ?? 0,
      );
}

class ScanResult {
  final String id;
  final String diseaseName;
  final String severity;
  final double confidence;
  final String imageUrl;
  final List<String> treatmentSteps;
  final DateTime? timestamp;

  ScanResult({
    this.id = '',
    required this.diseaseName,
    required this.severity,
    required this.confidence,
    required this.imageUrl,
    required this.treatmentSteps,
    this.timestamp,
  });

  Map<String, dynamic> toMap() => {
        'diseaseName': diseaseName,
        'severity': severity,
        'confidence': confidence,
        'imageUrl': imageUrl,
        'treatmentSteps': treatmentSteps,
      };

  factory ScanResult.fromMap(Map<String, dynamic> map, String id) => ScanResult(
        id: id,
        diseaseName: map['diseaseName'] ?? '',
        severity: map['severity'] ?? 'UNKNOWN',
        confidence: (map['confidence'] ?? 0).toDouble(),
        imageUrl: map['imageUrl'] ?? '',
        treatmentSteps: List<String>.from(map['treatmentSteps'] ?? []),
        timestamp: (map['timestamp'] as Timestamp?)?.toDate(),
      );
}

class PestAlertData {
  final String region;
  final String overallRisk;
  final String alertMessage;
  final DateTime? timestamp;

  PestAlertData({
    required this.region,
    required this.overallRisk,
    required this.alertMessage,
    this.timestamp,
  });

  factory PestAlertData.fromMap(Map<String, dynamic> map) => PestAlertData(
        region: map['region'] ?? '',
        overallRisk: map['overall_risk'] ?? 'SAFE',
        alertMessage: map['alert_message'] ?? '',
        timestamp: (map['timestamp'] as Timestamp?)?.toDate(),
      );
}

class ForumPost {
  final String id;
  final String content;
  final String category;
  final String authorName;
  final String authorRegion;
  final int likes;
  final int comments;
  final DateTime? timestamp;

  ForumPost({
    required this.id,
    required this.content,
    required this.category,
    required this.authorName,
    required this.authorRegion,
    this.likes = 0,
    this.comments = 0,
    this.timestamp,
  });

  factory ForumPost.fromMap(Map<String, dynamic> map, String id) => ForumPost(
        id: id,
        content: map['content'] ?? '',
        category: map['category'] ?? 'General',
        authorName: map['authorName'] ?? 'Farmer',
        authorRegion: map['authorRegion'] ?? 'Goa',
        likes: map['likes'] ?? 0,
        comments: map['comments'] ?? 0,
        timestamp: (map['timestamp'] as Timestamp?)?.toDate(),
      );
}
