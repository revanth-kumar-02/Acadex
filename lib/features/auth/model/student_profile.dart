/// Authenticated student profile and class membership state.
class StudentProfile {
  const StudentProfile({
    required this.id,
    required this.classId,
    required this.className,
    required this.semester,
    required this.fullName,
    required this.email,
    required this.rollNumber,
    this.role = 'student',
    this.membershipStatus = 'approved',
    this.avatarUrl,
  });

  final String id;
  final String classId;
  final String className;
  final int semester;
  final String fullName;
  final String email;
  final String rollNumber;
  final String role;
  final String membershipStatus;
  final String? avatarUrl;

  bool get isApproved => membershipStatus == 'approved';

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'ST';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  StudentProfile copyWith({
    String? fullName,
    String? avatarUrl,
    bool clearAvatarUrl = false,
  }) {
    return StudentProfile(
      id: id,
      classId: classId,
      className: className,
      semester: semester,
      fullName: fullName ?? this.fullName,
      email: email,
      rollNumber: rollNumber,
      role: role,
      membershipStatus: membershipStatus,
      avatarUrl: clearAvatarUrl ? null : (avatarUrl ?? this.avatarUrl),
    );
  }

  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    final classData = json['classes'] as Map<String, dynamic>?;
    final membershipList = json['class_memberships'] as List<dynamic>?;
    final membership = (membershipList != null && membershipList.isNotEmpty)
        ? membershipList.first as Map<String, dynamic>
        : null;

    return StudentProfile(
      id: json['id'] as String,
      classId: json['class_id'] as String,
      className: (classData?['name'] as String?) ?? '2nd Year CSE',
      semester: (classData?['semester'] as int?) ?? 3,
      fullName: json['full_name'] as String,
      email: json['email'] as String,
      rollNumber: json['roll_number'] as String,
      role: (membership?['role'] as String?) ?? 'student',
      membershipStatus: (membership?['status'] as String?) ?? 'approved',
      avatarUrl: json['avatar_url'] as String?,
    );
  }
}
