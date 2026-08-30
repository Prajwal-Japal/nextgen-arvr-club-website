import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/member_model.dart';
import '../models/application_model.dart';
import '../models/event_model.dart';
import '../models/form_field_def_model.dart';
import '../models/registration_model.dart';
import '../models/feedback_model.dart';
import '../models/esports_team_model.dart';

/// Thrown when someone tries to submit a registration/volunteering
/// form with the same email + roll number as an existing submission
/// for that same event. The database itself blocks this (a `unique`
/// constraint in schema.sql) - this class just turns that into a
/// friendly message for the UI.
class DuplicateSubmissionException implements Exception {
  final String message;
  DuplicateSubmissionException(
      [this.message = 'You have already submitted this form.']);
}

/// One place for every Supabase read/write. Screens call these
/// methods instead of touching the Supabase client directly.
class DataService {
  DataService._();
  static final _db = Supabase.instance.client;

  // ---------------- Members ----------------

  static Stream<List<Member>> membersStream() {
    return _db
        .from('members')
        .stream(primaryKey: ['id'])
        .order('name')
        .map((rows) => rows.map(Member.fromMap).toList());
  }

  static Future<void> upsertMember(Member member) async {
    final data = member.toMap();
    if (member.id.isEmpty) {
      await _db.from('members').insert(data);
    } else {
      await _db.from('members').update(data).eq('id', member.id);
    }
  }

  static Future<void> deleteMember(String id) =>
      _db.from('members').delete().eq('id', id);

  // ---------------- Applications ----------------

  static Future<void> submitApplication(Application application) =>
      _db.from('applications').insert(application.toMap());

  static Stream<List<Application>> applicationsStream() {
    return _db
        .from('applications')
        .stream(primaryKey: ['id'])
        .order('submitted_at')
        .map(
            (rows) => rows.map(Application.fromMap).toList().reversed.toList());
  }

  static Future<void> updateApplicationStatus(String id, String status) =>
      _db.from('applications').update({'status': status}).eq('id', id);

  static Future<void> deleteApplication(String id) =>
      _db.from('applications').delete().eq('id', id);

  /// Moves an approved application into the public `members` table.
  static Future<void> approveAndCreateMember(Application app) async {
    await _db
        .from('applications')
        .update({'status': 'approved'}).eq('id', app.id);
    await _db.from('members').insert({
      'name': app.fullName,
      'email': app.email,
      'roll_number': app.rollNumber,
      'role': 'Member',
      'rank': 'active',
      'domain': app.domains.isNotEmpty ? app.domains.first : '',
      'branch': app.branch,
      'year': app.year,
      'bio': app.motivation,
      'website_url': app.portfolioUrl,
    });
  }

  // ---------------- Events ----------------

  static Stream<List<ClubEvent>> eventsStream() {
    return _db
        .from('events')
        .stream(primaryKey: ['id'])
        .order('event_date')
        .map((rows) => rows.map(ClubEvent.fromMap).toList());
  }

  static Future<String> createEvent(ClubEvent event) async {
    final row =
        await _db.from('events').insert(event.toMap()).select('id').single();
    return row['id'] as String;
  }

  static Future<void> updateEvent(String id, Map<String, dynamic> patch) =>
      _db.from('events').update(patch).eq('id', id);

  static Future<void> deleteEvent(String id) =>
      _db.from('events').delete().eq('id', id);

  // ---------------- Form fields (form builder) ----------------

  static Stream<List<FormFieldDef>> formFieldsStream(
      String eventId, String formType) {
    return _db
        .from('form_fields')
        .stream(primaryKey: ['id'])
        .eq('event_id', eventId)
        .order('sort_order')
        .map((rows) => rows
            .map(FormFieldDef.fromMap)
            .where((f) => f.formType == formType)
            .toList());
  }

  static Future<List<FormFieldDef>> formFieldsOnce(
      String eventId, String formType) async {
    final rows = await _db
        .from('form_fields')
        .select()
        .eq('event_id', eventId)
        .eq('form_type', formType)
        .order('sort_order');
    return (rows as List).map((r) => FormFieldDef.fromMap(r)).toList();
  }

  static Future<void> addFormField(FormFieldDef field) =>
      _db.from('form_fields').insert(field.toMap());

  static Future<void> updateFormField(String id, Map<String, dynamic> patch) =>
      _db.from('form_fields').update(patch).eq('id', id);

  static Future<void> deleteFormField(String id) =>
      _db.from('form_fields').delete().eq('id', id);

  // ---------------- Registrations / volunteering ----------------

  static Stream<List<Registration>> registrationsStream(
      String eventId, String formType) {
    return _db
        .from('registrations')
        .stream(primaryKey: ['id'])
        .eq('event_id', eventId)
        .order('submitted_at')
        .map((rows) => rows
            .map(Registration.fromMap)
            .where((r) => r.formType == formType)
            .toList());
  }

  /// Looks up every registration/volunteering entry tied to a given
  /// email + roll number, across all events - this is the "event &
  /// volunteering history" lookup for a specific person.
  static Future<List<Registration>> historyFor({
    required String email,
    required String rollNumber,
  }) async {
    final rows = await _db
        .from('registrations')
        .select()
        .eq('email', email.trim())
        .eq('roll_number', rollNumber.trim())
        .order('submitted_at', ascending: false);
    return (rows as List).map((r) => Registration.fromMap(r)).toList();
  }

  static Future<void> submitRegistration(Registration registration) async {
    try {
      await _db.from('registrations').insert(registration.toMap());
    } on PostgrestException catch (e) {
      // 23505 = unique_violation -> same event + form type + email + roll number already exists.
      if (e.code == '23505') {
        throw DuplicateSubmissionException(
          'A submission with this email and roll number already exists for this event.',
        );
      }
      rethrow;
    }
  }

  static Future<void> deleteRegistration(String id) =>
      _db.from('registrations').delete().eq('id', id);

  // ---------------- Feedback ----------------

  static Future<void> submitFeedback(SessionFeedback feedback) =>
      _db.from('feedback').insert(feedback.toMap());

  static Stream<List<SessionFeedback>> feedbackStream() {
    return _db
        .from('feedback')
        .stream(primaryKey: ['id'])
        .order('submitted_at')
        .map((rows) =>
            rows.map(SessionFeedback.fromMap).toList().reversed.toList());
  }

  static Future<void> deleteFeedback(String id) =>
      _db.from('feedback').delete().eq('id', id);

  // ---------------- E-Sports ----------------

  static Stream<List<EsportsTeam>> esportsTeamsStream() {
    return _db.from('esports_teams').stream(primaryKey: ['id']).map((rows) {
      final teams = rows.map(EsportsTeam.fromMap).toList();
      teams.sort((a, b) => b.totalPoints.compareTo(a.totalPoints));
      return teams;
    });
  }

  static Future<void> upsertEsportsTeam(EsportsTeam team) async {
    final data = team.toMap();
    if (team.id.isEmpty) {
      await _db.from('esports_teams').insert(data);
    } else {
      await _db.from('esports_teams').update(data).eq('id', team.id);
    }
  }

  static Future<void> deleteEsportsTeam(String id) =>
      _db.from('esports_teams').delete().eq('id', id);

  // ---------------- Contact messages ----------------

  static Future<void> submitContactMessage({
    required String name,
    required String email,
    required String subject,
    required String message,
  }) =>
      _db.from('contact_messages').insert({
        'name': name,
        'email': email,
        'subject': subject,
        'message': message,
      });
}
