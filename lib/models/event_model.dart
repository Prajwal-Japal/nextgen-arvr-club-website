class ClubEvent {
  final String id;
  final String title;
  final String type; // 'workshop' | 'hackathon' | 'esports'
  final String description;
  final DateTime date;
  final String location;
  final String imageUrl;
  final int totalSpots;
  final bool registrationLocked;
  final bool volunteeringLocked;
  final bool feedbackLocked;

  ClubEvent({
    required this.id,
    required this.title,
    required this.type,
    required this.description,
    required this.date,
    required this.location,
    this.imageUrl = '',
    this.totalSpots = 0,
    this.registrationLocked = false,
    this.volunteeringLocked = false,
    this.feedbackLocked = false,
  });

  factory ClubEvent.fromMap(Map<String, dynamic> map) => ClubEvent(
        id: map['id'] ?? '',
        title: map['title'] ?? '',
        type: map['type'] ?? 'workshop',
        description: map['description'] ?? '',
        date: map['event_date'] != null
            ? DateTime.tryParse(map['event_date']) ?? DateTime.now()
            : DateTime.now(),
        location: map['location'] ?? '',
        imageUrl: map['image_url'] ?? '',
        totalSpots: map['total_spots'] ?? 0,
        registrationLocked: map['registration_locked'] ?? false,
        volunteeringLocked: map['volunteering_locked'] ?? false,
        feedbackLocked: map['feedback_locked'] ?? false,
      );

  Map<String, dynamic> toMap() => {
        'title': title,
        'type': type,
        'description': description,
        'event_date': date.toIso8601String(),
        'location': location,
        'image_url': imageUrl,
        'total_spots': totalSpots,
        'registration_locked': registrationLocked,
        'volunteering_locked': volunteeringLocked,
        'feedback_locked': feedbackLocked,
      };
}
