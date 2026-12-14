import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'app/customer/customer_app.dart';
import 'app/di/customer_registration.dart';
import 'app/startup/app_variant.dart';
import 'app/startup/launch_firebase_app.dart';
import 'firebase_options_customer.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
    runApp(createCustomerApp());
    return;
  }
  await launchFirebaseApp(
    AppVariant.customer,
    options: () => DefaultFirebaseOptions.currentPlatform,
    buildApp: (auth, firestore) => createCustomerApp(
      services: createLiveCustomerServices(auth: auth, firestore: firestore),
    ),
  );
}
