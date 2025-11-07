class Student {
  final String? id;
  final String name;
  final String highestQualification;
  final String email;
  final String phoneNumber;
  final String parentName;
  final String parentContactNumber;
  final String courseEnquiredFor;
  final String? leadId; // Link to lead if applicable
  final DateTime createdAt;
  final DateTime updatedAt;

  Student({
    this.id,
    required this.name,
    required this.highestQualification,
    required this.email,
    required this.phoneNumber,
    required this.parentName,
    required this.parentContactNumber,
    required this.courseEnquiredFor,
    this.leadId,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  // Convert to Supabase/PostgreSQL format (snake_case)
  Map<String, dynamic> toSupabase() {
    return {
      'id': id,
      'name': name,
      'highest_qualification': highestQualification,
      'email': email,
      'phone_number': phoneNumber,
      'parents_details': parentName, // Note: storing parent name in parents_details
      'parents_contact_number': parentContactNumber,
      'course_enquired_for': courseEnquiredFor,
      'lead_id': leadId,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Create from Supabase/PostgreSQL format
  factory Student.fromSupabase(Map<String, dynamic> data) {
    return Student(
      id: data['id'],
      name: data['name'] ?? '',
      highestQualification: data['highest_qualification'] ?? '',
      email: data['email'] ?? '',
      phoneNumber: data['phone_number'] ?? '',
      parentName: data['parents_details'] ?? '',
      parentContactNumber: data['parents_contact_number'] ?? '',
      courseEnquiredFor: data['course_enquired_for'] ?? '',
      leadId: data['lead_id'],
      createdAt: data['created_at'] != null
          ? DateTime.parse(data['created_at'])
          : DateTime.now(),
      updatedAt: data['updated_at'] != null
          ? DateTime.parse(data['updated_at'])
          : DateTime.now(),
    );
  }

  // Convert to Firestore format (for backward compatibility)
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'highestQualification': highestQualification,
      'email': email,
      'phoneNumber': phoneNumber,
      'parentName': parentName,
      'parentContactNumber': parentContactNumber,
      'courseEnquiredFor': courseEnquiredFor,
      'leadId': leadId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Create from Firestore format (for backward compatibility)
  factory Student.fromFirestore(Map<String, dynamic> data, String id) {
    return Student(
      id: id,
      name: data['name'] ?? '',
      highestQualification: data['highestQualification'] ?? '',
      email: data['email'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      parentName: data['parentName'] ?? '',
      parentContactNumber: data['parentContactNumber'] ?? '',
      courseEnquiredFor: data['courseEnquiredFor'] ?? '',
      leadId: data['leadId'],
      createdAt: data['createdAt'] != null
          ? DateTime.parse(data['createdAt'].toString())
          : DateTime.now(),
      updatedAt: data['updatedAt'] != null
          ? DateTime.parse(data['updatedAt'].toString())
          : DateTime.now(),
    );
  }

  Student copyWith({
    String? id,
    String? name,
    String? highestQualification,
    String? email,
    String? phoneNumber,
    String? parentName,
    String? parentContactNumber,
    String? courseEnquiredFor,
    String? leadId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Student(
      id: id ?? this.id,
      name: name ?? this.name,
      highestQualification: highestQualification ?? this.highestQualification,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      parentName: parentName ?? this.parentName,
      parentContactNumber: parentContactNumber ?? this.parentContactNumber,
      courseEnquiredFor: courseEnquiredFor ?? this.courseEnquiredFor,
      leadId: leadId ?? this.leadId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

