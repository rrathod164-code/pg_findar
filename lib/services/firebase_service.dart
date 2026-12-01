import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class FirebaseService {
  FirebaseService._();

  /// Initializes the Firebase connection.
  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp();
      debugPrint('Firebase successfully initialized.');
    } catch (e, stackTrace) {
      debugPrint('Failed to initialize Firebase: $e\n$stackTrace');
      rethrow;
    }
  }

  /// Whether Firebase has been initialized
  static bool get isInitialized => Firebase.apps.isNotEmpty;

  /// Firebase Authentication instance
  static FirebaseAuth get auth => FirebaseAuth.instance;

  /// Cloud Firestore instance
  static FirebaseFirestore get firestore => FirebaseFirestore.instance;
}
