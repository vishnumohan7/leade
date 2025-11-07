import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: 'https://gyqgietzqratsqthzxpl.supabase.co',
      anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imd5cWdpZXR6cXJhdHNxdGh6eHBsIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjI0MTY0MzEsImV4cCI6MjA3Nzk5MjQzMX0.O17iz_MoswUEBfVcndF3SPwJzxWPutS9PeGFjQARqa8',
      debug: false, // Set to true for development logs
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
}
