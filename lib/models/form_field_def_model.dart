/// One admin-defined field on a registration or volunteering form.
/// field_type is one of: text | number | dropdown | checkbox
class FormFieldDef {
  final String id;
  final String eventId;
  final String formType; // 'registration' | 'volunteering'
  final String label;
  final String fieldType;
  final List<String> options; // used when fieldType == 'dropdown'
  final bool required;
  final int sortOrder;

  FormFieldDef({
    required this.id,
    required this.eventId,
    required this.formType,
    required this.label,
    required this.fieldType,
    this.options = const [],
    this.required = true,
    this.sortOrder = 0,
  });

  factory FormFieldDef.fromMap(Map<String, dynamic> map) => FormFieldDef(
        id: map['id'] ?? '',
        eventId: map['event_id'] ?? '',
        formType: map['form_type'] ?? 'registration',
        label: map['label'] ?? '',
        fieldType: map['field_type'] ?? 'text',
        options: List<String>.from(map['options'] ?? const []),
        required: map['required'] ?? true,
        sortOrder: map['sort_order'] ?? 0,
      );

  Map<String, dynamic> toMap() => {
        'event_id': eventId,
        'form_type': formType,
        'label': label,
        'field_type': fieldType,
        'options': options,
        'required': required,
        'sort_order': sortOrder,
      };
}
