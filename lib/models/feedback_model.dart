class SessionFeedback {
  final String id;
  final String eventId;
  final String eventName;
  final int contentRating;
  final int organizationRating;
  final int mentorRating;
  final String enjoyed;
  final String improvements;
  final String topicRequests;
  final bool anonymous;
  final String name;
  final String email;
  final DateTime? submittedAt;

  SessionFeedback({
    required this.id,
    required this.eventId,
    required this.eventName,
    required this.contentRating,
    required this.organizationRating,
    required this.mentorRating,
    this.enjoyed = '',
    this.improvements = '',
    this.topicRequests = '',
    this.anonymous = false,
    this.name = '',
    this.email = '',
    this.submittedAt,
  });

  double get average => (contentRating + organizationRating + mentorRating) / 3;

  factory SessionFeedback.fromMap(Map<String, dynamic> map) => SessionFeedback(
        id: map['id'] ?? '',
        eventId: map['event_id'] ?? '',
        eventName: map['event_name'] ?? '',
        contentRating: map['content_rating'] ?? 0,
        organizationRating: map['organization_rating'] ?? 0,
        mentorRating: map['mentor_rating'] ?? 0,
        enjoyed: map['enjoyed'] ?? '',
        improvements: map['improvements'] ?? '',
        topicRequests: map['topic_requests'] ?? '',
        anonymous: map['anonymous'] ?? false,
        name: map['name'] ?? '',
        email: map['email'] ?? '',
        submittedAt: map['submitted_at'] != null
            ? DateTime.tryParse(map['submitted_at'])
            : null,
      );

  Map<String, dynamic> toMap() => {
        'event_id': eventId,
        'event_name': eventName,
        'content_rating': contentRating,
        'organization_rating': organizationRating,
        'mentor_rating': mentorRating,
        'enjoyed': enjoyed,
        'improvements': improvements,
        'topic_requests': topicRequests,
        'anonymous': anonymous,
        'name': anonymous ? '' : name,
        'email': anonymous ? '' : email,
      };
}
