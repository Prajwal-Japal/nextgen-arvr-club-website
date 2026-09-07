import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../models/form_field_def_model.dart';
import '../../services/data_service.dart';

/// Lets an admin design the extra fields collected on one event's
/// registration or volunteering form. Full Name, Email, and Roll
/// Number are always collected automatically (needed for the
/// duplicate-submission check) and don't appear here - this screen
/// only manages fields on top of those three.
class AdminFormBuilderScreen extends StatefulWidget {
  final String eventId;
  final String formType; // 'registration' | 'volunteering'

  const AdminFormBuilderScreen(
      {super.key, required this.eventId, required this.formType});

  @override
  State<AdminFormBuilderScreen> createState() => _AdminFormBuilderScreenState();
}

class _AdminFormBuilderScreenState extends State<AdminFormBuilderScreen> {
  final _label = TextEditingController();
  final _options = TextEditingController();
  String _fieldType = 'text';
  bool _required = true;
  bool _saving = false;
  late Future<List<FormFieldDef>> _fieldsFuture;

  @override
  void initState() {
    super.initState();
    _fieldsFuture = DataService.getFormFields(widget.eventId, widget.formType);
  }

  void _reload() => setState(() => _fieldsFuture =
      DataService.getFormFields(widget.eventId, widget.formType));

  Future<void> _addField(int currentCount) async {
    if (_label.text.trim().isEmpty) return;
    setState(() => _saving = true);
    await DataService.addFormField(FormFieldDef(
      id: '',
      eventId: widget.eventId,
      formType: widget.formType,
      label: _label.text.trim(),
      fieldType: _fieldType,
      options: _fieldType == 'dropdown'
          ? _options.text
              .split(',')
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toList()
          : const [],
      required: _required,
      sortOrder: currentCount,
    ));
    _label.clear();
    _options.clear();
    setState(() {
      _fieldType = 'text';
      _required = true;
      _saving = false;
    });
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final formLabel = widget.formType == 'volunteering'
        ? 'Volunteering Form'
        : 'Registration Form';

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
            Expanded(
                child: Text('$formLabel Builder', style: AppTextStyles.h1)),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Full Name, Email, and Roll Number are always collected automatically. '
          'Add any extra fields you need below.',
          style: AppTextStyles.body,
        ),
        const SizedBox(height: 20),
        FutureBuilder<List<FormFieldDef>>(
          future: _fieldsFuture,
          builder: (context, snapshot) {
            final fields = snapshot.data ?? [];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Add Field', style: AppTextStyles.h3),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          SizedBox(
                            width: 260,
                            child: TextField(
                              controller: _label,
                              decoration: const InputDecoration(
                                  labelText: 'Field label',
                                  hintText: 'e.g. T-Shirt Size'),
                            ),
                          ),
                          SizedBox(
                            width: 200,
                            child: DropdownButtonFormField<String>(
                              initialValue: _fieldType,
                              dropdownColor: AppColors.surfaceAlt,
                              decoration: const InputDecoration(
                                  labelText: 'Field type'),
                              items: const [
                                DropdownMenuItem(
                                    value: 'text', child: Text('Text')),
                                DropdownMenuItem(
                                    value: 'number', child: Text('Number')),
                                DropdownMenuItem(
                                    value: 'dropdown', child: Text('Dropdown')),
                                DropdownMenuItem(
                                    value: 'checkbox', child: Text('Checkbox')),
                              ],
                              onChanged: (v) => setState(() => _fieldType = v!),
                            ),
                          ),
                          if (_fieldType == 'dropdown')
                            SizedBox(
                              width: 300,
                              child: TextField(
                                controller: _options,
                                decoration: const InputDecoration(
                                  labelText: 'Options (comma separated)',
                                  hintText: 'S, M, L, XL',
                                ),
                              ),
                            ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Checkbox(
                                value: _required,
                                onChanged: (v) =>
                                    setState(() => _required = v ?? true),
                              ),
                              const Text('Required',
                                  style: TextStyle(
                                      color: AppColors.textSecondary)),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      GradientButton(
                        label: _saving ? 'Adding...' : 'Add Field',
                        loading: _saving,
                        onPressed: () => _addField(fields.length),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text('Current Fields', style: AppTextStyles.h3),
                const SizedBox(height: 12),
                if (fields.isEmpty)
                  Text(
                      'No custom fields yet - the form will just collect name, email, and roll number.',
                      style: AppTextStyles.body)
                else
                  ...fields.map((f) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GlassCard(
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(f.label,
                                        style: AppTextStyles.bodyStrong),
                                    Text(
                                      '${f.fieldType}${f.fieldType == 'dropdown' ? ' • ${f.options.join(', ')}' : ''}'
                                      '${f.required ? ' • required' : ''}',
                                      style: AppTextStyles.caption,
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: AppColors.red),
                                onPressed: () async {
                                  await DataService.deleteFormField(f.id);
                                  _reload();
                                },
                              ),
                            ],
                          ),
                        ),
                      )),
              ],
            );
          },
        ),
      ],
    );
  }
}
