class Member {
  final String id;
  final String name;
  final String email;
  final String rollNumber;
  final String role;
  final String rank; // 'faculty' | 'core' | 'active' | 'alumni'
  final String domain;
  final String branch;
  final String year;
  final String bio;
  final String photoUrl;
  final String linkedinUrl;
  final String githubUrl;
  final String websiteUrl;

  Member({
    required this.id,
    required this.name,
    this.email = '',
    required this.rollNumber,
    required this.role,
    required this.rank,
    required this.domain,
    required this.branch,
    required this.year,
    required this.bio,
    this.photoUrl = '',
    this.linkedinUrl = '',
    this.githubUrl = '',
    this.websiteUrl = '',
  });

  factory Member.fromMap(Map<String, dynamic> map) => Member(
        id: map['id'] ?? '',
        name: map['name'] ?? '',
        email: map['email'] ?? '',
        rollNumber: map['roll_number'] ?? '',
        role: map['role'] ?? '',
        rank: map['rank'] ?? 'active',
        domain: map['domain'] ?? '',
        branch: map['branch'] ?? '',
        year: map['year'] ?? '',
        bio: map['bio'] ?? '',
        photoUrl: map['photo_url'] ?? '',
        linkedinUrl: map['linkedin_url'] ?? '',
        githubUrl: map['github_url'] ?? '',
        websiteUrl: map['website_url'] ?? '',
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'roll_number': rollNumber,
        'role': role,
        'rank': rank,
        'domain': domain,
        'branch': branch,
        'year': year,
        'bio': bio,
        'photo_url': photoUrl,
        'linkedin_url': linkedinUrl,
        'github_url': githubUrl,
        'website_url': websiteUrl,
      };
}
