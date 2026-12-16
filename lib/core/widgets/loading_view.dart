import 'package:flutter/material.dart';

/// Shown while an asynchronous screen waits for data.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        label: 'Loading',
        liveRegion: true,
        child: const CircularProgressIndicator(),
      ),
    );
  }
}
