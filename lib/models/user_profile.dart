// lib/models/user_profile.dart

class UserProfile {
  final String id;
  final String email;
  final String fullName;

  UserProfile({required this.id, required this.email, required this.fullName});

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'],
      email: json['email'] ?? '',
      fullName: json['full_name'] ?? 'User', 
    );
  }
}

class SchoolMembership {
  final String schoolId;
  final String schoolName;
  final String role; // 'admin', 'teacher', 'student'
  final bool isActive;

  SchoolMembership({
    required this.schoolId, 
    required this.schoolName, 
    required this.role,
    required this.isActive,
  });

  factory SchoolMembership.fromSupabase(Map<String, dynamic> json) {
    // Check if 'schools' data exists in the join
    final schoolData = json['schools'] ?? {};
    return SchoolMembership(
      schoolId: json['school_id'],
      schoolName: schoolData['name'] ?? 'Unknown School',
      role: json['role'],
      isActive: json['is_active'] ?? false,
    );
  }
}