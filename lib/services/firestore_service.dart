import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/lead.dart';
import 'supabase_service.dart';

class FirestoreService {
  final SupabaseClient _supabase = SupabaseService.client;
  final String _table = 'leads';

  // Create a new lead
  Future<String> createLead(Lead lead) async {
    try {
      final data = lead.copyWith(updatedAt: DateTime.now()).toSupabase();
      data.remove('id'); // Remove id for insert
      
      final response = await _supabase
          .from(_table)
          .insert(data)
          .select()
          .single();
      
      return response['id'] as String;
    } catch (e) {
      throw Exception('Error creating lead: $e');
    }
  }

  // Get all leads
  Stream<List<Lead>> getLeads() {
    return _supabase
        .from(_table)
        .stream(primaryKey: ['id'])
        .order('updated_at', ascending: false)
        .map((data) => data.map((json) => Lead.fromSupabase(json)).toList());
  }

  // Get a single lead by ID
  Future<Lead?> getLead(String id) async {
    try {
      final response = await _supabase
          .from(_table)
          .select()
          .eq('id', id)
          .single();
      
      return Lead.fromSupabase(response);
    } catch (e) {
      throw Exception('Error getting lead: $e');
    }
  }

  // Update a lead
  Future<void> updateLead(Lead lead) async {
    try {
      if (lead.id == null) {
        throw Exception('Lead ID is required for update');
      }
      final data = lead.copyWith(updatedAt: DateTime.now()).toSupabase();
      data.remove('id');
      data.remove('created_at');
      
      await _supabase
          .from(_table)
          .update(data)
          .eq('id', lead.id!);
    } catch (e) {
      throw Exception('Error updating lead: $e');
    }
  }

  // Delete a lead
  Future<void> deleteLead(String id) async {
    try {
      await _supabase.from(_table).delete().eq('id', id);
    } catch (e) {
      throw Exception('Error deleting lead: $e');
    }
  }

  // Search leads by name, email, or company
  Stream<List<Lead>> searchLeads(String query) {
    if (query.isEmpty) {
      return getLeads();
    }
    
    final lowerQuery = query.toLowerCase();
    return _supabase
        .from(_table)
        .stream(primaryKey: ['id'])
        .order('updated_at', ascending: false)
        .map((data) => data
            .map((json) => Lead.fromSupabase(json))
            .where((lead) =>
                lead.name.toLowerCase().contains(lowerQuery) ||
                lead.email.toLowerCase().contains(lowerQuery) ||
                lead.company.toLowerCase().contains(lowerQuery))
            .toList());
  }

  // Get leads by status
  Stream<List<Lead>> getLeadsByStatus(LeadStatus status) {
    return _supabase
        .from(_table)
        .stream(primaryKey: ['id'])
        .eq('status', status.value)
        .order('updated_at', ascending: false)
        .map((data) => data.map((json) => Lead.fromSupabase(json)).toList());
  }
}
