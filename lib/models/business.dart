class Business {
  final String? id;
  final String name;
  final String address;
  final String officeNumber;
  final String? gstNo;
  final String? registrationNo;
  final String email;
  final DateTime createdAt;
  final DateTime updatedAt;

  Business({
    this.id,
    required this.name,
    required this.address,
    required this.officeNumber,
    this.gstNo,
    this.registrationNo,
    required this.email,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  // Convert to Supabase/PostgreSQL format (snake_case)
  Map<String, dynamic> toSupabase() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'office_number': officeNumber,
      'gst_number': gstNo,
      'registration_number': registrationNo,
      'email': email,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Create from Supabase/PostgreSQL format
  factory Business.fromSupabase(Map<String, dynamic> data) {
    return Business(
      id: data['id'],
      name: data['name'] ?? '',
      address: data['address'] ?? '',
      officeNumber: data['office_number'] ?? '',
      gstNo: data['gst_number'],
      registrationNo: data['registration_number'],
      email: data['email'] ?? '',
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
      'address': address,
      'officeNumber': officeNumber,
      'gstNo': gstNo,
      'registrationNo': registrationNo,
      'email': email,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Create from Firestore format (for backward compatibility)
  factory Business.fromFirestore(Map<String, dynamic> data, String id) {
    return Business(
      id: id,
      name: data['name'] ?? '',
      address: data['address'] ?? '',
      officeNumber: data['officeNumber'] ?? '',
      gstNo: data['gstNo'],
      registrationNo: data['registrationNo'],
      email: data['email'] ?? '',
      createdAt: data['createdAt'] != null
          ? DateTime.parse(data['createdAt'].toString())
          : DateTime.now(),
      updatedAt: data['updatedAt'] != null
          ? DateTime.parse(data['updatedAt'].toString())
          : DateTime.now(),
    );
  }

  Business copyWith({
    String? id,
    String? name,
    String? address,
    String? officeNumber,
    String? gstNo,
    String? registrationNo,
    String? email,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Business(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      officeNumber: officeNumber ?? this.officeNumber,
      gstNo: gstNo ?? this.gstNo,
      registrationNo: registrationNo ?? this.registrationNo,
      email: email ?? this.email,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

