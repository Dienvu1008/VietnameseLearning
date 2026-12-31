import 'package:flutter/material.dart';

import 'app/bootstrap.dart';
import 'app/launcher.dart';
import 'app/licenses.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  registerExtraLicenses();
  runApp(const AppLauncher(bootstrap: bootstrap));
}
