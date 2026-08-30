import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/glass_card.dart';
import '../../models/feedback_model.dart';
import '../../services/data_service.dart';

class AdminFeedbackScreen extends StatelessWidget {
  const AdminFeedbackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Feedback & Ratings', style: AppTextStyles.h1),
        const SizedBox(height: 6),
        Text(
            'Everything submitted through the public Feedback form. Delete test/dummy entries freely.',
            style: AppTextStyles.body),
        const SizedBox(height: 20),
        StreamBuilder<List<SessionFeedback>>(
          stream: DataService.feedbackStream(),
          builder: (context, snapshot) {
            final items = snapshot.data ?? [];
            if (!snapshot.hasData)
              return const Center(child: CircularProgressIndicator());
            if (items.isEmpty)
              return Text('No feedback submitted yet.',
                  style: AppTextStyles.body);
            return Column(
              children: items
                  .map((f) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: GlassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(f.eventName,
                                        style: AppTextStyles.bodyStrong),
                                  ),
                                  Row(
                                    children: [
                                      const Icon(Icons.star,
                                          color: AppColors.amber, size: 16),
                                      const SizedBox(width: 4),
                                      Text(f.average.toStringAsFixed(1),
                                          style: AppTextStyles.bodyStrong),
                                    ],
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline,
                                        color: AppColors.red),
                                    onPressed: () =>
                                        DataService.deleteFeedback(f.id),
                                  ),
                                ],
                              ),
                              if (f.enjoyed.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text('"${f.enjoyed}"',
                                    style: AppTextStyles.body),
                              ],
                              const SizedBox(height: 6),
                              Text(
                                  f.anonymous
                                      ? 'Anonymous'
                                      : (f.name.isEmpty
                                          ? 'No name given'
                                          : f.name),
                                  style: AppTextStyles.caption),
                            ],
                          ),
                        ),
                      ))
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}
