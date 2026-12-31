import 'package:flutter/material.dart';

enum WindowClass { compact, medium, expanded }

WindowClass windowClassOf(double width) {
  if (width < 600) return WindowClass.compact;
  if (width < 1000) return WindowClass.medium;
  return WindowClass.expanded;
}

/// Centers content and caps its width so layouts stay readable on tablets and
/// desktop windows, and adds side padding that grows with the window.
class ContentFrame extends StatelessWidget {
  const ContentFrame({super.key, required this.child, this.maxWidth = 960});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cls = windowClassOf(constraints.maxWidth);
        final pad = switch (cls) {
          WindowClass.compact => 16.0,
          WindowClass.medium => 28.0,
          WindowClass.expanded => 40.0,
        };
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: pad),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
