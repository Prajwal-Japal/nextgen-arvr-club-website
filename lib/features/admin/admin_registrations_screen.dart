import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../models/form_field_def_model.dart';
import '../../models/registration_model.dart';
import '../../services/data_service.dart';
import '../../services/excel_export_service.dart';

class AdminRegistrationsScreen extends StatefulWidget {
  final String eventId;
  final String formType; // 'registration' | 'volunteering'

  const AdminRegistrationsScreen(
      {super.key, required this.eventId, required this.formType});

  @override
  State<AdminRegistrationsScreen> createState() =>
      _AdminRegistrationsScreenState();
}

class _RegData {
  final List<Registration> registrations;
  final List<FormFieldDef> fields;
  _RegData(this.registrations, this.fields);
}

class _AdminRegistrationsScreenState extends State<AdminRegistrationsScreen> {
  late Future<_RegData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_RegData> _load() async {
    final results = await Future.wait([
      DataService.getRegistrations(widget.eventId, widget.formType),
      DataService.getFormFields(widget.eventId, widget.formType),
    ]);
    return _RegData(
        results[0] as List<Registration>, results[1] as List<FormFieldDef>);
  }

  void _reload() => setState(() => _future = _load());

  @override
  Widget build(BuildContext context) {
    final label =
        widget.formType == 'volunteering' ? 'Volunteers' : 'Registrations';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              icon:
                  const Icon(Icons.arrow_back, color: AppColors.textSecondary),
              onPressed: () => context.go('/admin/events'),
            ),
            Expanded(child: Text(label, style: AppTextStyles.h1)),
            IconButton(
              tooltip: 'Refresh',
              onPressed: _reload,
              icon: const Icon(Icons.refresh, color: AppColors.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text('Everyone who submitted this form for this event.',
            style: AppTextStyles.body),
        const SizedBox(height: 20),
        FutureBuilder<_RegData>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Text('Could not load submissions:\n${snapshot.error}',
                  style: AppTextStyles.body.copyWith(color: AppColors.red));
            }
            if (!snapshot.hasData) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final registrations = snapshot.data!.registrations;
            final fields = snapshot.data!.fields;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('${registrations.length} submissions',
                        style: AppTextStyles.bodyStrong),
                    const Spacer(),
                    GradientButton(
                      label: 'Download as Excel',
                      icon: Icons.download,
                      onPressed: registrations.isEmpty
                          ? null
                          : () => ExcelExportService.exportRegistrations(
                                fileName:
                                    '${widget.formType}_${widget.eventId}.xlsx',
                                registrations: registrations,
                                customFields: fields,
                              ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (registrations.isEmpty)
                  Text('No submissions yet.', style: AppTextStyles.body)
                else
                  GlassCard(
                    padding: const EdgeInsets.all(12),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor:
                            WidgetStateProperty.all(AppColors.surfaceAlt),
                        columns: [
                          const DataColumn(label: Text('Name')),
                          const DataColumn(label: Text('Email')),
                          const DataColumn(label: Text('Roll No.')),
                          const DataColumn(label: Text('Submitted')),
                          ...fields
                              .map((f) => DataColumn(label: Text(f.label))),
                          const DataColumn(label: Text('')),
                        ],
                        rows: registrations
                            .map((r) => DataRow(cells: [
                                  DataCell(Text(r.fullName)),
                                  DataCell(Text(r.email)),
                                  DataCell(Text(r.rollNumber)),
                                  DataCell(Text(r.submittedAt != null
                                      ? DateFormat('MMM d, h:mm a')
                                          .format(r.submittedAt!)
                                      : '')),
                                  ...fields.map((f) => DataCell(
                                      Text('${r.responses[f.label] ?? ''}'))),
                                  DataCell(IconButton(
                                    icon: const Icon(Icons.delete_outline,
                                        color: AppColors.red, size: 18),
                                    onPressed: () async {
                                      await DataService.deleteRegistration(
                                          r.id);
                                      _reload();
                                    },
                                  )),
                                ]))
                            .toList(),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
