import 'package:flutter/material.dart';

import 'app/bootstrap.dart';
import 'core/di/app_dependencies.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dependencies = await AppDependencies.create();
  runApp(LiftriqBootstrap(dependencies: dependencies));
}
