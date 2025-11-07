import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/business.dart';
import '../models/branch.dart';
import '../models/university.dart';
import '../models/course.dart';
import '../models/student.dart';
import 'supabase_service.dart';

class BusinessService {
  final SupabaseClient _supabase = SupabaseService.client;
  final String _table = 'businesses';

  Future<String> createBusiness(Business business) async {
    try {
      final data = business.copyWith(updatedAt: DateTime.now()).toSupabase();
      data.remove('id'); // Remove id for insert (Supabase will generate it)
      
      final response = await _supabase
          .from(_table)
          .insert(data)
          .select()
          .single();
      
      return response['id'] as String;
    } catch (e) {
      throw Exception('Error creating business: $e');
    }
  }

  Stream<List<Business>> getBusinesses() {
    return _supabase
        .from(_table)
        .stream(primaryKey: ['id'])
        .order('updated_at', ascending: false)
        .map((data) => data.map((json) => Business.fromSupabase(json)).toList());
  }

  Future<Business?> getBusiness(String id) async {
    try {
      final response = await _supabase
          .from(_table)
          .select()
          .eq('id', id)
          .single();
      
      return Business.fromSupabase(response);
    } catch (e) {
      throw Exception('Error getting business: $e');
    }
  }

  Future<void> updateBusiness(Business business) async {
    try {
      if (business.id == null) throw Exception('Business ID is required');
      final data = business.copyWith(updatedAt: DateTime.now()).toSupabase();
      data.remove('id'); // Don't update the id
      data.remove('created_at'); // Don't update created_at
      
      await _supabase
          .from(_table)
          .update(data)
          .eq('id', business.id!);
    } catch (e) {
      throw Exception('Error updating business: $e');
    }
  }

  Future<void> deleteBusiness(String id) async {
    try {
      await _supabase.from(_table).delete().eq('id', id);
    } catch (e) {
      throw Exception('Error deleting business: $e');
    }
  }
}

class BranchService {
  final SupabaseClient _supabase = SupabaseService.client;
  final String _table = 'branches';

  Future<String> createBranch(Branch branch) async {
    try {
      final data = branch.copyWith(updatedAt: DateTime.now()).toSupabase();
      data.remove('id');
      
      final response = await _supabase
          .from(_table)
          .insert(data)
          .select()
          .single();
      
      return response['id'] as String;
    } catch (e) {
      throw Exception('Error creating branch: $e');
    }
  }

  Stream<List<Branch>> getBranches({String? businessId}) {
    if (businessId != null) {
      return _supabase
          .from(_table)
          .stream(primaryKey: ['id'])
          .eq('business_id', businessId)
          .order('updated_at', ascending: false)
          .map((data) {
            final branches = data.map((json) => Branch.fromSupabase(json)).toList();
            branches.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
            return branches;
          });
    }
    
    return _supabase
        .from(_table)
        .stream(primaryKey: ['id'])
        .order('updated_at', ascending: false)
        .map((data) => data.map((json) => Branch.fromSupabase(json)).toList());
  }

  Future<Branch?> getBranch(String id) async {
    try {
      final response = await _supabase
          .from(_table)
          .select()
          .eq('id', id)
          .single();
      
      return Branch.fromSupabase(response);
    } catch (e) {
      throw Exception('Error getting branch: $e');
    }
  }

  Future<void> updateBranch(Branch branch) async {
    try {
      if (branch.id == null) throw Exception('Branch ID is required');
      final data = branch.copyWith(updatedAt: DateTime.now()).toSupabase();
      data.remove('id');
      data.remove('created_at');
      
      await _supabase
          .from(_table)
          .update(data)
          .eq('id', branch.id!);
    } catch (e) {
      throw Exception('Error updating branch: $e');
    }
  }

  Future<void> deleteBranch(String id) async {
    try {
      await _supabase.from(_table).delete().eq('id', id);
    } catch (e) {
      throw Exception('Error deleting branch: $e');
    }
  }
}

class UniversityService {
  final SupabaseClient _supabase = SupabaseService.client;
  final String _table = 'universities';

  Future<String> createUniversity(University university) async {
    try {
      final data = university.copyWith(updatedAt: DateTime.now()).toSupabase();
      data.remove('id');
      
      final response = await _supabase
          .from(_table)
          .insert(data)
          .select()
          .single();
      
      return response['id'] as String;
    } catch (e) {
      throw Exception('Error creating university: $e');
    }
  }

  Stream<List<University>> getUniversities() {
    return _supabase
        .from(_table)
        .stream(primaryKey: ['id'])
        .order('updated_at', ascending: false)
        .map((data) => data.map((json) => University.fromSupabase(json)).toList());
  }

  Future<University?> getUniversity(String id) async {
    try {
      final response = await _supabase
          .from(_table)
          .select()
          .eq('id', id)
          .single();
      
      return University.fromSupabase(response);
    } catch (e) {
      throw Exception('Error getting university: $e');
    }
  }

  Future<void> updateUniversity(University university) async {
    try {
      if (university.id == null) throw Exception('University ID is required');
      final data = university.copyWith(updatedAt: DateTime.now()).toSupabase();
      data.remove('id');
      data.remove('created_at');
      
      await _supabase
          .from(_table)
          .update(data)
          .eq('id', university.id!);
    } catch (e) {
      throw Exception('Error updating university: $e');
    }
  }

  Future<void> deleteUniversity(String id) async {
    try {
      await _supabase.from(_table).delete().eq('id', id);
    } catch (e) {
      throw Exception('Error deleting university: $e');
    }
  }
}

class CourseService {
  final SupabaseClient _supabase = SupabaseService.client;
  final String _table = 'courses';

  Future<String> createCourse(Course course) async {
    try {
      final data = course.copyWith(updatedAt: DateTime.now()).toSupabase();
      data.remove('id');
      
      final response = await _supabase
          .from(_table)
          .insert(data)
          .select()
          .single();
      
      return response['id'] as String;
    } catch (e) {
      throw Exception('Error creating course: $e');
    }
  }

  Stream<List<Course>> getCourses() {
    return _supabase
        .from(_table)
        .stream(primaryKey: ['id'])
        .order('updated_at', ascending: false)
        .map((data) => data.map((json) => Course.fromSupabase(json)).toList());
  }

  Future<Course?> getCourse(String id) async {
    try {
      final response = await _supabase
          .from(_table)
          .select()
          .eq('id', id)
          .single();
      
      return Course.fromSupabase(response);
    } catch (e) {
      throw Exception('Error getting course: $e');
    }
  }

  Future<void> updateCourse(Course course) async {
    try {
      if (course.id == null) throw Exception('Course ID is required');
      final data = course.copyWith(updatedAt: DateTime.now()).toSupabase();
      data.remove('id');
      data.remove('created_at');
      
      await _supabase
          .from(_table)
          .update(data)
          .eq('id', course.id!);
    } catch (e) {
      throw Exception('Error updating course: $e');
    }
  }

  Future<void> deleteCourse(String id) async {
    try {
      await _supabase.from(_table).delete().eq('id', id);
    } catch (e) {
      throw Exception('Error deleting course: $e');
    }
  }
}

class StudentService {
  final SupabaseClient _supabase = SupabaseService.client;
  final String _table = 'students';

  Future<String> createStudent(Student student) async {
    try {
      final data = student.copyWith(updatedAt: DateTime.now()).toSupabase();
      data.remove('id');
      
      final response = await _supabase
          .from(_table)
          .insert(data)
          .select()
          .single();
      
      return response['id'] as String;
    } catch (e) {
      throw Exception('Error creating student: $e');
    }
  }

  Stream<List<Student>> getStudents({String? leadId}) {
    if (leadId != null) {
      return _supabase
          .from(_table)
          .stream(primaryKey: ['id'])
          .eq('lead_id', leadId)
          .order('updated_at', ascending: false)
          .map((data) {
            final students = data.map((json) => Student.fromSupabase(json)).toList();
            students.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
            return students;
          });
    }
    
    return _supabase
        .from(_table)
        .stream(primaryKey: ['id'])
        .order('updated_at', ascending: false)
        .map((data) => data.map((json) => Student.fromSupabase(json)).toList());
  }

  Future<Student?> getStudent(String id) async {
    try {
      final response = await _supabase
          .from(_table)
          .select()
          .eq('id', id)
          .single();
      
      return Student.fromSupabase(response);
    } catch (e) {
      throw Exception('Error getting student: $e');
    }
  }

  Future<void> updateStudent(Student student) async {
    try {
      if (student.id == null) throw Exception('Student ID is required');
      final data = student.copyWith(updatedAt: DateTime.now()).toSupabase();
      data.remove('id');
      data.remove('created_at');
      
      await _supabase
          .from(_table)
          .update(data)
          .eq('id', student.id!);
    } catch (e) {
      throw Exception('Error updating student: $e');
    }
  }

  Future<void> deleteStudent(String id) async {
    try {
      await _supabase.from(_table).delete().eq('id', id);
    } catch (e) {
      throw Exception('Error deleting student: $e');
    }
  }
}
