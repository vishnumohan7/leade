class Course {
  final String? id;
  final String name;
  final String? description;
  final String? duration; // e.g., "2 years", "6 months"
  final String? level; // e.g., "Undergraduate", "Postgraduate", "Diploma"
  final String? category; // e.g., "Engineering", "Business", "Arts"
  final DateTime createdAt;
  final DateTime updatedAt;

  Course({
    this.id,
    required this.name,
    this.description,
    this.duration,
    this.level,
    this.category,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  // Convert to Supabase/PostgreSQL format (snake_case)
  Map<String, dynamic> toSupabase() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'duration': duration,
      'level': level,
      'category': category,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Create from Supabase/PostgreSQL format
  factory Course.fromSupabase(Map<String, dynamic> data) {
    return Course(
      id: data['id'],
      name: data['name'] ?? '',
      description: data['description'],
      duration: data['duration'],
      level: data['level'],
      category: data['category'],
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
      'description': description,
      'duration': duration,
      'level': level,
      'category': category,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Create from Firestore format (for backward compatibility)
  factory Course.fromFirestore(Map<String, dynamic> data, String id) {
    return Course(
      id: id,
      name: data['name'] ?? '',
      description: data['description'],
      duration: data['duration'],
      level: data['level'],
      category: data['category'],
      createdAt: data['createdAt'] != null
          ? DateTime.parse(data['createdAt'].toString())
          : DateTime.now(),
      updatedAt: data['updatedAt'] != null
          ? DateTime.parse(data['updatedAt'].toString())
          : DateTime.now(),
    );
  }

  Course copyWith({
    String? id,
    String? name,
    String? description,
    String? duration,
    String? level,
    String? category,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Course(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      duration: duration ?? this.duration,
      level: level ?? this.level,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

