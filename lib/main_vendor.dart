import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'app/di/vendor_registration.dart';
import 'app/startup/app_variant.dart';
import 'app/startup/launch_firebase_app.dart';
import 'app/vendor/vendor_app.dart';
import 'app/vendor/vendor_enrolled_app.dart';
import 'firebase_options_vendor.dart';

/// D01 startup gate: remains false until doctor approves anonymous identity +
/// admin allowlist enrollment and live deployment is authorized.
///
/// Removal path once live prerequisites are verified:
/// 1. Set `kVendorD01Approved` default to `true` (or remove the gate branch).
/// 2. Remove `lib/app/startup/` + `createVendorServices()` only when no startup
///    gate or fallback uses `ArenaPassApp`, keeping a minimal retryable startup
///    error widget for `Firebase.initializeApp` failures.
const bool kVendorD01Approved = bool.fromEnvironment(
  'VENDOR_D01_APPROVED',
  defaultValue: false,
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kVendorD01Approved ||
      kIsWeb ||
      defaultTargetPlatform != TargetPlatform.android) {
    runApp(createVendorApp());
    return;
  }
  await launchFirebaseApp(
    AppVariant.vendor,
    options: () => DefaultFirebaseOptions.currentPlatform,
    buildApp: (auth, firestore) => VendorEnrolledApp(
      services: createLiveVendorServices(auth: auth, firestore: firestore),
    ),
  );
}
