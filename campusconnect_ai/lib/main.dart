import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'firebase_options.dart';
import 'services/google_auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    if (!kIsWeb) {
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );
    }
    await googleAuthService.initialize(
      serverClientId:
          '547807580190-oqqhjoh3gmg3406to9rqe5vkmn0g971u.apps.googleusercontent.com',
    );
  } catch (e) {
    debugPrint('Firebase/Google initialization: $e');
  }
  runApp(
    const ProviderScope(
      child: CampusConnectApp(),
    ),
  );
}
