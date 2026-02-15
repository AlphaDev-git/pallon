import 'package:flutter/material.dart';

// Web-only responsive wrapper to keep layouts readable on wide screens.
class WebScaffold extends StatelessWidget {
  const WebScaffold({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final horizontalPadding = width < 600
            ? 16.0
            : width < 1024
                ? 32.0
                : 48.0;

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: 16.0,
              ),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
