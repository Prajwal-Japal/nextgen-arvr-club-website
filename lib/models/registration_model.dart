class Registration {
  final String id;
  final String eventId;
  final String formType; // 'registration' | 'volunteering'
  final String fullName;
  final String email;
  final String rollNumber;
  final Map<String, dynamic> responses; // custom field label -> answer
  final DateTime? submittedAt;

  Registration({
    required this.id,
    required this.eventId,
    required this.formType,
    required this.fullName,
    required this.email,
    required this.rollNumber,
    this.responses = const {},
    this.submittedAt,
  });

  factory Registration.fromMap(Map<String, dynamic> map) => Registration(
        id: map['id'] ?? '',
        eventId: map['event_id'] ?? '',
        formType: map['form_type'] ?? 'registration',
        fullName: map['full_name'] ?? '',
        email: map['email'] ?? '',
        rollNumber: map['roll_number'] ?? '',
        responses: Map<String, dynamic>.from(map['responses'] ?? const {}),
        submittedAt: map['submitted_at'] != null
            ? DateTime.tryParse(map['submitted_at'])
            : null,
      );

  Map<String, dynamic> toMap() => {
        'event_id': eventId,
        'form_type': formType,
        'full_name': fullName,
        'email': email,
        'roll_number': rollNumber,
        'responses': responses,
      };
}
