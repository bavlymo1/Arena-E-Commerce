import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';

import '../di/shared_registration.dart';
import 'app_variant.dart';
import 'arena_pass_app.dart';

Future<void> launchFirebaseApp(
  AppVariant variant, {
  required FirebaseOptions Function() options,
  required Widget Function(FirebaseAuth, FirebaseFirestore) buildApp,
}) async {
  Future<String> launch() async {
    try {
      final app = Firebase.apps.isEmpty
          ? await Firebase.initializeApp(options: options())
          : Firebase.app();
      final auth = FirebaseAuth.instanceFor(app: app);
      final firestore = FirebaseFirestore.instanceFor(app: app);
      runApp(buildApp(auth, firestore));
      return '';
    } catch (_) {
      return 'ArenaPass ${variant.label} could not initialize cloud services. '
          'Check your connection and retry.';
    }
  }

  final error = await launch();
  if (error.isEmpty) return;
  runApp(
    ArenaPassApp(
      startupTitle: 'Startup failed',
      services: createStartupErrorServices(
        variant,
        initialError: error,
        retryLaunch: launch,
      ),
    ),
  );
}
