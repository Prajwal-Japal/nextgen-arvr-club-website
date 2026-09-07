import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/glass_card.dart';
import '../../models/feedback_model.dart';
import '../../services/data_service.dart';

class AdminFeedbackScreen extends StatefulWidget {
  const AdminFeedbackScreen({super.key});

  @override
  State<AdminFeedbackScreen> createState() => _AdminFeedbackScreenState();
}

class _AdminFeedbackScreenState extends State<AdminFeedbackScreen> {
  late Future<List<SessionFeedback>> _future;

  @override
  void initState() {
    super.initState();
    _future = DataService.getFeedback();
  }

  void _reload() => setState(() => _future = DataService.getFeedback());

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
                child: Text('Feedback & Ratings', style: AppTextStyles.h1)),
            IconButton(
              tooltip: 'Refresh',
              onPressed: _reload,
              icon: const Icon(Icons.refresh, color: AppColors.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
            'Everything submitted through the public Feedback form. Delete test/dummy entries freely.',
            style: AppTextStyles.body),
        const SizedBox(height: 20),
        FutureBuilder<List<SessionFeedback>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Text('Could not load feedback:\n${snapshot.error}',
                  style: AppTextStyles.body.copyWith(color: AppColors.red));
            }
            if (!snapshot.hasData)
              return const Center(child: CircularProgressIndicator());
            final items = snapshot.data!;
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
                                    onPressed: () async {
                                      await DataService.deleteFeedback(f.id);
                                      _reload();
                                    },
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
