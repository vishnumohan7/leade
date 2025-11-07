enum LeadStatus {
  newLead,
  contacted,
  qualified,
  proposal,
  negotiation,
  won,
  lost,
}

extension LeadStatusExtension on LeadStatus {
  String get displayName {
    switch (this) {
      case LeadStatus.newLead:
        return 'New Lead';
      case LeadStatus.contacted:
        return 'Contacted';
      case LeadStatus.qualified:
        return 'Qualified';
      case LeadStatus.proposal:
        return 'Proposal';
      case LeadStatus.negotiation:
        return 'Negotiation';
      case LeadStatus.won:
        return 'Won';
      case LeadStatus.lost:
        return 'Lost';
    }
  }

  String get value {
    return toString().split('.').last;
  }

  static LeadStatus fromString(String value) {
    return LeadStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => LeadStatus.newLead,
    );
  }
}

class Lead {
  final String? id;
  final String name;
  final String email;
  final String phone;
  final String company;
  final String? title;
  final LeadStatus status;
  final String? notes;
  final double? estimatedValue;
  final String? businessId;
  final String? branchId;
  final String? managerId;
  final String? counsellorId;
  final DateTime createdAt;
  final DateTime updatedAt;

  Lead({
    this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.company,
    this.title,
    this.status = LeadStatus.newLead,
    this.notes,
    this.estimatedValue,
    this.businessId,
    this.branchId,
    this.managerId,
    this.counsellorId,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  // Convert Lead to Supabase/PostgreSQL format (snake_case)
  Map<String, dynamic> toSupabase() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'company': company,
      'title': title,
      'status': status.value,
      'notes': notes,
      'estimated_value': estimatedValue,
      'business_id': businessId,
      'branch_id': branchId,
      'manager_id': managerId,
      'counsellor_id': counsellorId,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Create Lead from Supabase/PostgreSQL format
  factory Lead.fromSupabase(Map<String, dynamic> data) {
    return Lead(
      id: data['id'],
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      company: data['company'] ?? '',
      title: data['title'],
      status: LeadStatusExtension.fromString(data['status'] ?? 'new'),
      notes: data['notes'],
      estimatedValue: data['estimated_value']?.toDouble(),
      businessId: data['business_id'],
      branchId: data['branch_id'],
      managerId: data['manager_id'],
      counsellorId: data['counsellor_id'],
      createdAt: data['created_at'] != null
          ? DateTime.parse(data['created_at'])
          : DateTime.now(),
      updatedAt: data['updated_at'] != null
          ? DateTime.parse(data['updated_at'])
          : DateTime.now(),
    );
  }

  // Convert Lead to Firestore format (for backward compatibility)
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'company': company,
      'title': title,
      'status': status.value,
      'notes': notes,
      'estimatedValue': estimatedValue,
      'businessId': businessId,
      'branchId': branchId,
      'managerId': managerId,
      'counsellorId': counsellorId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Create Lead from Firestore format (for backward compatibility)
  factory Lead.fromFirestore(Map<String, dynamic> data, String id) {
    return Lead(
      id: id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      company: data['company'] ?? '',
      title: data['title'],
      status: LeadStatusExtension.fromString(data['status'] ?? 'newLead'),
      notes: data['notes'],
      estimatedValue: data['estimatedValue']?.toDouble(),
      businessId: data['businessId'],
      branchId: data['branchId'],
      managerId: data['managerId'],
      counsellorId: data['counsellorId'],
      createdAt: data['createdAt'] != null
          ? DateTime.parse(data['createdAt'].toString())
          : DateTime.now(),
      updatedAt: data['updatedAt'] != null
          ? DateTime.parse(data['updatedAt'].toString())
          : DateTime.now(),
    );
  }

  // Create a copy with updated fields
  Lead copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? company,
    String? title,
    LeadStatus? status,
    String? notes,
    double? estimatedValue,
    String? businessId,
    String? branchId,
    String? managerId,
    String? counsellorId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Lead(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      company: company ?? this.company,
      title: title ?? this.title,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      estimatedValue: estimatedValue ?? this.estimatedValue,
      businessId: businessId ?? this.businessId,
      branchId: branchId ?? this.branchId,
      managerId: managerId ?? this.managerId,
      counsellorId: counsellorId ?? this.counsellorId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

