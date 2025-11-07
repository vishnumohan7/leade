class University {
  final String? id;
  final String name;
  final String? address;
  final String? website;
  final String? email;
  final String? phoneNumber;
  final String? description;
  final DateTime createdAt;
  final DateTime updatedAt;

  University({
    this.id,
    required this.name,
    this.address,
    this.website,
    this.email,
    this.phoneNumber,
    this.description,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  // Convert to Supabase/PostgreSQL format (snake_case)
  Map<String, dynamic> toSupabase() {
    return {
      'id': id,
      'name': name,
      'location': address, // Note: Supabase table uses 'location' field
      'website': website,
      'email': email,
      'phone_number': phoneNumber,
      'description': description,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Create from Supabase/PostgreSQL format
  factory University.fromSupabase(Map<String, dynamic> data) {
    return University(
      id: data['id'],
      name: data['name'] ?? '',
      address: data['location'], // Note: Supabase table uses 'location' field
      website: data['website'],
      email: data['email'],
      phoneNumber: data['phone_number'],
      description: data['description'],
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
      'website': website,
      'email': email,
      'phoneNumber': phoneNumber,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Create from Firestore format (for backward compatibility)
  factory University.fromFirestore(Map<String, dynamic> data, String id) {
    return University(
      id: id,
      name: data['name'] ?? '',
      address: data['address'],
      website: data['website'],
      email: data['email'],
      phoneNumber: data['phoneNumber'],
      description: data['description'],
      createdAt: data['createdAt'] != null
          ? DateTime.parse(data['createdAt'].toString())
          : DateTime.now(),
      updatedAt: data['updatedAt'] != null
          ? DateTime.parse(data['updatedAt'].toString())
          : DateTime.now(),
    );
  }

  University copyWith({
    String? id,
    String? name,
    String? address,
    String? website,
    String? email,
    String? phoneNumber,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return University(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      website: website ?? this.website,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

