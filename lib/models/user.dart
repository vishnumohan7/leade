enum UserRole {
  admin,
  manager,
  counsellor,
}

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.admin:
        return 'Admin';
      case UserRole.manager:
        return 'Manager';
      case UserRole.counsellor:
        return 'Counsellor';
    }
  }

  String get value {
    return toString().split('.').last;
  }

  static UserRole fromString(String value) {
    return UserRole.values.firstWhere(
      (role) => role.value == value,
      orElse: () => UserRole.counsellor,
    );
  }
}

class AppUser {
  final String uid;
  final String email;
  final String? displayName;
  final UserRole role;
  final String? businessId;
  final String? branchId;
  final String? managerId; // For counsellors
  final DateTime createdAt;

  AppUser({
    required this.uid,
    required this.email,
    this.displayName,
    required this.role,
    this.businessId,
    this.branchId,
    this.managerId,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // Convert to Supabase/PostgreSQL format
  Map<String, dynamic> toSupabase() {
    return {
      'id': uid,
      'email': email,
      'display_name': displayName,
      'role': role.value,
      'business_id': businessId,
      'branch_id': branchId,
      'manager_id': managerId,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Create from Supabase/PostgreSQL format
  factory AppUser.fromSupabase(Map<String, dynamic> data) {
    return AppUser(
      uid: data['id'] ?? '',
      email: data['email'] ?? '',
      displayName: data['display_name'],
      role: UserRoleExtension.fromString(data['role'] ?? 'counsellor'),
      businessId: data['business_id'],
      branchId: data['branch_id'],
      managerId: data['manager_id'],
      createdAt: data['created_at'] != null
          ? DateTime.parse(data['created_at'])
          : DateTime.now(),
    );
  }

  // Convert to Firestore document (for backward compatibility during migration)
  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'displayName': displayName,
      'role': role.value,
      'businessId': businessId,
      'branchId': branchId,
      'managerId': managerId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Create from Firestore document (for backward compatibility during migration)
  factory AppUser.fromFirestore(Map<String, dynamic> data, String uid) {
    return AppUser(
      uid: uid,
      email: data['email'] ?? '',
      displayName: data['displayName'],
      role: UserRoleExtension.fromString(data['role'] ?? 'counsellor'),
      businessId: data['businessId'],
      branchId: data['branchId'],
      managerId: data['managerId'],
      createdAt: data['createdAt'] != null
          ? DateTime.parse(data['createdAt'])
          : DateTime.now(),
    );
  }

  AppUser copyWith({
    String? uid,
    String? email,
    String? displayName,
    UserRole? role,
    String? businessId,
    String? branchId,
    String? managerId,
    DateTime? createdAt,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      businessId: businessId ?? this.businessId,
      branchId: branchId ?? this.branchId,
      managerId: managerId ?? this.managerId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

