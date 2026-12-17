import 'package:flutter/material.dart';

/// Shared empty / error / placeholder message for the four tree spaces.
class TreeEmptyMessage extends StatelessWidget {
  const TreeEmptyMessage({super.key, required this.message, this.action});

  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final content = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (action case final button?) ...[
              const SizedBox(height: 16),
              button,
            ],
          ],
        );
        if (constraints.maxHeight > 480) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Spacer(),
                content,
                const SizedBox(height: 48),
              ],
            ),
          );
        }
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: content,
          ),
        );
      },
    );
  }
}
