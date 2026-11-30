import 'package:flutter/material.dart';

import '../util/job_types.dart';

/// Small mark with the job type ("Magang", "Penuh waktu", ...). Shows nothing
/// for a job without a type (older posts).
class JobTypeChip extends StatelessWidget {
  const JobTypeChip({super.key, required this.job});

  final Map<String, dynamic> job;

  @override
  Widget build(BuildContext context) {
    final label = jobTypeLabel(job['job_type']);
    if (label == null) return const SizedBox.shrink();
    final color = Theme.of(context).colorScheme.primary;
    return Container(
      key: const Key('job-type-chip'),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
