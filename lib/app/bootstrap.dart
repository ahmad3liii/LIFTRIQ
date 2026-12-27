import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/di/app_dependencies.dart';
import 'app.dart';
import 'localization/locale_cubit.dart';

class LiftriqBootstrap extends StatefulWidget {
  const LiftriqBootstrap({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  State<LiftriqBootstrap> createState() => _LiftriqBootstrapState();
}

class _LiftriqBootstrapState extends State<LiftriqBootstrap> {
  @override
  Widget build(BuildContext context) => widget.dependencies.provide(
    BlocProvider(create: (_) => LocaleCubit(), child: const LiftriqApp()),
  );

  @override
  void didUpdateWidget(covariant LiftriqBootstrap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.dependencies, widget.dependencies)) {
      _closeDependencies(oldWidget.dependencies);
    }
  }

  @override
  void dispose() {
    _closeDependencies(widget.dependencies);
    super.dispose();
  }
}

void _closeDependencies(AppDependencies dependencies) {
  unawaited(
    dependencies.close().onError((Object error, StackTrace stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          context: ErrorDescription('while disposing Liftriq dependencies'),
        ),
      );
    }),
  );
}
