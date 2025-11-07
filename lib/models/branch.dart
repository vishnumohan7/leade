class Branch {
  final String? id;
  final String businessId;
  final String name;
  final String address;
  final String? phoneNumber;
  final String? email;
  final DateTime createdAt;
  final DateTime updatedAt;

  Branch({
    this.id,
    required this.businessId,
    required this.name,
    required this.address,
    this.phoneNumber,
    this.email,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  // Convert to Supabase/PostgreSQL format (snake_case)
  Map<String, dynamic> toSupabase() {
    return {
      'id': id,
      'business_id': businessId,
      'name': name,
      'address': address,
      'phone_number': phoneNumber,
      'email': email,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Create from Supabase/PostgreSQL format
  factory Branch.fromSupabase(Map<String, dynamic> data) {
    return Branch(
      id: data['id'],
      businessId: data['business_id'] ?? '',
      name: data['name'] ?? '',
      address: data['address'] ?? '',
      phoneNumber: data['phone_number'],
      email: data['email'],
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
      'businessId': businessId,
      'name': name,
      'address': address,
      'phoneNumber': phoneNumber,
      'email': email,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Create from Firestore format (for backward compatibility)
  factory Branch.fromFirestore(Map<String, dynamic> data, String id) {
    return Branch(
      id: id,
      businessId: data['businessId'] ?? '',
      name: data['name'] ?? '',
      address: data['address'] ?? '',
      phoneNumber: data['phoneNumber'],
      email: data['email'],
      createdAt: data['createdAt'] != null
          ? DateTime.parse(data['createdAt'].toString())
          : DateTime.now(),
      updatedAt: data['updatedAt'] != null
          ? DateTime.parse(data['updatedAt'].toString())
          : DateTime.now(),
    );
  }

  Branch copyWith({
    String? id,
    String? businessId,
    String? name,
    String? address,
    String? phoneNumber,
    String? email,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Branch(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      name: name ?? this.name,
      address: address ?? this.address,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

