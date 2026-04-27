import 'package:flutter/material.dart';
import '../../domain/entities/progress_info.dart';

class ProgressWidget extends StatelessWidget {
  final ProgressInfo progress;

  const ProgressWidget({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    final percent = progress.percentage;

    return Column(
      children: [
        if (percent != null)
          LinearProgressIndicator(value: percent)
        else
          const LinearProgressIndicator(),

        const SizedBox(height: 8),

        Text(
          percent != null
              ? "${(percent * 100).toStringAsFixed(2)}%"
              : "${progress.received} bytes downloaded",
        ),
      ],
    );
  }
}