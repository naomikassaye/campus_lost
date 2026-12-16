import 'package:flutter/material.dart';

import 'package:campus_lost/core/widgets/loading_view.dart';

/// Shown while a stored session is being restored at start-up.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: LoadingView());
  }
}
