class Application {
  final String id;
  final String fullName;
  final String rollNumber;
  final String branch;
  final String year;
  final String email;
  final String phone;
  final List<String> domains;
  final String motivation;
  final String priorExperience;
  final String portfolioUrl;
  final String status; // 'pending' | 'approved' | 'rejected'
  final DateTime? submittedAt;

  Application({
    required this.id,
    required this.fullName,
    required this.rollNumber,
    required this.branch,
    required this.year,
    required this.email,
    required this.phone,
    required this.domains,
    required this.motivation,
    this.priorExperience = '',
    this.portfolioUrl = '',
    this.status = 'pending',
    this.submittedAt,
  });

  factory Application.fromMap(Map<String, dynamic> map) => Application(
        id: map['id'] ?? '',
        fullName: map['full_name'] ?? '',
        rollNumber: map['roll_number'] ?? '',
        branch: map['branch'] ?? '',
        year: map['year'] ?? '',
        email: map['email'] ?? '',
        phone: map['phone'] ?? '',
        domains: List<String>.from(map['domains'] ?? const []),
        motivation: map['motivation'] ?? '',
        priorExperience: map['prior_experience'] ?? '',
        portfolioUrl: map['portfolio_url'] ?? '',
        status: map['status'] ?? 'pending',
        submittedAt: map['submitted_at'] != null
            ? DateTime.tryParse(map['submitted_at'])
            : null,
      );

  Map<String, dynamic> toMap() => {
        'full_name': fullName,
        'roll_number': rollNumber,
        'branch': branch,
        'year': year,
        'email': email,
        'phone': phone,
        'domains': domains,
        'motivation': motivation,
        'prior_experience': priorExperience,
        'portfolio_url': portfolioUrl,
        'status': status,
      };
}
